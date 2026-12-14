extends "res://scripts/combat_actor.gd"
## Controles: WASD relativo a pantalla (esquema mixto) o vuelo al cursor (original);
## apuntado en plano XZ.
## La raíz solo se traslada; Facing gira y Camera hereda únicamente la traslación.

const FLIGHT := preload("res://scripts/flight_geometry.gd")

@export_range(0.0, 50.0, 0.1) var movement_speed := 6.0
@export var flight_height := 1.5
@export var arena_half_size := Vector2(12.0, 12.0)
@export_range(0.0, 12.0, 0.1) var bounds_margin := 2.0

@onready var camera: Camera3D = $Camera
@onready var facing: Node3D = $Facing
@onready var weapon: Node3D = $Weapon
@onready var power_weapon: Node3D = $PowerWeapon
@onready var pulse_ability: Node3D = $PulseAbility

var profile_id: StringName
var profile_name: String
var equipment_name: String
var equipment_id: StringName

## Esquema original: WASD no mueve; se vuela con clic derecho o Shift y espacio.
var original_controls := false
## Esquema «clic para mover»: el clic derecho fija un destino y el aliento apunta solo.
var click_to_move := false
var move_target = null
const ARRIVE_DISTANCE := 0.4
var uses_mana := false
var mana := 100.0
## Maná máximo. En el original sube 50 por nivel sobre 1000 (wiki, verificado): aquí, 5
## por nivel sobre 100 (`grow_mana`).
var max_mana := 100.0
const MANA_PER_LEVEL := 5.0
## Maná del original (páginas de dragones de la wiki, verificado): 1000 de máximo y 20/s de
## regeneración en el grado 0, y alientos que gastan 2 por tick de 0,1 s (20/s). Aquí el
## máximo es 100, así que se conserva la proporción: 2/s de regeneración y 2/s de aliento.
## Disparar sin parar no agota el maná; las demás habilidades sí.
const MANA_REGEN := 2.0
const BREATH_MANA_PER_SECOND := 2.0
## Vida del original (páginas de dragones de la wiki, verificado): 24/s de regeneración en
## el grado 0 sobre 1200 a 1600 de vida. Se conserva la proporción con la vida base del
## perfil: el 2 % por segundo (2/s para Cobre, con 100). Solo en los modos con maná.
const HEALTH_REGEN_FRACTION := 0.02
var base_max_health := 100
var _regen_owed := 0.0
## Runas activas (ver runes.gd) y bonificaciones acumuladas de regeneración y recarga.
var runes_active := 0
var rune_page: StringName = &""
var rune_regen := 0.0
var rune_cooldown := 0.0

var _q_held := false
var _e_held := false
var _w_held := false
var _r_held := false
## Segunda habilidad del arma (tecla R), como en el original (wiki «Getting Started»:
## E y R son las habilidades del arma). Efecto y cifras propios, provisionales: un
## estallido de 5 m que hace 35 de daño (recarga 9 s, 30 de maná).
var weapon_r: Node3D
const R_MANA := 30.0
## En la Arena de vuelo del prototipo la R reinicia la arena (la asigna arena.gd).
var r_restarts := false
var _held_at_start: Array[StringName] = []

const ENTRY_ACTIONS := [&"move_left", &"move_right", &"move_forward", &"move_back", &"fly_to_cursor", &"fly_from_cursor", &"attack", &"ability_q", &"ability_e", &"restore_arena", &"ui_accept"]


func _enter_tree() -> void:
	# El setter de CombatActor ya emite señales dentro de _ready. Preparar la
	# máxima antes evita anunciar 0 de salud al inicializar un perfil distinto.
	max_health = get_node("/root/DragonRoster").selected_profile().max_health
	base_max_health = max_health


func _ready() -> void:
	_apply_profile(get_node("/root/DragonRoster").selected_profile())
	original_controls = get_node("/root/DragonRoster").uses_original_controls()
	click_to_move = get_node("/root/DragonRoster").uses_click_to_move()
	if original_controls:
		# Hechizos D y F del jinete, como en el original (solo con el esquema original:
		# en el esquema WASD la D mueve). Se eligen en «Dragones y equipo».
		var chosen: Array = get_node("/root/DragonRoster").selected_spells
		for pair in [["SpellD", chosen[0]], ["SpellF", chosen[1]]]:
			var spell: Node3D = preload("res://scripts/spell.gd").new()
			spell.name = pair[0]
			spell.setup(pair[1])
			add_child(spell)
	weapon_r = preload("res://scripts/pulse_ability.gd").new()
	weapon_r.name = "WeaponR"
	weapon_r.damage = 35
	weapon_r.radius = 5.0
	weapon_r.cooldown = 9.0
	weapon_r.effect_duration = 0.6
	weapon_r.tint = Color(1.0, 0.68, 0.22)
	add_child(weapon_r)
	_configure_weapon_r(r_kind)
	super._ready()
	facing.configure(self)
	_remember_home.call_deferred()
	for action: StringName in ENTRY_ACTIONS:
		if Input.is_action_pressed(action):
			_held_at_start.append(action)
	_q_held = Input.is_action_pressed("ability_q")
	_e_held = Input.is_action_pressed("ability_e")
	_constrain_position()
	reset_physics_interpolation()


