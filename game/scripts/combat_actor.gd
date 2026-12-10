extends CharacterBody3D
## Salud y facciones compartidas. Los controladores llaman super._ready().
## Valores provisionales del prototipo, no estadísticas del juego original.

signal health_changed(current: int, maximum: int)
signal died()
signal stunned(seconds: float)

@export_range(1, 10000, 1, "or_greater") var max_health: int = 100:
	set(value):
		var maximum := maxi(value, 1)
		if max_health == maximum:
			return
		max_health = maximum
		if is_node_ready():
			current_health = clampi(current_health, 0, max_health)
			health_changed.emit(current_health, max_health)
@export var faction: int = 1

var current_health: int = 0
var combat_enabled := true
var hoard_protection := false
## Aturdimiento: no impide ser objetivo (can_act sigue verdadero), solo moverse y disparar.
var _stunned_until_frame := 0
var _stun_immune_until_frame := 0
## Multiplicador del daño recibido (Iron Hide lo baja mientras dura). 1 = normal.
var damage_taken_multiplier := 1.0


func _ready() -> void:
	add_to_group("combat_actors")
	current_health = max_health
	health_changed.emit(current_health, max_health)


func is_alive() -> bool:
	return current_health > 0


func can_act() -> bool:
	return combat_enabled and is_inside_tree() and not is_queued_for_deletion() and is_alive()


func take_damage(amount: int, attacker_faction: int) -> bool:
	if hoard_protection or not combat_enabled or amount <= 0 or attacker_faction == faction or not is_alive():
		return false
	if damage_taken_multiplier != 1.0:
		amount = maxi(1, roundi(amount * damage_taken_multiplier))
	current_health = clampi(current_health - amount, 0, max_health)
	var killed := not is_alive()
	health_changed.emit(current_health, max_health)
	if killed:
		died.emit()
	return true


func stun(seconds: float) -> void:
	if not is_alive() or seconds <= 0.0 or Engine.get_physics_frames() < _stun_immune_until_frame:
		return
	var frames := ceili(seconds * Engine.physics_ticks_per_second)
	_stunned_until_frame = maxi(_stunned_until_frame, Engine.get_physics_frames() + frames)
	stunned.emit(seconds)


func is_stunned() -> bool:
	return Engine.get_physics_frames() < _stunned_until_frame


## Quita el aturdimiento y protege de nuevos durante `seconds` (Immunity).
func cleanse(seconds := 0.0) -> void:
	_stunned_until_frame = 0
	_stun_immune_until_frame = Engine.get_physics_frames() + ceili(seconds * Engine.physics_ticks_per_second)
