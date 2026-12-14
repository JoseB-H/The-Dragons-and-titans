extends Node3D
## Barrido continuo en cada tick: un proyectil rápido no atraviesa a los actores.

const CombatImpact := preload("res://scripts/combat_impact.gd")

@export_range(1, 10000, 1, "or_greater") var damage: int = 20
@export_range(0.0, 1000.0, 0.1, "or_greater") var speed: float = 28.0
@export_range(0.0, 30.0, 0.01, "or_greater") var lifetime: float = 2.0

var direction: Vector3 = Vector3.FORWARD
var source_faction: int = 1
var source_rid: RID = RID()
# Vector3 global opcional: el primer barrido incluye actor → origen visual.
var launch_origin: Variant = null

var luminous_trail := false
var visual_tint: Color = Color.WHITE
var visual_scale: float = 1.0
## Proyectil buscador: gira hacia `homing_target` hasta `homing_turn` grados por segundo.
## Si el objetivo se aleja, lo sigue; si la vida del proyectil se acaba antes, desaparece
## (como las torres Fireball y el Fear Swarm de Nightmare en la wiki).
var homing_target: Node3D
## Ataque secundario propio de cada dragón: explosión de área (Cobre) o enredo que aturde
## (Jade). Diseño propio; en el original la W es el ataque especial del dragón (wiki).
var splash_radius := 0.0
var stun_seconds := 0.0
## W en cadena (Sentinela): un arco de hielo salta del objetivo a los enemigos más cercanos.
var chain_count := 0
## W de Ónix: el tirador recupera esta fracción del daño del impacto (robo de vida).
var lifesteal := 0.0
var lifesteal_source: Node3D
## W de Tifón: la ráfaga atraviesa a los enemigos y daña una vez a cada uno.
var pierce := false
var _pierced: Array[Node] = []
## W de Carpa: el proyectil se ve como una burbuja (vidrio azulado con reflejo).
var bubble := false
const CHAIN_RADIUS := 6.0
const CHAIN_SHARE := 0.6
const SPLASH_SHARE := 0.6
var homing_turn := 0.0
var _streak: MeshInstance3D

var _remaining_lifetime: float = 0.0
var _spent := false


func _ready() -> void:
	for child in get_children():
		if child is MeshInstance3D:
			child.scale *= visual_scale
			if visual_tint != Color.WHITE:
				# Energía del color del ataque: brilla como el proyectil por defecto.
				var material := StandardMaterial3D.new()
				material.albedo_color = visual_tint.lightened(0.35)
				material.emission_enabled = true
				material.emission = visual_tint
				material.emission_energy_multiplier = 1.8
				child.material_override = material
	if bubble:
		_make_bubble()
	direction = Vector3(direction.x, 0.0, direction.z).normalized()
	_remaining_lifetime = maxf(lifetime, 0.0)
	if luminous_trail and not direction.is_zero_approx():
		_add_trail()


func _physics_process(delta: float) -> void:
	if _spent:
		return
	if _remaining_lifetime <= 0.0:
		_retire()
		return
	_steer(delta)
	var travel_time := minf(delta, _remaining_lifetime)
	var sweep_origin := global_position
	if launch_origin is Vector3:
		sweep_origin = launch_origin
		launch_origin = null
	var destination := global_position + direction * maxf(speed, 0.0) * travel_time
	if not destination.is_equal_approx(sweep_origin):
		var query := PhysicsRayQueryParameters3D.create(sweep_origin, destination, 1)
		query.collide_with_areas = false
		query.hit_from_inside = true
		var exclusions: Array[RID] = []
		if source_rid.is_valid():
			exclusions.append(source_rid)
		var space := get_world_3d().direct_space_state
		while true:
			query.exclude = exclusions
			var hit := space.intersect_ray(query)
			if hit.is_empty():
				break
			var actor := hit["collider"] as Node
			if actor != null and actor.has_method("is_alive") and actor.has_method("take_damage"):
				if pierce and actor in _pierced:
					exclusions.append(hit["rid"])
					continue
				if actor.is_alive() and actor.faction != source_faction:
					_show_impact(hit["position"], actor)
					actor.take_damage(damage, source_faction)
					if stun_seconds > 0.0 and actor.has_method("stun") and actor.is_alive():
						actor.stun(stun_seconds)
					if splash_radius > 0.0:
						_explode(hit["position"], actor)
					if chain_count > 0:
						_chain(actor)
					if lifesteal > 0.0:
						_drain(actor)
					if pierce:
						_pierced.append(actor)
						exclusions.append(hit["rid"])
						continue
					_retire()
					return
			# Repetir el mismo tramo excluyendo aliados/muertos permite alcanzar
			# al primer hostil que esté detrás, incluso dentro del mismo tick.
			exclusions.append(hit["rid"])
	global_position = destination
	_remaining_lifetime = maxf(_remaining_lifetime - delta, 0.0)
	if _remaining_lifetime <= 0.0:
		_retire()


