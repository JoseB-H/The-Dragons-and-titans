extends "res://scripts/siege_hud.gd"
## HUD del original para los modos de un contra uno que heredan de arena.gd (Santuario de
## balizas y Mire Bog). Sustituye al panel de texto del prototipo:
## - estandartes con la vida del jugador y del rival, y reloj;
## - cinta con el nombre del modo y el dragón del jugador arriba a la izquierda;
## - panel de objetivo a la derecha;
## - barra de acciones, nivel y experiencia abajo;
## - minimapa con el jugador, el rival y los puntos de interés del modo (`_map_marks()`).
## La Arena de vuelo (prototipo T02–T05) conserva su panel de texto.

var mode_title := "ARENA"
var rival_title := "Rival"
## Medio lado del mapa en metros: el minimapa va de -map_half a +map_half.
var map_half := 20.0
var _clock := 0.0


## Pone el HUD sobre la capa de controles del modo y oculta el panel de texto.
static func attach(match_arena: Node3D, title: String, rival: String, half: float) -> Control:
	var hud: Control = load("res://scripts/duel_hud.gd").new()
	hud.name = "DuelHud"
	hud.mode_title = title
	hud.rival_title = rival
	hud.map_half = half
	hud.setup(match_arena)
	match_arena.hud.get_node("Panel").hide()
	# El panel de resultado se dibuja por encima del HUD.
	match_arena.hud.add_child(hud)
	match_arena.hud.move_child(hud, 0)
	return hud


func _process(delta: float) -> void:
	if is_instance_valid(arena) and arena.state == 0:
		_clock += delta
	queue_redraw()


func _elapsed() -> float:
	return _clock


func _mode_title() -> String:
	return mode_title


func _mode_objective() -> String:
	var text: String = arena._objective_text()
	return text.left(1).to_upper() + text.substr(1)


func _banner_title(side: int) -> String:
	return arena.player.profile_name if side == 0 else rival_title


func _banner_actor(side: int) -> Node3D:
	return arena.player if side == 0 else arena.enemy


func _allies() -> Array:
	return [[arena.player.profile_name, arena.player, true]]


func _draw_world_bars() -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	for unit: Node3D in arena._match_actors():
		if not unit.is_alive():
			continue
		var anchor: Vector3 = unit.global_position + Vector3.UP * 2.1
		if camera.is_position_behind(anchor):
			continue
		var point := camera.unproject_position(anchor)
		if not get_viewport_rect().grow(80.0).has_point(point):
			continue
		var mine: bool = unit == arena.player
		KIT.nameplate(self, point, float(unit.current_health) / maxf(1.0, unit.max_health),
			KIT.LIFE if mine else KIT.TEAM_RED, arena.player.profile_name if mine else "", 0, 64.0)


func _map_field(field: Rect2, _scale_factor: float) -> void:
	draw_rect(field, Color(0.13, 0.1, 0.08))
	var marks: Array = arena.call("_map_marks") if arena.has_method("_map_marks") else []
	for mark: Array in marks:
		var point := _map_point(field, mark[0])
		draw_arc(point, 6.0, 0.0, TAU, 18, mark[1], 2.0, true)
		draw_circle(point, 2.0, mark[1])
	for unit: Node3D in arena._match_actors():
		if not unit.is_alive():
			continue
		var mine: bool = unit == arena.player
		draw_circle(_map_point(field, unit.global_position), 5.0 if mine else 4.0, Color.WHITE if mine else RED)


func _map_point(field: Rect2, at: Vector3) -> Vector2:
	var fraction := Vector2(at.x, at.z) / (map_half * 2.0) + Vector2(0.5, 0.5)
	return field.position + field.size * fraction.clamp(Vector2.ZERO, Vector2.ONE)