## Base para el hechizo Recall en modos sin puntos de aparición: donde empezó la partida.
func _remember_home() -> void:
	if not has_meta("home"):
		set_meta("home", position)


func _apply_profile(profile: Resource) -> void:
	profile_id = profile.id
	profile_name = profile.display_name
	max_health = profile.max_health
	base_max_health = profile.max_health
	movement_speed = profile.movement_speed
	weapon.damage = profile.basic_damage
	weapon.cooldown = profile.basic_cooldown
	weapon.projectile_speed = profile.basic_projectile_speed
	weapon.projectile_lifetime = profile.basic_projectile_lifetime
	weapon.spawn_distance = profile.basic_spawn_distance
	power_weapon.damage = profile.power_damage
	power_weapon.cooldown = profile.power_cooldown
	power_weapon.projectile_speed = profile.power_projectile_speed
	power_weapon.projectile_lifetime = profile.power_projectile_lifetime
	power_weapon.spawn_distance = profile.power_spawn_distance
	power_weapon.splash_radius = profile.power_splash_radius if profile.power_kind == &"explosion" else 0.0
	power_weapon.stun_seconds = profile.power_stun_seconds if profile.power_kind == &"enredo" else 0.0
	power_weapon.chain_count = 2 if profile.power_kind == &"cadena" else 0
	power_weapon.lifesteal = 0.5 if profile.power_kind == &"drenaje" else 0.0
	power_weapon.pierce = profile.power_kind == &"rafaga"
	power_weapon.spread = 1 if profile.power_kind == &"abanico" else 0
	# La ráfaga de Tifón suena a viento; las demás W, al tiro potente.
	power_weapon.sound = {&"rafaga": &"rafaga", &"abanico": &"burbujas"}.get(profile.power_kind, &"tiro_potente")
	if profile.breath_color != Color.WHITE:
		power_weapon.projectile_tint = profile.breath_color.lightened(0.15)
		power_weapon.luminous_trail = true
	if profile.basic_range > 0.0:
		weapon.set_range(profile.basic_range)
	if profile.power_range > 0.0:
		power_weapon.set_range(profile.power_range)
	weapon.homing_turn = profile.basic_homing_turn
	pulse_ability.damage = profile.pulse_damage
	pulse_ability.radius = profile.pulse_radius
	pulse_ability.cooldown = profile.pulse_cooldown
	pulse_ability.effect_duration = profile.pulse_effect_duration
	var equipment: Resource = get_node("/root/DragonRoster").selected_weapon()
	equipment_name = equipment.display_name
	equipment_id = equipment.id
	weapon.damage = equipment.damage_for(profile)
	weapon.cooldown = equipment.cooldown_for(profile)
	weapon.projectile_tint = profile.breath_color if profile.breath_color != Color.WHITE else equipment.tint
	weapon.luminous_trail = true
	weapon.projectile_scale = equipment.visual_scale * 1.3
	_configure_weapon_r(equipment.get("r_ability") if equipment.get("r_ability") != null else &"acorde")
	var marker := MeshInstance3D.new()
	var mesh := PrismMesh.new()
	mesh.size = Vector3(0.18, 0.18, 0.45) * equipment.visual_scale
	marker.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = equipment.tint
	marker.material_override = material
	marker.name = "EquipmentMarker"
	# La guitarra se ve en la espalda de la jinete, y cualquier arma con modelo cuando hay
	# jinete; entonces no hace falta el marcador genérico.
	var slung: bool = facing.get("rider") != null and preload("res://scripts/dragon_presentation.gd").WEAPON_MODELS.has(equipment.id)
	marker.visible = equipment.ability != &"aura" and not slung
	if equipment.ability == &"aura" and not has_node("GuitarAura"):
		var aura: Node3D = preload("res://scripts/guitar_aura.gd").new()
		aura.name = "GuitarAura"
		add_child(aura)
	marker.position = Vector3(0.55, 0.17, 0.35)
	facing.add_child(marker)


