extends Control
## HUD de partida con la distribución del original (verificado en ambos videos de referencia):
## estandartes de objetivo y reloj arriba al centro; cinta, bajas y aliados arriba a la
## izquierda; jugador, nivel y barras abajo a la izquierda; orbes y ranuras abajo al
## centro; minimapa con marco tallado abajo a la derecha; panel de objetivo a la derecha.
## Cada modo aporta sus datos sobrescribiendo los métodos `_mode_*`, `_player_*`,
## `_banner_*`, `_center_gems`, `_titan_bars`, `_allies`, `_team_counts` y `_extra_lines`.

const KIT := preload("res://scripts/hud_kit.gd")
const BLUE := Color(0.4, 0.85, 1.0)
const RED := Color(1.0, 0.49, 0.3)
const INK := Color(0.06, 0.07, 0.10, 0.94)
const EDGE := Color(0.56, 0.43, 0.32)
const GOLD := Color(0.98, 0.86, 0.68)

const SPELL_GLYPHS := {&"blink": &"blink", &"rejuvenate": &"heal", &"iron_hide": &"hide", &"immunity": &"immune"}
const SPELL_TINTS := {&"blink": Color("#8fd0ff"), &"heal": Color("#7de08a"), &"hide": Color("#c9b08a"), &"immune": Color("#f2e27a")}

var arena: Node3D
var _font := KIT.FONT
## Anuncio de partida (video B 2:00: «We have taken a capture point» en una banda verde a
## todo lo ancho bajo los estandartes). Verde para el equipo del jugador, rojo para el rival.
const ANNOUNCE_TIME := 3.5
var announcement := ""
var announcement_ally := true
var _announcement_at := -100.0


func setup(match_arena: Node3D) -> void:
	arena = match_arena
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _draw() -> void:
	if not is_instance_valid(arena):
		return
	var viewport := get_viewport_rect().size
	_draw_objective_bar(viewport)
	_draw_announcement(viewport)
	_draw_action_bar(viewport)
	_draw_player_block(viewport)
	if _playing():
		_draw_world_bars()
		_draw_top_left(viewport)
		_draw_objective_panel(viewport)
		_draw_map(Rect2(viewport - Vector2(252, 172), Vector2(238, 158)))


# --- Datos que cada modo puede sobrescribir -------------------------------------------

func _playing() -> bool:
	return arena.state == 0


func _elapsed() -> float:
	return arena.elapsed


func _mode_title() -> String:
	return "ASEDIO DE LA CALDERA"


func _mode_objective() -> String:
	return "Derriba la torre rival" if arena.rival_core.shielded else "Destruye el núcleo rival"


func _banner_title(side: int) -> String:
	var core: Node3D = arena.home_core if side == 0 else arena.rival_core
	return "Escudo del núcleo" if core.shielded else "Núcleo"


func _banner_actor(side: int) -> Node3D:
	return arena.home_core if side == 0 else arena.rival_core


## Valor y fracción del estandarte; por defecto, la vida de la estructura.
func _banner_value(side: int) -> String:
	var actor := _banner_actor(side)
	return str(int(actor.current_health)) if is_instance_valid(actor) else "0"


func _banner_fraction(side: int) -> float:
	var actor := _banner_actor(side)
	return float(actor.current_health) / maxf(1.0, actor.max_health) if is_instance_valid(actor) else 0.0


## Colores de las gemas entre los estandartes (runas, puntos). Vacío: sin gemas.
func _center_gems() -> Array:
	return []


## Barras finas bajo los estandartes (carga del titán). Vacío: sin barras.
func _titan_bars() -> Array:
	return []


## Filas [nombre, actor, es_jugador] de la lista de aliados.
func _allies() -> Array:
	return []


## [bajas, muertes] del equipo. Vacío: no se muestra.
func _team_counts() -> Array:
	return []


func _extra_lines() -> Array:
	return []


func _player_level() -> int:
	return 1


func _player_xp_fraction() -> float:
	return 0.0


func _player_score() -> int:
	return -1


# --- Regiones --------------------------------------------------------------------------

