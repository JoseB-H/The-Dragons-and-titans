extends "res://scripts/frontier_hud.gd"

func _mode_title() -> String:
	return "EL PACTO · MOBA"

func _mode_objective() -> String:
	return "Destruye las defensas de la jaula" if arena.rival_core.shielded else "¡Jaula rival vulnerable!"

func _banner_title(side: int) -> String:
	var core: Node3D = _banner_actor(side)
	return "Escudo del titán" if core.shielded else "Jaula del titán"

func _player_level() -> int:
	return arena.level_of(arena.player)

func _player_xp_fraction() -> float:
	if arena.level_of(arena.player) >= arena.MAX_LEVEL:
		return 1.0
	return fmod(float(arena.experience.get(arena.player,0)),float(arena.XP_PER_LEVEL))/float(arena.XP_PER_LEVEL)

func _player_gold() -> Vector2i:
	return Vector2i(int(arena.wallets.get(arena.player, 0)), arena.GOLD_CAP)


func _upgrade_ranks() -> Array:
	return preload("res://scripts/ability_upgrades.gd").ranks_of(arena.upgrades.get(arena.player, {}))


func _player_score() -> int:
	return int(arena.experience.get(arena.player,0))

func _extra_lines() -> Array:
	return ["Oro %d · Tesoro %d/60" % [arena.wallets.get(arena.player,0),arena.team_gold[0]], "Oleada %d · M vista táctica" % arena.wave_number]


## Mientras la jaula tiene escudo, el estandarte muestra el escudo (como «Titan Shield» del original).
func _banner_value(side: int) -> String:
	if _banner_actor(side).shielded:
		return str(ceili(arena.cage_shield[side]))
	return super._banner_value(side)

func _banner_fraction(side: int) -> float:
	if _banner_actor(side).shielded:
		return arena.cage_shield[side] / arena.CAGE_SHIELD
	return super._banner_fraction(side)