func _physics_process(delta: float) -> void:
	_refresh_input_release()
	velocity = Vector3.ZERO
	if uses_mana and is_alive():
		mana = minf(max_mana, mana + MANA_REGEN * delta)
		_regenerate(delta)
	if not can_act() or waiting_for_release() or is_stunned():
		return
	var input := Vector2.ZERO
	if not original_controls:
		input = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := FLIGHT.movement(camera, input)
	if input.is_zero_approx():
		var retreat := Input.is_action_pressed("fly_from_cursor")
		if retreat or Input.is_action_pressed("fly_to_cursor"):
			direction = _cursor_direction(get_viewport().get_mouse_position())
			if retreat:
				direction = -direction
				move_target = null
			elif click_to_move:
				move_target = cursor_point(get_viewport().get_mouse_position())
		elif move_target != null:
			var offset: Vector3 = move_target - position
			offset.y = 0.0
			if offset.length() <= ARRIVE_DISTANCE:
				move_target = null
			else:
				direction = offset.normalized()
	var previous_position := position
	position += direction * movement_speed * delta
	_constrain_position()
	velocity = (position - previous_position) / maxf(delta, 0.0001)
	_aim_at_cursor(get_viewport().get_mouse_position())
	# Ataque principal: clic izquierdo y, con los controles originales, también Q (wiki).
	if Input.is_action_pressed("attack") or (original_controls and Input.is_physical_key_pressed(KEY_Q)):
		fire_breath()


## Ataque principal con su coste de maná (solo en los modos que usan maná).
func fire_breath() -> bool:
	var cost := breath_cost()
	if uses_mana and mana < cost:
		return false
	var aim := -facing.global_basis.z
	if click_to_move:
		var target := auto_target()
		if target != null:
			aim = target.global_position - global_position
			aim.y = 0.0
			aim = aim.normalized()
			facing.look_at(facing.global_position + aim, Vector3.UP)
	if weapon.try_fire(aim):
		if uses_mana:
			mana -= cost
		return true
	return false


## Enemigo vivo más cercano dentro del alcance del aliento (objetivo automático).
func auto_target() -> Node3D:
	var best: Node3D
	var best_distance: float = weapon.max_range()
	for node in get_tree().get_nodes_in_group("combat_actors"):
		var other := node as Node3D
		if other == null or other == self or not other.is_inside_tree() or not other.is_alive() or other.faction == faction or not other.visible:
			continue
		var offset := other.global_position - global_position
		offset.y = 0.0
		if offset.length() < best_distance:
			best = other
			best_distance = offset.length()
	return best


## Punto del plano de vuelo bajo el cursor (destino del clic para mover).
func cursor_point(cursor: Vector2) -> Vector3:
	var origin := camera.project_ray_origin(cursor)
	var normal := camera.project_ray_normal(cursor)
	if absf(normal.y) < 0.0001:
		return position
	var t := (global_position.y - origin.y) / normal.y
	var point := origin + normal * maxf(t, 0.0)
	return Vector3(point.x, position.y, point.z)


func _regenerate(delta: float) -> void:
	if current_health >= max_health:
		_regen_owed = 0.0
		return
	_regen_owed += base_max_health * (HEALTH_REGEN_FRACTION + rune_regen) * delta
	# Margen contra el redondeo al sumar fracciones, como Rejuvenate.
	var whole := floori(_regen_owed + 0.0001)
	if whole > 0:
		_regen_owed -= whole
		current_health = mini(max_health, current_health + whole)
		health_changed.emit(current_health, max_health)


## Sube el maná máximo por niveles ganados y rellena lo añadido.
func grow_mana(levels: int) -> void:
	max_mana += MANA_PER_LEVEL * levels
	mana = minf(max_mana, mana + MANA_PER_LEVEL * levels)


func breath_cost() -> float:
	return BREATH_MANA_PER_SECOND * weapon.cooldown


func _input(_event: InputEvent) -> void:
	# También observar releases que consume el botón antes de unhandled_input.
	_refresh_input_release()