func _draw_objective_bar(viewport: Vector2) -> void:
	var center := viewport.x * 0.5
	var gems := _center_gems()
	var gap := 22.0 + 7.0 * float(gems.size() > 0)
	for side in 2:
		var actor := _banner_actor(side)
		var rect := Rect2(Vector2(center - gap - 292 if side == 0 else center + gap, 6), Vector2(292, 36))
		var fraction := _banner_fraction(side)
		var value := _banner_value(side)
		KIT.banner(self, rect, _banner_title(side), value, fraction, KIT.TEAM_BLUE if side == 0 else KIT.TEAM_RED, side == 1)
	var bars := _titan_bars()
	for side in bars.size():
		var x := center - gap - 238 if side == 0 else center + gap + 10
		KIT.pill_bar(self, Rect2(x, 46, 228, 8), bars[side], KIT.ARCANE if side == 0 else Color("#a8203a"), false)
	for i in gems.size():
		KIT.gem(self, Vector2(center, 12 + 13 * i if gems.size() <= 3 else 10 + 9 * i), gems[i], 5.0 if gems.size() <= 3 else 3.6)
	var seconds := int(_elapsed())
	KIT.text(self, Vector2(center + gap + 300, 30), "%02d:%02d" % [floori(seconds / 60.0), seconds % 60], 17, Color(0.85, 0.85, 0.82))


## Muestra un anuncio durante ANNOUNCE_TIME segundos de partida.
func announce(text: String, ally := true) -> void:
	announcement = text
	announcement_ally = ally
	_announcement_at = _elapsed()


func announcement_visible() -> bool:
	return announcement != "" and _elapsed() - _announcement_at < ANNOUNCE_TIME


func _draw_announcement(viewport: Vector2) -> void:
	if not announcement_visible():
		return
	var age := _elapsed() - _announcement_at
	var alpha := clampf(age / 0.12, 0.0, 1.0) * clampf((ANNOUNCE_TIME - age) / 0.6, 0.0, 1.0)
	var tint := Color(0.36, 0.95, 0.38) if announcement_ally else Color(1.0, 0.36, 0.26)
	var top := 60.0
	var band := Color(tint.darkened(0.55), 0.62 * alpha)
	var clear := Color(band, 0.0)
	# Banda que se desvanece hacia los lados.
	var points := PackedVector2Array([Vector2(0, top), Vector2(viewport.x * 0.2, top), Vector2(viewport.x * 0.8, top), Vector2(viewport.x, top),
		Vector2(viewport.x, top + 38), Vector2(viewport.x * 0.8, top + 38), Vector2(viewport.x * 0.2, top + 38), Vector2(0, top + 38)])
	var colors := PackedColorArray([clear, band, band, clear, clear, band, band, clear])
	for quad in [[0, 1, 6, 7], [1, 2, 5, 6], [2, 3, 4, 5]]:
		draw_polygon(PackedVector2Array([points[quad[0]], points[quad[1]], points[quad[2]], points[quad[3]]]),
			PackedColorArray([colors[quad[0]], colors[quad[1]], colors[quad[2]], colors[quad[3]]]))
	draw_line(Vector2(viewport.x * 0.2, top), Vector2(viewport.x * 0.8, top), Color(tint, 0.5 * alpha), 1.0)
	draw_line(Vector2(viewport.x * 0.2, top + 38), Vector2(viewport.x * 0.8, top + 38), Color(tint, 0.5 * alpha), 1.0)
	KIT.text(self, Vector2(0, top + 28), announcement, 26, Color(tint.lightened(0.25), alpha), HORIZONTAL_ALIGNMENT_CENTER, viewport.x)