func _steer(delta: float) -> void:
	if homing_turn <= 0.0 or not is_instance_valid(homing_target) or not homing_target.is_inside_tree():
		return
	if homing_target.has_method("is_alive") and not homing_target.is_alive():
		homing_target = null
		return
	var wanted := homing_target.global_position - global_position
	wanted.y = 0.0
	if wanted.length_squared() < 0.0001:
		return
	var angle := direction.signed_angle_to(wanted.normalized(), Vector3.UP)
	var step := clampf(angle, -deg_to_rad(homing_turn) * delta, deg_to_rad(homing_turn) * delta)
	direction = direction.rotated(Vector3.UP, step).normalized()
	if _streak != null:
		_streak.position = -direction * (_streak.mesh.height * 0.5)
		_streak.quaternion = Quaternion(Vector3.UP, direction)


## Daño de área alrededor del impacto (60 % a los demás enemigos dentro del radio) y
## una bola de fuego que se expande y se apaga.
func _explode(point: Vector3, struck: Node) -> void:
	var splash := ceili(damage * SPLASH_SHARE)
	for node in get_tree().get_nodes_in_group("combat_actors"):
		var other := node as Node3D
		if other == null or other == struck or not other.is_inside_tree() or not other.has_method("take_damage"):
			continue
		if not other.is_alive() or other.faction == source_faction:
			continue
		var offset := other.global_position - point
		offset.y = 0.0
		if offset.length() <= splash_radius:
			other.take_damage(splash, source_faction)
	var scene := get_tree().current_scene
	if scene == null:
		return
	var blast := MeshInstance3D.new()
	blast.name = "Explosion"
	blast.add_to_group("explosions")
	var ball := SphereMesh.new()
	ball.radius = 1.0
	ball.height = 2.0
	blast.mesh = ball
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glow.albedo_color = Color(visual_tint if visual_tint != Color.WHITE else Color(1, 0.5, 0.1), 0.85)
	blast.material_override = glow
	blast.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	scene.add_child(blast)
	blast.global_position = point
	var tween := blast.create_tween().set_parallel()
	tween.tween_property(blast, "scale", Vector3.ONE * splash_radius, 0.35).from(Vector3.ONE * 0.3)
	tween.tween_property(glow, "albedo_color:a", 0.0, 0.35)
	tween.chain().tween_callback(blast.queue_free)


## Salta de enemigo en enemigo (el más cercano aún no alcanzado, a menos de 6 m del último),
## con el 60 % del daño y un rayo quebrado entre cada par.
func _chain(first: Node3D) -> void:
	var struck: Array[Node3D] = [first]
	var from := first
	var jump := ceili(damage * CHAIN_SHARE)
	for hop in chain_count:
		var best: Node3D
		var best_distance := CHAIN_RADIUS
		for node in get_tree().get_nodes_in_group("combat_actors"):
			var other := node as Node3D
			if other == null or other in struck or not other.is_inside_tree() or not other.has_method("take_damage"):
				continue
			if not other.is_alive() or other.faction == source_faction:
				continue
			var distance := other.global_position.distance_to(from.global_position)
			if distance < best_distance:
				best = other
				best_distance = distance
		if best == null:
			return
		var scene := get_tree().current_scene
		if scene != null:
			preload("res://scripts/lightning_fx.gd").bolt(scene, from.global_position + Vector3.UP * 0.4, best.global_position + Vector3.UP * 0.4,
				visual_tint if visual_tint != Color.WHITE else Color(0.6, 0.85, 1.0), &"chain_bolts")
		if hop == 0:
			preload("res://scripts/sfx.gd").play_at(best, &"escarcha", -6.0)
		best.take_damage(jump, source_faction)
		struck.append(best)
		from = best


