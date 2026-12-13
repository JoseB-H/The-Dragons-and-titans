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
var _recall_left := 0.0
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
			actor.position += direction.normalized() * BLINK_DISTANCE
			actor._constrain_position()
			actor.reset_physics_interpolation()
		&"rejuvenate":
			_healing = HEAL_TIME
			_heal_owed = 0.0
		&"iron_hide":
			_hide_left = HIDE_TIME
			actor.damage_taken_multiplier = HIDE_MULTIPLIER
		&"immunity":
			actor.cleanse(IMMUNITY_TIME)
		&"recall":
			_recall_left = RECALL_TIME
	if actor.uses_mana:
		actor.mana -= mana_cost
	cooldown_remaining = cooldown
	cast.emit()
	preload("res://scripts/sfx.gd").play_at(actor, &"pulso" if kind == &"blink" else &"aturdido", -8.0)
	return true


func _physics_process(delta: float) -> void:
	cooldown_remaining = maxf(cooldown_remaining - delta, 0.0)
	if _recall_left > 0.0:
		_recall_left -= delta
		var traveller := get_parent()
		if traveller == null or not traveller.is_alive():
			_recall_left = 0.0
		elif _recall_left <= 0.0:
			traveller.position = home_of(traveller)
			traveller.reset_physics_interpolation()
			preload("res://scripts/sfx.gd").play_at(traveller, &"pulso", -6.0)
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