func _draw_top_left(viewport: Vector2) -> void:
	KIT.ribbon(self, Rect2(8, 6, 252, 22), _mode_title())
	var y := 46.0
	var counts := _team_counts()
	if counts.size() == 2:
		KIT.text(self, Vector2(12, y), "Bajas del equipo", 12, Color("#d8cf8a"))
		KIT.text(self, Vector2(132, y), "%02d" % counts[0], 13, KIT.XP)
		KIT.text(self, Vector2(160, y), "Muertes", 12, Color("#d06a5a"))
		KIT.text(self, Vector2(222, y), "%02d" % counts[1], 13, Color("#ff4a3a"))
		y += 10.0
	for row in _allies():
		var actor: Node3D = row[1]
		var crest := Rect2(12, y + 4, 26, 26)
		KIT.gradient_rect(self, crest, KIT.TEAM_BLUE.darkened(0.2), KIT.TEAM_BLUE.darkened(0.75))
		draw_rect(crest, KIT.BRONZE_DARK, false, 1.5)
		KIT.text(self, crest.position + Vector2(0, 18), String(row[0]).left(1), 14, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 26)
		var alive: bool = actor.is_alive()
		KIT.text(self, Vector2(44, y + 14), String(row[0]) if alive else String(row[0]) + " · caído",
			12, KIT.GOLD_TEXT if row[2] else Color(0.92, 0.92, 0.92))
		var bar := Rect2(44, y + 19, 88, 5)
		draw_rect(bar.grow(1), Color(0, 0, 0, 0.85))
		var fill := bar
		fill.size.x *= float(actor.current_health) / maxf(1.0, actor.max_health)
		KIT.gradient_rect(self, fill, KIT.LIFE.lightened(0.2), KIT.LIFE.darkened(0.4))
		draw_rect(Rect2(44, y + 26, 88, 2), KIT.MANA.darkened(0.2))
		y += 33.0


func _draw_player_block(viewport: Vector2) -> void:
	var base := Vector2(14, viewport.y - 96)
	var player: Node3D = arena.player
	# Icono de conversación verde y nombre, como en el original.
	draw_circle(base + Vector2(8, -6), 7.5, KIT.LIFE.darkened(0.2))
	draw_circle(base + Vector2(6, -8), 3.0, KIT.LIFE.lightened(0.4))
	KIT.text(self, base + Vector2(20, 0), "%s · %s" % [player.profile_name, player.equipment_name], 13, Color.WHITE)
	var score := _player_score()
	if score >= 0:
		KIT.text(self, base + Vector2(14, 22), "Puntaje:", 13, KIT.SCORE.darkened(0.15))
		KIT.text(self, base + Vector2(92, 23), str(score), 19, KIT.SCORE)
	KIT.level_shield(self, base + Vector2(0, 36), _player_level())
	KIT.pill_bar(self, Rect2(base + Vector2(52, 44), Vector2(150, 11)), _player_xp_fraction(), KIT.XP)
	var mana_fraction: float = player.mana / 100.0 if player.uses_mana else 1.0
	KIT.pill_bar(self, Rect2(base + Vector2(52, 66), Vector2(150, 11)), mana_fraction, KIT.ARCANE)


func _draw_action_bar(viewport: Vector2) -> void:
	var player: Node3D = arena.player
	var original: bool = player.original_controls
	var slots := [["Weapon", "Clic", &"breath", Color("#f08a2a")], ["PowerWeapon", "Q", &"power", Color("#3fe0a8")],
		["PulseAbility", "E", &"pulse", Color("#4aa8ff")]]
	var count := slots.size() + (2 if original else 0)
	var size := 50.0
	var step := 56.0
	var width := count * step - 6.0
	var left := viewport.x * 0.5 - width * 0.5
	var y := viewport.y - 62.0
	KIT.gradient_rect(self, Rect2(left - 50, y - 6, width + 100, size + 12), Color(0.06, 0.05, 0.04, 0.0), Color(0.02, 0.02, 0.02, 0.85))
	var aura: bool = player.has_node("GuitarAura")
	if aura:
		slots[2] = ["GuitarAura", "E", &"aura", Color("#ff73a0")]
	for i in slots.size():
		var node: Node = player.get_node(slots[i][0])
		var remaining: float = node.cooldown_remaining
		var total: float = maxf(0.01, node.cooldown)
		KIT.slot(self, Rect2(left + step * i, y, size, size), slots[i][1], remaining, remaining / total,
			slots[i][2], slots[i][3], player.can_act())
	if original:
		# Hechizos D y F del jinete (Blink y Rejuvenate, provisionales).
		for i in 2:
			var spell: Node = player.get_node_or_null(["SpellD", "SpellF"][i])
			var remaining: float = spell.cooldown_remaining if spell != null else 0.0
			var total: float = maxf(0.01, spell.cooldown) if spell != null else 1.0
			var glyph: StringName = SPELL_GLYPHS.get(spell.kind, &"spell") if spell != null else &"spell"
			KIT.slot(self, Rect2(left + step * (slots.size() + i), y, size, size), ["D", "F"][i], remaining, remaining / total,
				glyph, SPELL_TINTS.get(glyph, Color("#b9a27a")), spell != null and player.can_act())
	var life: float = float(player.current_health) / maxf(1.0, player.max_health)
	KIT.orb(self, Vector2(left - 46, y + 22), 34, life, KIT.LIFE, str(int(player.current_health)), false)
	var mana: float = player.mana / 100.0 if player.uses_mana else 1.0
	KIT.orb(self, Vector2(left + width + 44, y + 22), 32, mana, KIT.MANA if player.uses_mana else KIT.MANA.darkened(0.35),
		str(int(player.mana)) if player.uses_mana else "", true)


