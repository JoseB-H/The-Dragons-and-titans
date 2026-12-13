extends "res://scripts/siege_hud.gd"
## HUD de Proving Grounds con la distribución original. Reutiliza el HUD base y adapta
## los datos del tutorial (obelisco, santuario, jaula, bolsa de oro y puntos de mejora).

const SUBJECTS := ["Vuelo", "Obelisco", "Tesoro", "Dragón rival", "Torres elementales", "Santuario",
	"Jaula del titán", "Victoria", "Derrota"]


func _playing() -> bool:
	return arena.phase < arena.Phase.WON


func _elapsed() -> float:
	return arena.elapsed


func _mode_title() -> String:
	return "PROVING GROUNDS · TUTORIAL"


func _mode_objective() -> String:
	if arena.intro_time > 0:
		return "La jaula aliada · Aquí reaparecerás si caes"
	var instruction: String = arena.INSTRUCTIONS[arena.phase]
	if arena.player.has_node("GuitarAura"):
		instruction = instruction.replace("E para el pulso", "E para el aura de la guitarra")
	if arena.player.original_controls:
		instruction = instruction.replace("Vuela con WASD", "Vuela con clic derecho o Shift")
		instruction = instruction.replace("Usa clic para disparar, Q para un tiro potente", "Usa Q o clic para disparar, W para un tiro potente")
	return instruction


func _banner_title(side: int) -> String:
	if side == 0:
		return "Obelisco"
	return "Jaula del titán" if arena.phase >= arena.Phase.CAGE else "Escudo del santuario"


func _banner_actor(side: int) -> Node3D:
	if side == 0:
		return arena.obelisk
	return arena.cage if arena.phase >= arena.Phase.CAGE else arena.shrine


func _team_counts() -> Array:
	return [arena.defeats, arena.deaths]


func _extra_lines() -> Array:
	return ["Oro %d/%d" % [arena.purse, arena.LIMIT]]


func _player_level() -> int:
	return 1 + arena.points + arena.upgrades


## Bolsa de oro del tutorial (tope LIMIT).
func _player_gold() -> Vector2i:
	return Vector2i(arena.purse, arena.LIMIT)


## En el tutorial se sube de nivel al depositar la bolsa llena: la experiencia avanza con ella.
func _player_xp_fraction() -> float:
	return float(arena.purse) / arena.LIMIT


func _player_score() -> int:
	return arena.defeats * 10 + arena.upgrades * 50


func _draw() -> void:
	if not is_instance_valid(arena) or arena.obelisk == null:
		return
	super._draw()
	var viewport := get_viewport_rect().size
	var center := viewport.x * 0.5
	if _playing() and arena.purse >= arena.LIMIT:
		KIT.text(self, Vector2(0, 96), "La bolsa de oro está llena", 24, KIT.GOLD_TEXT, HORIZONTAL_ALIGNMENT_CENTER, viewport.x)
	if arena.points > 0 and _playing():
		KIT.text(self, Vector2(center - 150, viewport.y - 112), "Tienes un punto de mejora", 13, Color(0.95, 0.93, 0.88),
			HORIZONTAL_ALIGNMENT_CENTER, 300)
	if not _playing():
		var won: bool = arena.phase == arena.Phase.WON
		KIT.outcome_emblem(self, Vector2(center, viewport.y * 0.3), 0.82, won, "¡VICTORIA!" if won else "DERROTA")


func _draw_world_bars() -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	var units: Array = [arena.player, arena.rival]
	units.append_array(arena.minions)
	for unit in units:
		if not is_instance_valid(unit) or not unit.is_alive() or not unit.visible:
			continue
		var anchor: Vector3 = unit.global_position + Vector3.UP * 2.1
		if camera.is_position_behind(anchor):
			continue
		var is_player: bool = unit == arena.player
		var point := camera.unproject_position(anchor)
		if not get_viewport_rect().grow(80.0).has_point(point):
			continue
		KIT.nameplate(self, point, float(unit.current_health) / maxf(1.0, unit.max_health),
			KIT.LIFE if unit.faction == 1 else KIT.TEAM_RED, arena.player.profile_name if is_player else "",
			_player_level() if is_player else 0)


func _map_field(field: Rect2, _scale_factor: float) -> void:
	KIT.gradient_rect(self, field, Color(0.2, 0.19, 0.17), Color(0.1, 0.09, 0.08))
	var lane_start := _map_point(field, arena.BASE)
	var lane_end := _map_point(field, arena.cage.position)
	draw_line(lane_start, lane_end, Color(0.55, 0.46, 0.33, 0.8), 7.0, true)
	draw_rect(Rect2(_map_point(field, Vector3(38, 0, -9)), Vector2(field.size.x * 0.12, field.size.y * 0.4)), Color(0.55, 0.12, 0.05, 0.8))
	for structure in [arena.obelisk, arena.shrine, arena.cage]:
		if is_instance_valid(structure) and structure.is_alive():
			var p := _map_point(field, structure.position)
			draw_colored_polygon(PackedVector2Array([p + Vector2(0, -6), p + Vector2(6, 0), p + Vector2(0, 6), p + Vector2(-6, 0)]),
				KIT.TEAM_BLUE.lightened(0.3) if structure.faction == 1 else KIT.TEAM_RED)
	for tower in arena.towers:
		if tower.is_alive():
			draw_rect(Rect2(_map_point(field, tower.position) - Vector2(3, 3), Vector2(6, 6)), KIT.TEAM_RED)
	for unit in arena.minions:
		if is_instance_valid(unit) and unit.is_alive():
			draw_circle(_map_point(field, unit.position), 2.5, KIT.TEAM_RED.lightened(0.2))
	KIT.gem(self, _map_point(field, arena.goal), Color("#b8f040"), 4.0)
	draw_circle(_map_point(field, arena.player.position), 4.5, Color.WHITE)
	draw_arc(_map_point(field, arena.player.position), 6.5, 0, TAU, 16, KIT.LIFE, 1.5, true)


func _map_point(field: Rect2, point: Vector3) -> Vector2:
	return field.position + field.size * Vector2((point.x + 48.0) / 96.0, (point.z + 22.0) / 44.0)
