extends "res://scripts/combat_actor.gd"

@export var team_color := Color.WHITE
## Alcance de la torre. El usuario confirma que en el original las torres alcanzan lo mismo
## que un dragón o más: 13 m, igual que el ataque secundario de los dragones (provisional).
@export var attack_range := 13.0
## Torre de fuego: sus bolas persiguen al objetivo (torres Fireball de la wiki, verificado).
@export var seeking := false
const SEEK_TURN := 150.0
## Tipo de torre elemental (wiki «Getting Started», verificado): "cannon" dispara en línea
## recta y llega más lejos; "fireball" lanza bolas que persiguen; "lightning" alcanza a
## varios enemigos a la vez dentro de su alcance. Vacío = torre básica. Cifras provisionales.
@export var element := ""
const CANNON_BONUS := 2.0
const LIGHTNING_TARGETS := 3
const FIREBALL_TINT := Color(1.0, 0.45, 0.12)
const LIGHTNING_TINT := Color(0.75, 0.9, 1.0)
const BOLT_SEGMENTS := 6
## Aviso de alcance (diseño propio): un anillo rojo en el suelo aparece cuando el dragón del
## jugador se acerca a una torre enemiga y se aviva al entrar en su alcance.
const RING_SHOW := 1.35
var _range_ring: MeshInstance3D
var _ring_material: StandardMaterial3D
const ELEMENT_COLORS := {"cannon": Color(0.72, 0.76, 0.82), "fireball": Color(1.0, 0.5, 0.12), "lightning": Color(0.7, 0.88, 1.0)}
## Altura del emblema elemental: sobre la punta del cristal de la torre "elemental".
const EMBLEM_HEIGHT := 2.95
## Forma propia opcional: "elemental" (pilón de obsidiana), "crystal" (tambor con cristal)
## o "turret" (tambor con domo de energía del tutorial). Vacío = torre genérica.
@export var skin := ""

@onready var weapon: Node3D = $Weapon


func _ready() -> void:
	super._ready()
	weapon.sound = &""
	_build_range_ring()
	if skin != "":
		var props := preload("res://scripts/pg_props.gd")
		var beacon_node: Node3D
		match skin:
			"crystal":
				beacon_node = props.crystal_tower(self, team_color)
			"turret":
				# El suelo de las plazas queda 2,5 m por debajo del plano de vuelo.
				beacon_node = props.turret_drum(self, Vector3.ZERO, -2.5, team_color)
			_:
				beacon_node = props.tower_skin(self, team_color)
		died.connect(beacon_node.hide)
		return
	var tower := CylinderMesh.new()
	tower.top_radius = 0.62
	tower.bottom_radius = 1.05
	tower.height = 2.65
	tower.radial_segments = 6
	var stone := StandardMaterial3D.new()
	stone.albedo_color = Color(0.30, 0.23, 0.22)
	_mount(tower, stone, -0.1)

	var lens := SphereMesh.new()
	lens.radius = 0.50
	lens.height = 1.0
	var light := StandardMaterial3D.new()
	light.albedo_color = team_color
	light.emission_enabled = true
	light.emission = team_color
	var beacon := _mount(lens, light, 1.25)
	died.connect(beacon.hide)


func _build_range_ring() -> void:
	_range_ring = MeshInstance3D.new()
	_range_ring.name = "AnilloAlcance"
	_ring_material = StandardMaterial3D.new()
	_ring_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_ring_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_ring_material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_ring_material.albedo_color = Color(1.0, 0.25, 0.15, 0.0)
	_range_ring.material_override = _ring_material
	_range_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_range_ring.visible = false
	_range_ring.position = Vector3(0, 0.05, 0)
	add_child(_range_ring)


func _process(_delta: float) -> void:
	if _range_ring == null:
		return
	var player = get_tree().current_scene.get("player") if get_tree().current_scene != null else null
	if player == null or not is_instance_valid(player) or player.faction == faction or not is_alive() or not combat_enabled:
		_range_ring.visible = false
		return
	var offset: Vector3 = player.global_position - global_position
	offset.y = 0.0
	var distance := offset.length()
	var radius := reach()
	if distance > radius * RING_SHOW:
		_range_ring.visible = false
		return
	var torus := _range_ring.mesh as TorusMesh
	if torus == null or not is_equal_approx(torus.outer_radius, radius):
		torus = TorusMesh.new()
		torus.inner_radius = radius - 0.18
		torus.outer_radius = radius
		torus.rings = 64
		torus.ring_segments = 4
		_range_ring.mesh = torus
	_range_ring.visible = true
	# Dentro del alcance: rojo vivo que late; acercándose: tenue.
	var inside := distance <= radius
	var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 160.0)
	_ring_material.albedo_color.a = (0.55 + 0.3 * pulse) if inside else 0.22 * (1.0 - (distance - radius) / (radius * (RING_SHOW - 1.0)))


## Alcance efectivo: el cañón llega 2 m más lejos que las demás torres.
func reach() -> float:
	return attack_range + (CANNON_BONUS if element == "cannon" else 0.0)


