extends "res://scripts/frontier_hud.gd"

func _mode_title() -> String:
	return "HALVALAS · ARAM"

func _player_level() -> int:
	return arena.level_of(arena.player)


func _player_xp_fraction() -> float:
	if arena.level_of(arena.player) >= arena.MAX_LEVEL:
		return 1.0
	return fmod(float(arena.experience.get(arena.player, 0)), float(arena.XP_PER_LEVEL)) / float(arena.XP_PER_LEVEL)


## En Halvalas el oro va solo al banco del equipo: la barra muestra cuánto falta para que
## dispare la balista (75).
func _player_gold() -> Vector2i:
	return Vector2i(int(arena.bank[0]), 75)


func _upgrade_ranks() -> Array:
	return preload("res://scripts/ability_upgrades.gd").ranks_of(arena.upgrades.get(arena.player, {}))


func _mode_objective() -> String:
	return "Balista %d/75 · Maná %d/100" % [arena.bank[0],int(arena.player.mana)]

func _map_field(field: Rect2,factor: float) -> void:
	draw_rect(field,INK)
	draw_line(_map_position(field,Vector3(-42,0,0)),_map_position(field,Vector3(42,0,0)),EDGE,4*factor)
	for actor in arena._match_actors()+arena.constructs:
		if is_instance_valid(actor) and actor.can_act():
			draw_circle(_map_position(field,actor.position),3*factor,BLUE if actor.faction==1 else RED)
