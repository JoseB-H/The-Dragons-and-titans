extends "res://scripts/combat_actor.gd"
## IA y valores provisionales: persigue en XZ y dispara al entrar en alcance.
## Solo Facing gira; la raíz conserva la altura y los límites de la arena.

@export_range(0.0, 50.0, 0.1) var movement_speed := 3.0
@export var flight_height := 1.5
@export var arena_half_size := Vector2(12.0, 12.0)
@export_range(0.0, 12.0, 0.1) var bounds_margin := 2.0
@export_range(0.0, 30.0, 0.1) var attack_range := 7.0

@export var model_id: StringName = &"sentinela"
## Arma que se ve en la lista del equipo del HUD. Solo decorativa (los bots no cambian de
## ataque); si queda vacía se elige una por dragón. Provisional del proyecto.
@export var equipment_id: StringName = &""
const BOT_RANGE := 11.0
const BOT_WEAPONS := {&"cobre": &"ascua", &"jade": &"martillo", &"sentinela": &"guitarra", &"onix": &"tridente", &"tifon": &"martillo", &"carpa": &"tridente"}

var target: Node3D
var rally_position: Variant = null

@onready var facing: Node3D = $Facing
@onready var weapon: Node3D = $Weapon


func _ready() -> void:
	super._ready()
	if equipment_id == &"":
		equipment_id = BOT_WEAPONS.get(model_id, &"ascua")
	# Los bots también tienen alcance limitado; Jade (como el jugador) lanza un aliento buscador.
	weapon.set_range(BOT_RANGE)
	for profile: Resource in get_node("/root/DragonRoster").get_profiles():
		if profile.id == model_id:
			weapon.homing_turn = profile.basic_homing_turn
	facing.configure(self, model_id)
	_constrain_position()
	reset_physics_interpolation()


func _physics_process(delta: float) -> void:
	velocity = Vector3.ZERO
	if not can_act() or is_stunned():
		return
	if rally_position is Vector3:
		var offset: Vector3 = rally_position - position
		offset.y = 0.0
		if offset.length_squared() > 0.0001:
			var previous := position
			position = position.move_toward(rally_position, movement_speed * delta)
			_constrain_position()
			velocity = (position - previous) / maxf(delta, 0.0001)
			facing.look_at(facing.global_position + offset, Vector3.UP)
		return
	if not _has_valid_target():
		return
	_constrain_position()
	var direction := target.global_position - global_position
	direction.y = 0.0
	var distance := direction.length()
	if distance < 0.0001:
		return
	direction /= distance
	if distance > attack_range:
		# Detenerse exactamente en el radio, incluso con un paso de física largo.
		var travel := minf(movement_speed * delta, distance - attack_range)
		var previous_position := position
		position += direction * travel
		_constrain_position()
		if delta > 0.0:
			velocity = (position - previous_position) / delta
		direction = target.global_position - global_position
		direction.y = 0.0
		distance = direction.length()
	if distance < 0.0001:
		return
	facing.look_at(facing.global_position + direction, Vector3.UP)
	if distance <= attack_range + 0.0001:
		weapon.try_fire(direction.normalized())


func _has_valid_target() -> bool:
	return (
		is_instance_valid(target)
		and target.is_inside_tree()
		and not target.is_queued_for_deletion()
		and target != self
		and target.has_method("can_act")
		and target.can_act()
		and target.get("faction") != faction
	)


func _constrain_position() -> void:
	var limit := (arena_half_size - Vector2.ONE * bounds_margin).max(Vector2.ZERO)
	position = Vector3(clampf(position.x, -limit.x, limit.x), flight_height, clampf(position.z, -limit.y, limit.y))
