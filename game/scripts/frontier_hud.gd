extends "res://scripts/siege_hud.gd"


func _mode_title() -> String:
	return "FRONTERA DE CENIZA · 5v5"


func _mode_objective() -> String:
	if arena.rival_core.shielded:
		var remaining: int = arena.defenses[1].filter(func(tower): return tower.is_alive()).size()
		return "Torres rivales en pie · %d/3" % remaining
	return "Destruye el núcleo ígneo"


func _team_counts() -> Array:
	return [arena.scores[0], arena.scores[1]]


func _extra_lines() -> Array:
	return ["Oleada %d · M vista táctica" % arena.wave_number]


## Niveles de los modos con progresión por bajas (frontier_levels.gd); el MOBA y Capture
## Points sobrescriben estos métodos con la suya.
func _player_level() -> int:
	return arena.level_of(arena.player) if arena.has_method("level_of") else 1


func _player_xp_fraction() -> float:
	if not "experience" in arena:
		return 0.0
	if arena.level_of(arena.player) >= arena.MAX_LEVEL:
		return 1.0
	return fmod(float(arena.experience.get(arena.player, 0)), float(arena.XP_PER_LEVEL)) / float(arena.XP_PER_LEVEL)


func _upgrade_ranks() -> Array:
	if not "upgrades" in arena:
		return []
	return preload("res://scripts/ability_upgrades.gd").ranks_of(arena.upgrades.get(arena.player, {}))


func _allies() -> Array:
	var rows := []
	for ally in arena.teams[0]:
		var is_player: bool = ally == arena.player
		rows.append([arena.player.profile_name if is_player else "Ala %d" % arena.teams[0].find(ally), ally, is_player])
	return rows


func _draw() -> void:
	super._draw()
	if not is_instance_valid(arena) or arena.state != 0 or not arena.tactical_open:
		return
	var viewport := get_viewport_rect().size
	var size := Vector2(minf(viewport.x - 100.0, 910.0), minf(viewport.y - 155.0, 500.0))
	var frame := Rect2((viewport - size) / 2, size)
	_panel(frame)
	_caption(frame.position + Vector2(24, 34), _mode_title() + "  /  VISTA TÁCTICA", GOLD, 22)
	_caption(Vector2(frame.position.x + 24, frame.end.y - 18), "M · Cerrar  |  Círculos: dragones  ·  Cuadrados: torres  ·  Rombos: núcleos", Color.WHITE, 15)
	var field := Rect2(frame.position + Vector2(22, 56), frame.size - Vector2(44, 106))
	KIT.carved_frame(self, field)
	_map_field(field, 1.8)


func _map_field(field: Rect2, scale_factor: float) -> void:
	draw_rect(field, Color(0.1, 0.14, 0.15))
	draw_rect(Rect2(field.position + Vector2(field.size.x / 2, 0), Vector2(field.size.x / 2, field.size.y)), Color(0.2, 0.11, 0.09))
	for z in [-15.0, 0.0, 15.0]:
		var start := _map_position(field, Vector3(-35, 0, z))
		var end := _map_position(field, Vector3(35, 0, z))
		draw_line(start, end, Color(0.68, 0.53, 0.39, 0.65), 3.0 * scale_factor, true)
		draw_line(_map_position(field, Vector3(-40, 0, 0)), start, EDGE, 2.0 * scale_factor, true)
		draw_line(end, _map_position(field, Vector3(40, 0, 0)), EDGE, 2.0 * scale_factor, true)
	for unit in arena.constructs:
		if is_instance_valid(unit) and unit.is_alive():
			draw_circle(_map_position(field, unit.position), 2.0 * scale_factor,
				BLUE if unit.faction == 1 else RED)
	for unit in arena._match_actors():
		if not unit.is_alive():
			continue
		var point := _map_position(field, unit.position)
		var color := BLUE if unit.faction == 1 else RED
		if unit == arena.home_core or unit == arena.rival_core:
			var radius := 7.0 * scale_factor
			draw_colored_polygon(PackedVector2Array([point + Vector2.UP * radius, point + Vector2.RIGHT * radius,
				point + Vector2.DOWN * radius, point + Vector2.LEFT * radius]), color)
		elif unit in arena.bots or unit == arena.player:
			draw_circle(point, (4.4 if unit == arena.player else 3.0) * scale_factor, Color.WHITE if unit == arena.player else color)
		else:
			var size := Vector2.ONE * 7.0 * scale_factor
			draw_rect(Rect2(point - size / 2, size), color)
			# Torre elemental: punto del color de su elemento en el centro.
			var kind = unit.get("element")
			if kind != null and unit.ELEMENT_COLORS.has(kind):
				draw_circle(point, 2.9 * scale_factor, Color(0.05, 0.05, 0.06))
				draw_circle(point, 2.1 * scale_factor, unit.ELEMENT_COLORS[kind])


func _map_position(field: Rect2, point: Vector3) -> Vector2:
	return field.position + field.size * (Vector2(point.x / 100.0, point.z / 56.0) + Vector2(0.5, 0.5))