func _unhandled_input(event: InputEvent) -> void:
	_refresh_input_release()
	if event is InputEventMouseButton and event.pressed and can_act() and not waiting_for_release():
		if event.button_index == MOUSE_BUTTON_WHEEL_UP or event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			var step := -1.5 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1.5
			if camera.projection == Camera3D.PROJECTION_PERSPECTIVE:
				camera.fov = clampf(camera.fov + step * 1.6, 30.0, 56.0)
			else:
				camera.size = clampf(camera.size + step, 12.0, 27.0)
			get_viewport().set_input_as_handled()
	if not event is InputEventKey:
		return
	if original_controls and event.pressed and not event.echo and event.physical_keycode in [KEY_D, KEY_F]:
		get_viewport().set_input_as_handled()
		if can_act() and not waiting_for_release():
			var spell: Node3D = get_node_or_null("SpellD" if event.physical_keycode == KEY_D else "SpellF")
			if spell != null:
				spell.try_cast(_cursor_direction(get_viewport().get_mouse_position()))
		return
	# R: segunda habilidad del arma mientras se juega. Al terminar la partida (no se puede
	# actuar) la R queda libre para reiniciar la arena.
	if event.physical_keycode == KEY_R and not r_restarts and (can_act() or not event.pressed):
		get_viewport().set_input_as_handled()
		if not event.pressed:
			_r_held = false
		elif not event.echo and not _r_held:
			_r_held = true
			if can_act() and not waiting_for_release():
				activate_weapon_r()
		return
	# Ataque secundario: W con los controles originales; Q con WASD (la W mueve).
	var secondary: bool = event.physical_keycode == KEY_W if original_controls else event.is_action("ability_q")
	if original_controls and event.is_action("ability_q"):
		# Con los controles originales, la Q es el ataque principal (se lee al volar).
		get_viewport().set_input_as_handled()
		return
	if secondary:
		# Marcar antes de activar: los callbacks de daño pueden retirar la escena.
		get_viewport().set_input_as_handled()
		if not event.pressed:
			_q_held = false
		elif not event.echo and not _q_held:
			_q_held = true
			if can_act() and not waiting_for_release():
				if uses_mana and mana < 20:
					return
				if power_weapon.try_fire(-facing.global_basis.z) and uses_mana:
					mana -= 20
	elif event.is_action("ability_e"):
		get_viewport().set_input_as_handled()
		if not event.pressed:
			_e_held = false
		elif not event.echo and not _e_held:
			_e_held = true
			if can_act() and not waiting_for_release():
				if uses_mana and mana < 25:
					return
				if e_ability().try_activate() and uses_mana:
					mana -= 25


const R_ABILITIES := {
	&"llamarada": {"damage": 45, "radius": 5.0, "stun": 0.0, "tint": Color(1.0, 0.45, 0.12)},
	&"sismo": {"damage": 30, "radius": 5.0, "stun": 0.9, "tint": Color(0.5, 0.72, 1.0)},
	&"acorde": {"damage": 35, "radius": 6.0, "stun": 0.0, "tint": Color(1.0, 0.68, 0.22)},
	# Tridente: ola ancha y más débil (diseño propio, cifras provisionales).
	&"marea": {"damage": 25, "radius": 7.5, "stun": 0.0, "tint": Color(0.35, 0.9, 0.95)},
}
var r_kind: StringName = &"acorde"


func _configure_weapon_r(kind: StringName) -> void:
	r_kind = kind if R_ABILITIES.has(kind) else &"acorde"
	# _apply_profile se llama antes de crear la R: se configura al crearla.
	if weapon_r == null:
		return
	var spec: Dictionary = R_ABILITIES[r_kind]
	weapon_r.damage = spec.damage
	weapon_r.radius = spec.radius
	weapon_r.stun_seconds = spec.stun
	weapon_r.tint = spec.tint


## Habilidad R del arma. Usa el mismo contenedor de efectos que el pulso de la E.
func activate_weapon_r() -> bool:
	if uses_mana and mana < R_MANA:
		return false
	weapon_r.effects_parent = pulse_ability.effects_parent
	if weapon_r.effects_parent == null:
		weapon_r.effects_parent = get_parent() as Node3D
	if weapon_r.try_activate():
		if uses_mana:
			mana -= R_MANA
		return true
	return false


## Habilidad de la tecla E: el aura si el arma es la guitarra; si no, el pulso.
func e_ability() -> Node3D:
	if has_node("GuitarAura"):
		return get_node("GuitarAura")
	return pulse_ability


func waiting_for_release() -> bool:
	return not _held_at_start.is_empty()


func _refresh_input_release() -> void:
	for index in range(_held_at_start.size() - 1, -1, -1):
		if not Input.is_action_pressed(_held_at_start[index]):
			_held_at_start.remove_at(index)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_q_held = false
		_e_held = false
		_w_held = false
		_r_held = false


func _constrain_position() -> void:
	var limit := (arena_half_size - Vector2.ONE * bounds_margin).max(Vector2.ZERO)
	position = Vector3(clampf(position.x, -limit.x, limit.x), flight_height, clampf(position.z, -limit.y, limit.y))


func _aim_at_cursor(cursor: Vector2) -> void:
	var direction := _cursor_direction(cursor)
	if not direction.is_zero_approx():
		facing.look_at(facing.global_position + direction, Vector3.UP)


func _cursor_direction(cursor: Vector2) -> Vector3:
	return FLIGHT.aim(camera, global_position, cursor)