## Configura el tipo elemental (después de que el modo asigne color y alcance).
func set_element(kind: String) -> void:
	element = kind
	seeking = kind == "fireball"
	if ELEMENT_COLORS.has(kind):
		_add_emblem(kind)
	if kind == "fireball":
		weapon.projectile_tint = team_color.lerp(FIREBALL_TINT, 0.7)
	elif kind == "cannon":
		weapon.projectile_scale = 1.35


func defend(opponents: Array[Node3D]) -> void:
	if not can_act() or is_stunned():
		return
	if element == "lightning":
		_strike(opponents)
		return
	var nearest := Vector3.ZERO
	var limit := reach() * reach()
	for opponent in opponents:
		if not opponent.can_act():
			continue
		var offset := opponent.global_position - global_position
		offset.y = 0.0
		var distance := offset.length_squared()
		if distance > 0.0001 and distance < limit:
			nearest = offset
			limit = distance
	if not nearest.is_zero_approx():
		# El proyectil vive lo justo para cubrir el alcance (y un poco más si persigue).
		weapon.set_range(reach() + (3.0 if seeking else 1.0))
		weapon.homing_turn = SEEK_TURN if seeking else 0.0
		weapon.try_fire(nearest)


## Torre de rayos: daña a la vez hasta tres enemigos dentro de su alcance, con la recarga
## y el daño de su arma, y dibuja un rayo quebrado hasta cada uno.
func _strike(opponents: Array[Node3D]) -> void:
	if weapon.cooldown_remaining > 0.0:
		return
	var targets := []
	for opponent in opponents:
		if not is_instance_valid(opponent) or not opponent.can_act():
			continue
		var offset := opponent.global_position - global_position
		offset.y = 0.0
		if offset.length() <= reach():
			targets.append([offset.length(), opponent])
	if targets.is_empty():
		return
	targets.sort_custom(func(a, b): return a[0] < b[0])
	for entry in targets.slice(0, LIGHTNING_TARGETS):
		var victim: Node3D = entry[1]
		_bolt(global_position + Vector3.UP * 1.4, victim.global_position)
		victim.take_damage(weapon.damage, faction)
	weapon.cooldown_remaining = weapon.cooldown
	preload("res://scripts/sfx.gd").play_at(self, &"rayo", -6.0)


func _bolt(from: Vector3, to: Vector3) -> void:
	preload("res://scripts/lightning_fx.gd").bolt(self, from, to, LIGHTNING_TINT.lerp(team_color, 0.3), &"tower_bolts")


## Emblema flotante sobre la torre que distingue su elemento: núcleo luminoso del color del
## elemento, que gira, con brasas (fuego), chispas (rayos) o un aro de acero (cañón).
func _add_emblem(kind: String) -> void:
	var old := get_node_or_null("Emblema")
	if old != null:
		old.free()
	var emblem := Node3D.new()
	emblem.name = "Emblema"
	emblem.set_meta("element", kind)
	emblem.position = Vector3.UP * EMBLEM_HEIGHT
	add_child(emblem)
	var color: Color = ELEMENT_COLORS[kind]
	var light := StandardMaterial3D.new()
	light.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	light.albedo_color = color
	var core := MeshInstance3D.new()
	var gem := SphereMesh.new()
	gem.radius = 0.28
	gem.height = 0.56 if kind != "lightning" else 0.85
	gem.radial_segments = 8 if kind != "lightning" else 4
	gem.rings = 4 if kind != "lightning" else 2
	core.mesh = gem
	core.material_override = light
	core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	emblem.add_child(core)
	match kind:
		"cannon":
			var ring := MeshInstance3D.new()
			var torus := TorusMesh.new()
			torus.inner_radius = 0.38
			torus.outer_radius = 0.52
			ring.mesh = torus
			ring.material_override = preload("res://scripts/pg_props.gd").solid(Color(0.32, 0.34, 0.38), 0.7, 0.35)
			ring.rotation.x = PI * 0.5
			emblem.add_child(ring)
			light.albedo_color = team_color.lerp(color, 0.4)
		"fireball", "lightning":
			var sparks := CPUParticles3D.new()
			sparks.amount = 22 if kind == "fireball" else 14
			sparks.lifetime = 0.8 if kind == "fireball" else 0.28
			sparks.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
			sparks.emission_sphere_radius = 0.18
			sparks.direction = Vector3.UP
			sparks.spread = 25.0 if kind == "fireball" else 180.0
			sparks.gravity = Vector3.ZERO
			sparks.initial_velocity_min = 0.6 if kind == "fireball" else 1.4
			sparks.initial_velocity_max = 1.1 if kind == "fireball" else 2.4
			sparks.scale_amount_min = 0.04
			sparks.scale_amount_max = 0.09
			var dot := SphereMesh.new()
			dot.radius = 1.0
			dot.height = 2.0
			dot.radial_segments = 4
			dot.rings = 2
			dot.material = light
			sparks.mesh = dot
			emblem.add_child(sparks)
	var spin := emblem.create_tween().set_loops()
	spin.tween_property(emblem, "rotation:y", TAU, 3.0).from(0.0)
	died.connect(emblem.hide)


func _mount(mesh: Mesh, material: Material, height: float) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position.y = height
	add_child(instance)
	return instance
