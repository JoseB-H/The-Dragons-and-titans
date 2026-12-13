extends Node3D
## Hechizo del jinete (teclas D y F con el esquema de controles original).
## Nombres verificados en el Códice (wiki): «Blink» y «Rejuvenate»; según el Códice, cada
## hechizo tiene coste de maná y recarga propios. Efectos y cifras: provisionales del proyecto.
##   blink: salto instantáneo de 8 m hacia el cursor (recarga 12 s, 20 de maná).
##   rejuvenate: cura 40 de vida en 4 s (recarga 20 s, 25 de maná).
##   iron_hide: recibe un 40 % menos de daño durante 4 s (recarga 18 s, 20 de maná).
##   immunity: quita el aturdimiento y protege de él 2,5 s; se puede lanzar aturdido
##     (recarga 24 s, 25 de maná).
##   recall: abre un portal y, tras 2 s, devuelve al jinete a su base (recarga 30 s,
##     15 de maná). En el original va en la F de la captura del usuario.

signal cast()

const SPECS := {
	&"blink": {"name": "Blink", "cooldown": 12.0, "mana": 20.0},
	&"rejuvenate": {"name": "Rejuvenate", "cooldown": 20.0, "mana": 25.0},
	&"iron_hide": {"name": "Iron Hide", "cooldown": 18.0, "mana": 20.0},
	&"immunity": {"name": "Immunity", "cooldown": 24.0, "mana": 25.0},
	&"recall": {"name": "Recall", "cooldown": 30.0, "mana": 15.0},
}
const RECALL_TIME := 2.0
## Colores de los efectos de cada hechizo (dibujo propio).
const FX_COLORS := {&"blink": Color(0.7, 0.45, 1.0), &"rejuvenate": Color(0.45, 1.0, 0.5),
	&"iron_hide": Color(0.78, 0.82, 0.9), &"immunity": Color(1.0, 0.86, 0.35)}
const PORTAL_COLOR := Color(0.62, 0.4, 1.0)
var _recall_left := 0.0
var _recall_health := 0
var _portal: Node3D
var _hum: AudioStreamPlayer3D
const HIDE_MULTIPLIER := 0.6
const HIDE_TIME := 4.0
const IMMUNITY_TIME := 2.5
var _hide_left := 0.0
const BLINK_DISTANCE := 8.0
const HEAL_TOTAL := 40.0
const HEAL_TIME := 4.0

var kind: StringName = &"blink"
var cooldown := 12.0
var mana_cost := 20.0
var cooldown_remaining := 0.0
var _healing := 0.0
var _heal_owed := 0.0


func setup(spell_kind: StringName) -> void:
	kind = spell_kind
	cooldown = SPECS[kind].cooldown
	mana_cost = SPECS[kind].mana


func display_name() -> String:
	return SPECS[kind].name


func try_cast(direction := Vector3.ZERO) -> bool:
	var actor := get_parent()
	if cooldown_remaining > 0.0 or actor == null or not actor.can_act():
		return false
	if actor.is_stunned() and kind != &"immunity":
		return false
	if actor.uses_mana and actor.mana < mana_cost:
		return false
	match kind:
		&"blink":
			direction.y = 0.0
			if direction.length_squared() < 0.0001:
				direction = -actor.facing.global_basis.z
				direction.y = 0.0
			# Nube morada donde estaba y donde aparece.
			_puff(actor, actor.global_position)
			actor.position += direction.normalized() * BLINK_DISTANCE
			actor._constrain_position()
			actor.reset_physics_interpolation()
			_puff(actor, actor.global_position)
		&"rejuvenate":
			_healing = HEAL_TIME
			_heal_owed = 0.0
			_aura(actor, FX_COLORS[kind], HEAL_TIME, true)
		&"iron_hide":
			_hide_left = HIDE_TIME
			actor.damage_taken_multiplier = HIDE_MULTIPLIER
			_aura(actor, FX_COLORS[kind], HIDE_TIME, false)
		&"immunity":
			actor.cleanse(IMMUNITY_TIME)
			_aura(actor, FX_COLORS[kind], IMMUNITY_TIME, false)
		&"recall":
			_recall_left = RECALL_TIME
			_recall_health = actor.current_health
			_open_portal(actor)
	if actor.uses_mana:
		actor.mana -= mana_cost
	cooldown_remaining = cooldown
	cast.emit()
	if kind == &"recall":
		# Zumbido del portal: sigue al dragón y se corta si se interrumpe.
		_hum = preload("res://scripts/sfx.gd").play_at(actor, &"portal", -8.0, true)
	else:
		preload("res://scripts/sfx.gd").play_at(actor, &"pulso" if kind == &"blink" else &"aturdido", -8.0)
	return true