## Cura al tirador con parte del daño y dibuja un hilo violeta del objetivo al tirador.
func _drain(struck: Node3D) -> void:
	if not is_instance_valid(lifesteal_source) or not lifesteal_source.is_inside_tree():
		return
	if not lifesteal_source.has_method("is_alive") or not lifesteal_source.is_alive():
		return
	var gain := ceili(damage * lifesteal)
	lifesteal_source.current_health = mini(lifesteal_source.max_health, lifesteal_source.current_health + gain)
	preload("res://scripts/sfx.gd").play_at(lifesteal_source, &"drenaje", -5.0)
	var scene := get_tree().current_scene
	if scene != null:
		preload("res://scripts/lightning_fx.gd").bolt(scene, struck.global_position + Vector3.UP * 0.4,
			lifesteal_source.global_position + Vector3.UP * 0.4, Color(0.75, 0.4, 1.0), &"drain_bolts")


## Burbuja: esfera translúcida con borde iluminado y un reflejo blanco arriba.
func _make_bubble() -> void:
	var visual := get_node_or_null("Visual") as MeshInstance3D
	if visual == null:
		return
	var glass := StandardMaterial3D.new()
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.albedo_color = Color(0.7, 0.92, 1.0, 0.35)
	glass.roughness = 0.05
	glass.rim_enabled = true
	glass.rim = 1.0
	glass.emission_enabled = true
	glass.emission = Color(0.35, 0.7, 0.9)
	glass.emission_energy_multiplier = 0.6
	visual.material_override = glass
	var shine := MeshInstance3D.new()
	shine.name = "Reflejo"
	var dot := SphereMesh.new()
	dot.radius = 0.06
	dot.height = 0.12
	shine.mesh = dot
	var white := StandardMaterial3D.new()
	white.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	white.albedo_color = Color(1, 1, 1, 0.9)
	white.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	shine.material_override = white
	shine.position = Vector3(-0.08, 0.14, 0.05) * visual.scale.x
	add_child(shine)


func _retire() -> void:
	_spent = true
	queue_free()

func _show_impact(point: Vector3, actor: Node) -> void:
	if visual_tint == Color.WHITE:
		return
	if luminous_trail:
		var burst := CombatImpact.new()
		burst.configure(visual_tint, visual_scale)
		burst.add_to_group("equipment_impacts")
		burst.top_level = true
		actor.add_child(burst)
		burst.global_position = point - direction * 0.18 + Vector3.UP * 0.42
		burst.reset_physics_interpolation()
		return
	var flash := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.22
	sphere.height = sphere.radius * 2.0
	flash.mesh = sphere
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = visual_tint
	flash.material_override = material
	actor.add_child(flash)
	flash.add_to_group("equipment_impacts")
	flash.global_position = point
	var tween := flash.create_tween()
	tween.tween_property(flash, "scale", Vector3.ONE * 0.05, 0.12)
	tween.tween_callback(flash.queue_free)

func _add_trail() -> void:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = visual_tint.lerp(Color(1.0, 0.92, 0.65), 0.45)
	var plume := CylinderMesh.new()
	plume.top_radius = 0.12 * visual_scale
	plume.bottom_radius = 0.01
	plume.height = 1.8 * visual_scale
	plume.radial_segments = 8
	plume.material = material
	var streak := MeshInstance3D.new()
	streak.mesh = plume
	streak.position = -direction * (plume.height * 0.5)
	streak.quaternion = Quaternion(Vector3.UP, direction)
	add_child(streak)
	_streak = streak
