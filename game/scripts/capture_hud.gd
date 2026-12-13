extends "res://scripts/frontier_hud.gd"

func _mode_title() -> String:
	return "CAPTURE POINTS · 5v5"

func _mode_objective() -> String:
	return "Puntos aliados %d/5 · Rivales %d/5" % [arena.owners.count(1),arena.owners.count(2)]

func _map_field(field: Rect2, factor: float) -> void:
	super._map_field(field,factor)
	for i in arena.POINTS.size():
		var color: Color = [GOLD,BLUE,RED][arena.owners[i]]
		draw_arc(_map_position(field,arena.POINTS[i]),6*factor,0,TAU,16,color,2,true)

func _center_gems() -> Array:
	var gems := []
	for owner in arena.owners:
		gems.append([KIT.RUNE_GREEN,KIT.TEAM_BLUE,KIT.TEAM_RED][owner])
	return gems

func _player_level() -> int:
	return int(arena.level.get(arena.player,1))

func _player_xp_fraction() -> float:
	if int(arena.level.get(arena.player,1)) >= arena.MAX_LEVEL:
		return 1.0
	return fmod(float(arena.xp.get(arena.player,0)),30.)/30.

func _ally_level(actor: Node3D) -> int:
	return int(arena.level.get(actor, 1))


func _player_gold() -> Vector2i:
	return Vector2i(int(arena.gold.get(arena.player, 0)), arena.GOLD_CAP)


func _upgrade_ranks() -> Array:
	return preload("res://scripts/ability_upgrades.gd").ranks_of(arena.upgrades.get(arena.player, {}))


func _player_score() -> int:
	return int(arena.xp.get(arena.player,0))

func _extra_lines() -> Array:
	return ["Oro %d" % arena.gold.get(arena.player,0),
		"Regreso %.1f s" % arena.home_time if arena.home_time > 0 else "T · Volver a base",
		"1–5 · Portal aliado desde base"]