func _physics_process(delta: float) -> void:
	cooldown_remaining = maxf(cooldown_remaining - delta, 0.0)
	if _recall_left > 0.0:
		_recall_left -= delta
		var traveller := get_parent()
		# Una herida interrumpe el portal, como la vuelta con T de Capture Points.
		if traveller == null or not traveller.is_alive() or traveller.current_health < _recall_health:
			cancel_recall()
		elif _recall_left <= 0.0:
			traveller.position = home_of(traveller)
			traveller.reset_physics_interpolation()
			_close_portal()
			preload("res://scripts/sfx.gd").play_at(traveller, &"pulso", -6.0)
		else:
			_recall_health = maxi(_recall_health, traveller.current_health)
			_animate_portal(1.0 - _recall_left / RECALL_TIME)
	if _hide_left > 0.0:
		_hide_left = maxf(_hide_left - delta, 0.0)
		if _hide_left == 0.0 and is_instance_valid(get_parent()):
			get_parent().damage_taken_multiplier = 1.0
	if _healing <= 0.0:
		return
	var actor := get_parent()
	if actor == null or not actor.is_alive():
		_healing = 0.0
		return
	var step := minf(delta, _healing)
	_healing -= step
	_heal_owed += HEAL_TOTAL * step / HEAL_TIME
	# Margen contra el error de redondeo al sumar fracciones (0,99999… cuenta como 1).
	var whole := floori(_heal_owed + 0.0001)
	if whole > 0:
		_heal_owed -= whole
		actor.current_health = mini(actor.max_health, actor.current_health + whole)
		actor.health_changed.emit(actor.current_health, actor.max_health)


func is_healing() -> bool:
	return _healing > 0.0


func is_recalling() -> bool:
	return _recall_left > 0.0


## Base del jinete: su punto de aparición en la partida o, si no lo hay, donde empezó.
static func home_of(actor: Node3D) -> Vector3:
	var scene := actor.get_tree().current_scene if actor.is_inside_tree() else null
	if scene != null:
		if "spawns" in scene and scene.spawns.has(actor):
			return scene.spawns[actor]
		# Proving Grounds: el jugador reaparece en la jaula aliada (BASE).
		var script: Script = scene.get_script()
		if script != null and script.get_script_constant_map().has("BASE") and scene.get("player") == actor:
			return script.get_script_constant_map()["BASE"]
	if actor.has_meta("home"):
		return actor.get_meta("home")
	return actor.position


func cancel_recall() -> void:
	_recall_left = 0.0
	_close_portal()
	if _hum != null and is_instance_valid(_hum):
		_hum.queue_free()
	_hum = null


## Portal morado bajo el dragón mientras se canaliza Recall: aro que se abre, disco que gira
## y chispas que suben. Dibujo propio.
func _open_portal(actor: Node3D) -> void:
	_close_portal()
	_portal = Node3D.new()
	_portal.name = "PortalRecall"
	actor.add_child(_portal)
	_portal.position = Vector3(0, -1.1, 0)
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glow.albedo_color = Color(PORTAL_COLOR, 0.9)
	var ring := MeshInstance3D.new()
	ring.name = "Aro"
	var torus := TorusMesh.new()
	torus.inner_radius = 2.0
	torus.outer_radius = 2.3
	torus.rings = 40
	ring.mesh = torus
	ring.material_override = glow
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_portal.add_child(ring)
	var swirl := MeshInstance3D.new()
	swirl.name = "Remolino"
	var disc := QuadMesh.new()
	disc.size = Vector2(4.2, 4.2)
	disc.orientation = PlaneMesh.FACE_Y
	swirl.mesh = disc
	var swirl_material := StandardMaterial3D.new()
	swirl_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	swirl_material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	swirl_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	swirl_material.albedo_texture = _swirl_texture()
	swirl_material.albedo_color = Color(PORTAL_COLOR, 0.8)
	swirl.material_override = swirl_material
	swirl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_portal.add_child(swirl)
	var sparks := CPUParticles3D.new()
	sparks.name = "Chispas"
	sparks.amount = 60
	sparks.lifetime = 0.9
	sparks.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	sparks.emission_ring_axis = Vector3.UP
	sparks.emission_ring_radius = 2.1
	sparks.emission_ring_inner_radius = 1.6
	sparks.emission_ring_height = 0.05
	sparks.direction = Vector3.UP
	sparks.spread = 8.0
	sparks.gravity = Vector3.ZERO
	sparks.initial_velocity_min = 1.6
	sparks.initial_velocity_max = 2.6
	sparks.scale_amount_min = 0.06
	sparks.scale_amount_max = 0.12
	var dot := SphereMesh.new()
	dot.radius = 1.0
	dot.height = 2.0
	dot.radial_segments = 6
	dot.rings = 3
	dot.material = glow
	sparks.mesh = dot
	_portal.add_child(sparks)
	# Columna de luz que sube desde el aro.
	var column := MeshInstance3D.new()
	column.name = "Columna"
	var tube := CylinderMesh.new()
	tube.top_radius = 1.7
	tube.bottom_radius = 2.1
	tube.height = 3.6
	tube.cap_top = false
	tube.cap_bottom = false
	tube.radial_segments = 24
	column.mesh = tube
	var haze := StandardMaterial3D.new()
	haze.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	haze.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	haze.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	haze.cull_mode = BaseMaterial3D.CULL_DISABLED
	haze.albedo_texture = _column_texture()
	haze.albedo_color = Color(PORTAL_COLOR, 0.45)
	column.material_override = haze
	column.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	column.position = Vector3.UP * 1.8
	_portal.add_child(column)
	_animate_portal(0.0)


