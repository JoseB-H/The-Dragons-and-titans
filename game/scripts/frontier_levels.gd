extends "res://scripts/frontier.gd"
## Frontera con niveles por bajas cercanas: la usan Halvalas (ARAM), donde el oro se
## deposita solo (wiki), y Nethergate. El MOBA y Capture Points tienen su propia
## progresión por depósito de oro.

## Niveles y mejoras como en el MOBA: 1 punto por nivel y nivel máximo 15 (guía de runas,
## verificado). Sin depósito en el tesoro: cada esbirro (10) o dragón (25) abatido da esa
## experiencia al aliado más cercano. Cifras provisionales.
const UPGRADES := preload("res://scripts/ability_upgrades.gd")
const XP_PER_LEVEL := 30
const MAX_LEVEL := 15
const CLAW_DAMAGE := 4
const SCALE_HEALTH := 20
const AWARD_RADIUS := 14.0
var experience := {}
var points := {}
var upgrades := {}
var upgrade_panel: Control
const MINION_XP := 10
const DRAGON_XP := 25


func _ready() -> void:
	super._ready()
	for side in 2:
		for dragon in teams[side]:
			experience[dragon] = 0
			points[dragon] = 0
			upgrades[dragon] = UPGRADES.empty()
	_build_upgrades()
	preload("res://scripts/runes.gd").on_level(player, 1)


func _spawn_wave() -> void:
	super._spawn_wave()
	for unit in constructs:
		if not unit.has_meta("xp_hook"):
			unit.set_meta("xp_hook", true)
			unit.died.connect(func(): _grant(unit.position, 2 - unit.faction, MINION_XP))


func _record_defeat(dragon: Node3D) -> void:
	super._record_defeat(dragon)
	_grant(dragon.position, 2 - dragon.faction, DRAGON_XP)


func level_of(dragon: Node3D) -> int:
	return mini(MAX_LEVEL, 1 + floori(experience.get(dragon, 0) / float(XP_PER_LEVEL)))


## Experiencia para el dragón del bando más cercano a la baja (el oro se deposita solo).
func _grant(at: Vector3, side: int, value: int) -> void:
	var nearest: Node3D
	var best := AWARD_RADIUS
	for dragon in teams[side]:
		var distance: float = dragon.position.distance_to(at)
		if dragon.can_act() and distance < best:
			nearest = dragon
			best = distance
	if nearest == null or not experience.has(nearest):
		return
	var before := level_of(nearest)
	experience[nearest] += value
	var gained := level_of(nearest) - before
	if gained <= 0:
		return
	nearest.max_health += 5 * gained
	if nearest.has_method("grow_mana"):
		nearest.grow_mana(gained)
	points[nearest] += gained
	preload("res://scripts/level_up_fx.gd").celebrate(self, nearest, level_of(nearest))
	preload("res://scripts/runes.gd").on_level(nearest, level_of(nearest))
	if nearest == player:
		_refresh_upgrades()
	else:
		while points[nearest] > 0:
			spend(nearest, "claws" if upgrades[nearest].claws <= upgrades[nearest].scales else "scales")


func spend(dragon: Node3D, kind: String) -> bool:
	if int(points.get(dragon, 0)) <= 0 or not kind in UPGRADES.KINDS:
		return false
	points[dragon] -= 1
	upgrades[dragon][kind] += 1
	if kind in ["power", "weapon_e", "weapon_r"]:
		UPGRADES.apply_ability(dragon, kind)
	elif kind == "claws":
		dragon.weapon.damage += CLAW_DAMAGE
	else:
		dragon.max_health += SCALE_HEALTH
		dragon.current_health = mini(dragon.max_health, dragon.current_health + SCALE_HEALTH)
		dragon.health_changed.emit(dragon.current_health, dragon.max_health)
	if dragon == player:
		_refresh_upgrades()
	return true


func _build_upgrades() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	upgrade_panel = preload("res://scripts/upgrade_panel.gd").new()
	layer.add_child(upgrade_panel)
	upgrade_panel.chosen.connect(func(kind: String): spend(player, kind))
	_refresh_upgrades()


func _refresh_upgrades() -> void:
	if upgrade_panel != null:
		upgrade_panel.show_points(points.get(player, 0), state == MatchState.PLAYING, upgrades.get(player, {}))


func _finish_match(result: MatchState) -> void:
	super._finish_match(result)
	_refresh_upgrades()