func _draw_objective_panel(viewport: Vector2) -> void:
	var lines := [_mode_objective()]
	lines.append_array(_extra_lines())
	var hint := _controls_hint()
	if arena.player.waiting_for_release():
		hint = "Suelta las teclas y el clic para continuar."
	var width := 196.0
	var height := KIT.panel_height(width, "Objetivo", lines, hint)
	KIT.panel(self, Rect2(viewport.x - width - 12, 84, width, height), "Objetivo", lines, hint)
	if not arena.player.is_alive() and arena.has_method("seconds_to_respawn"):
		KIT.text(self, Vector2(0, viewport.y * 0.42), "Reaparición en %d s" % arena.seconds_to_respawn(),
			30, KIT.GOLD_TEXT, HORIZONTAL_ALIGNMENT_CENTER, viewport.x)


func _controls_hint() -> String:
	if arena.player.original_controls:
		return "Clic der./Shift volar · Espacio atrás · Rueda zoom"
	return "WASD / clic der. · Espacio atrás · Rueda zoom"


func _draw_world_bars() -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	var actors: Array[Node3D] = arena._match_actors()
	for unit in actors:
		if not unit.is_alive():
			continue
		var dragon: bool = unit in arena.bots or unit == arena.player
		var anchor: Vector3 = unit.global_position + Vector3.UP * (2.1 if dragon else 1.6)
		if camera.is_position_behind(anchor):
			continue
		var point := camera.unproject_position(anchor)
		# Fuera de pantalla la proyección da coordenadas enormes que no se pueden dibujar.
		if not get_viewport_rect().grow(80.0).has_point(point):
			continue
		var title: String = arena.player.profile_name if unit == arena.player else ""
		KIT.nameplate(self, point, float(unit.current_health) / maxf(1.0, unit.max_health),
			KIT.LIFE if unit.faction == 1 else KIT.TEAM_RED, title, _player_level() if unit == arena.player else 0,
			64.0 if dragon else 72.0)


func _draw_map(rect: Rect2) -> void:
	KIT.carved_frame(self, rect)
	_map_field(rect, 1.0)


func _map_field(field: Rect2, _scale_factor: float) -> void:
	draw_rect(field, Color(0.13, 0.1, 0.08))
	draw_line(field.position + Vector2(0, field.size.y / 2), field.end - Vector2(0, field.size.y / 2), EDGE)
	for unit in arena._match_actors():
		if not unit.is_alive():
			continue
		var fraction := Vector2(unit.position.x, unit.position.z) / 22.0 + Vector2(0.5, 0.5)
		var point := field.position + field.size * fraction
		var color := BLUE if unit.faction == 1 else RED
		if unit == arena.home_core or unit == arena.rival_core:
			draw_rect(Rect2(point - Vector2(4, 4), Vector2(8, 8)), color)
		elif unit == arena.home_tower or unit == arena.rival_tower:
			draw_rect(Rect2(point - Vector2(2, 2), Vector2(4, 4)), color)
		else:
			draw_circle(point, 5.0 if unit == arena.player else 3.5, Color.WHITE if unit == arena.player else color)


# --- Utilidades que usan los modos hijos -----------------------------------------------

func _panel(rect: Rect2) -> void:
	KIT.panel(self, rect)


func _bar(rect: Rect2, actor: Node3D, color: Color) -> void:
	draw_rect(rect.grow(1.0), INK)
	var fill := rect
	fill.size.x *= float(actor.current_health) / actor.max_health
	draw_rect(fill, color)


func _caption(point: Vector2, text: String, color: Color, font_size: int) -> void:
	KIT.text(self, point, text, font_size, color)