func _animate_portal(progress: float) -> void:
	if _portal == null:
		return
	var opening := clampf(progress * 3.0, 0.25, 1.0)
	_portal.scale = Vector3.ONE * opening
	var swirl := _portal.get_node_or_null("Remolino") as Node3D
	if swirl != null:
		swirl.rotation.y = progress * TAU * 3.0


func _close_portal() -> void:
	if _portal != null and is_instance_valid(_portal):
		_portal.queue_free()
	_portal = null


static var _swirl: Texture2D


## Espiral de cuatro brazos que se desvanece hacia el borde (textura propia, 64 px).
static func _swirl_texture() -> Texture2D:
	if _swirl != null:
		return _swirl
	var size := 64
	var image := Image.create(size, size, false, Image.FORMAT_RGBA8)
	for y in size:
		for x in size:
			var p := Vector2(x + 0.5, y + 0.5) / size * 2.0 - Vector2.ONE
			var r := p.length()
			var arms := 0.5 + 0.5 * cos(4.0 * (p.angle() + r * 5.0))
			var fade := clampf(1.0 - r, 0.0, 1.0)
			var value := clampf(arms * fade * 1.6 + fade * 0.25, 0.0, 1.0)
			image.set_pixel(x, y, Color(1, 1, 1, value))
	_swirl = ImageTexture.create_from_image(image)
	return _swirl


static var _column: Texture2D


## Degradado vertical para la columna del portal: brillante abajo, transparente arriba.
static func _column_texture() -> Texture2D:
	if _column != null:
		return _column
	var image := Image.create(4, 64, false, Image.FORMAT_RGBA8)
	for y in 64:
		var t := y / 63.0
		for x in 4:
			image.set_pixel(x, y, Color(1, 1, 1, t * t))
	_column = ImageTexture.create_from_image(image)
	return _column


## Chispas alrededor del dragón mientras dura el hechizo: suben si `rising` (cura) o giran
## pegadas al cuerpo (escudo de hierro, inmunidad).
func _aura(actor: Node3D, color: Color, time: float, rising: bool) -> void:
	var fx := CPUParticles3D.new()
	fx.name = "Efecto_%s" % kind
	fx.add_to_group("spell_fx")
	fx.amount = 60
	fx.lifetime = 0.9 if rising else 0.6
	fx.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE_SURFACE
	fx.emission_sphere_radius = 1.6
	fx.direction = Vector3.UP
	fx.spread = 15.0 if rising else 180.0
	fx.gravity = Vector3.ZERO
	fx.initial_velocity_min = 0.8 if rising else 0.2
	fx.initial_velocity_max = 1.6 if rising else 0.5
	fx.orbit_velocity_min = 0.0 if rising else 0.6
	fx.orbit_velocity_max = 0.0 if rising else 0.9
	fx.scale_amount_min = 0.09
	fx.scale_amount_max = 0.18
	fx.mesh = _spark_mesh(color)
	actor.add_child(fx)
	var timer := fx.get_tree().create_timer(time)
	timer.timeout.connect(func():
		if is_instance_valid(fx):
			fx.emitting = false
			fx.get_tree().create_timer(fx.lifetime).timeout.connect(fx.queue_free))


## Nube breve en un punto (Blink): estalla una vez y se libera.
func _puff(actor: Node3D, at: Vector3) -> void:
	var scene := actor.get_tree().current_scene
	if scene == null:
		return
	var fx := CPUParticles3D.new()
	fx.name = "NubeBlink"
	fx.set_meta("blink_puff", true)
	fx.add_to_group("spell_fx")
	fx.amount = 30
	fx.lifetime = 0.45
	fx.one_shot = true
	fx.explosiveness = 0.9
	fx.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	fx.emission_sphere_radius = 0.6
	fx.spread = 180.0
	fx.gravity = Vector3.ZERO
	fx.initial_velocity_min = 2.0
	fx.initial_velocity_max = 3.5
	fx.scale_amount_min = 0.08
	fx.scale_amount_max = 0.16
	fx.mesh = _spark_mesh(FX_COLORS[&"blink"])
	scene.add_child(fx)
	fx.global_position = at
	fx.emitting = true
	fx.get_tree().create_timer(0.9).timeout.connect(fx.queue_free)


static func _spark_mesh(color: Color) -> Mesh:
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	glow.albedo_color = color
	var dot := SphereMesh.new()
	dot.radius = 1.0
	dot.height = 2.0
	dot.radial_segments = 6
	dot.rings = 3
	dot.material = glow
	return dot
