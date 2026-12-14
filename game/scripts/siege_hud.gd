extends Control
## HUD de partida con la distribución del original (verificado en ambos videos de referencia):
## estandartes de objetivo y reloj arriba al centro; cinta, bajas y aliados arriba a la
## izquierda; jugador, nivel y barras abajo a la izquierda; orbes y ranuras abajo al
## centro; minimapa con marco tallado abajo a la derecha; panel de objetivo a la derecha.
## Cada modo aporta sus datos sobrescribiendo los métodos `_mode_*`, `_player_*`,
## `_banner_*`, `_center_gems`, `_titan_bars`, `_allies`, `_team_counts` y `_extra_lines`.

const KIT := preload("res://scripts/hud_kit.gd")
const PORTRAITS := preload("res://scripts/dragon_portraits.gd")
const BLUE := Color(0.4, 0.85, 1.0)
const RED := Color(1.0, 0.49, 0.3)
const INK := Color(0.06, 0.07, 0.10, 0.94)
const EDGE := Color(0.56, 0.43, 0.32)
const GOLD := Color(0.98, 0.86, 0.68)

const SPELL_GLYPHS := {&"blink": &"blink", &"rejuvenate": &"heal", &"iron_hide": &"hide", &"immunity": &"immune", &"recall": &"recall"}
const SPELL_TINTS := {&"blink": Color("#8fd0ff"), &"heal": Color("#7de08a"), &"hide": Color("#c9b08a"), &"immune": Color("#f2e27a"), &"recall": Color("#b58cff")}
const SLOT_SIZE := 50.0
const SLOT_STEP := 56.0
const GROUP_GAP := 10.0
## Casillas de la barra tal como se dibujaron el último fotograma: [rect, clave], con clave
## &"q", &"w", &"portrait", &"e", &"r", &"d" o &"f". Las usan el árbol de mejoras y las pruebas.
var slot_rects: Array = []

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


## Oro que lleva encima el jugador y su tope. x < 0: el modo no usa oro.
func _player_gold() -> Vector2i:
	return Vector2i(-1, 0)


## Rangos de las cinco mejoras (Q, W, dragón, E, R). Vacío: el modo no tiene mejoras.
func _upgrade_ranks() -> Array:
	return []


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
	# Dragones del equipo con su retrato y el arma equipada, como en el original.
	for row in _allies():
		var actor: Node3D = row[1]
		var alive: bool = actor.is_alive()
		var portrait := Rect2(12, y + 4, 30, 30)
		KIT.dragon_portrait(self, portrait, KIT.portrait_color(_dragon_id(actor)), PORTRAITS.texture(_dragon_id(actor), self))
		if not alive:
			draw_rect(portrait, Color(0, 0, 0, 0.6))
		KIT.weapon_icon(self, Rect2(portrait.end - Vector2(12, 12), Vector2(15, 15)), _weapon_id(actor))
		var ally_level := _ally_level(actor)
		if ally_level > 0:
			var badge := Rect2(portrait.position - Vector2(3, 3), Vector2(14, 13))
			draw_rect(badge, Color("#5a1010"))
			draw_rect(badge, KIT.BRONZE_LIGHT, false, 1.0)
			KIT.text(self, badge.position + Vector2(0, 11), str(ally_level), 10, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, badge.size.x)
		KIT.text(self, Vector2(50, y + 14), String(row[0]) if alive else String(row[0]) + " · caído",
			12, KIT.GOLD_TEXT if row[2] else Color(0.92, 0.92, 0.92))
		var bar := Rect2(50, y + 19, 88, 5)
		draw_rect(bar.grow(1), Color(0, 0, 0, 0.85))
		var fill := bar
		fill.size.x *= float(actor.current_health) / maxf(1.0, actor.max_health)
		KIT.gradient_rect(self, fill, KIT.LIFE.lightened(0.2), KIT.LIFE.darkened(0.4))
		draw_rect(Rect2(50, y + 26, 88, 2), KIT.MANA.darkened(0.2))
		y += 37.0


## Runas activas: un rombo del color de cada tipo por runa, en filas de 10 (30 espacios).
func _draw_runes(at: Vector2, active: int) -> void:
	const RUNES := preload("res://scripts/runes.gd")
	KIT.text(self, at + Vector2(-2, 0), "Runas %d/%d" % [active, RUNES.SLOTS], 9, Color("#d8cf8a"))
	var page: Array[StringName] = RUNES.page_of(arena.player)
	for index in active:
		var kind: StringName = page[index]
		var center := at + Vector2(58 + (index % 10) * 6.5, -7 + floori(index / 10.0) * 6.5)
		var color: Color = RUNES.TYPES[kind]["color"]
		KIT.poly(self, PackedVector2Array([center + Vector2(0, -2.8), center + Vector2(2.8, 0), center + Vector2(0, 2.8), center + Vector2(-2.8, 0)]), color)


## Dragón de un actor: el perfil elegido por el jugador o el modelo del bot.
func _dragon_id(actor: Node3D) -> StringName:
	var id = actor.get("profile_id")
	if id == null or id == &"":
		id = actor.get("model_id")
	return id if id != null else &""


## Nivel de un aliado para la lista del equipo (0 = el modo no tiene niveles).
func _ally_level(actor: Node3D) -> int:
	if arena.has_method("level_of"):
		return arena.level_of(actor)
	return 0


func _weapon_id(actor: Node3D) -> StringName:
	var id = actor.get("equipment_id")
	return id if id != null else &""


func _draw_player_block(viewport: Vector2) -> void:
	var base := Vector2(14, viewport.y - 104)
	var player: Node3D = arena.player
	# Icono de conversación verde y nombre, como en el original.
	draw_circle(base + Vector2(8, -6), 7.5, KIT.LIFE.darkened(0.2))
	draw_circle(base + Vector2(6, -8), 3.0, KIT.LIFE.lightened(0.4))
	KIT.text(self, base + Vector2(20, 0), "%s · %s" % [player.profile_name, player.equipment_name], 13, Color.WHITE)
	var score := _player_score()
	if score >= 0:
		KIT.text(self, base + Vector2(14, 22), "Puntaje:", 13, KIT.SCORE.darkened(0.15))
		KIT.text(self, base + Vector2(92, 23), str(score), 19, KIT.SCORE)
	# Escudo de nivel y, a su derecha, la barra de oro (con tope) y debajo la de experiencia.
	KIT.level_shield(self, base + Vector2(0, 40), _player_level())
	var gold := _player_gold()
	if gold.x >= 0:
		KIT.gold_bar(self, Rect2(base + Vector2(56, 46), Vector2(150, 13)), gold.x, gold.y)
	KIT.pill_bar(self, Rect2(base + Vector2(52, 70), Vector2(154, 11)), _player_xp_fraction(), KIT.ARCANE)
	KIT.text(self, base + Vector2(56, 94), "Experiencia", 9, Color("#c9a8ee"))
	var runes: int = player.get("runes_active") if player.get("runes_active") != null else 0
	if runes > 0:
		_draw_runes(base + Vector2(130, 90), runes)


## Casillas de la barra: [nodo, tecla, glifo, color, clave]. El nodo null es el retrato.
func _action_slots(player: Node3D) -> Array:
	var original: bool = player.original_controls
	var aura: bool = player.has_node("GuitarAura")
	var breath: Color = player.weapon.get("projectile_tint") if player.weapon.get("projectile_tint") != null else Color("#f08a2a")
	var slots := [[player.weapon, "Q" if original else "Clic", &"breath", breath.lightened(0.1), &"q"],
		[player.power_weapon, "W" if original else "Q", _power_glyph(player), _power_tint(player), &"w"],
		[null, "", &"portrait", Color.WHITE, &"portrait"],
		[player.get_node("GuitarAura") if aura else player.pulse_ability, "E", &"aura" if aura else &"pulse",
			Color("#ff73a0") if aura else Color("#4aa8ff"), &"e"]]
	if player.get("weapon_r") != null:
		slots.append([player.weapon_r, "R", &"burst", player.weapon_r.tint if player.weapon_r.tint != Color.WHITE else Color("#ffb347"), &"r"])
	if original:
		for name in ["SpellD", "SpellF"]:
			var spell: Node = player.get_node_or_null(name)
			var glyph: StringName = SPELL_GLYPHS.get(spell.kind, &"spell") if spell != null else &"spell"
			slots.append([spell, name.right(1), glyph, SPELL_TINTS.get(glyph, Color("#b9a27a")), StringName(name.right(1).to_lower())])
	return slots


## Icono de la W según el ataque propio del dragón (explosión de Cobre, enredo de Jade).
func _power_glyph(player: Node3D) -> StringName:
	if player.power_weapon.splash_radius > 0.0:
		return &"explosion"
	if player.power_weapon.stun_seconds > 0.0:
		return &"enredo"
	if player.power_weapon.get("chain_count") != null and player.power_weapon.chain_count > 0:
		return &"cadena"
	if player.power_weapon.get("lifesteal") != null and player.power_weapon.lifesteal > 0.0:
		return &"drenaje"
	if player.power_weapon.get("pierce") == true:
		return &"rafaga"
	if player.power_weapon.get("spread") != null and player.power_weapon.spread > 0:
		return &"abanico"
	return &"power"


func _power_tint(player: Node3D) -> Color:
	var tint: Color = player.power_weapon.projectile_tint
	return tint if tint != Color.WHITE else Color("#3fe0a8")


func _draw_action_bar(viewport: Vector2) -> void:
	var player: Node3D = arena.player
	var slots := _action_slots(player)
	# Separación extra alrededor del retrato y antes de los hechizos.
	var offsets := []
	var x := 0.0
	for i in slots.size():
		var key: StringName = slots[i][4]
		if key in [&"portrait", &"e", &"d"] and i > 0:
			x += GROUP_GAP
		offsets.append(x)
		x += SLOT_STEP
	var width := x - (SLOT_STEP - SLOT_SIZE)
	var left := viewport.x * 0.5 - width * 0.5
	var y := viewport.y - 62.0
	var frame := Rect2(left - 12, y - 8, width + 24, SLOT_SIZE + 16)
	KIT.gradient_rect(self, Rect2(left - 70, y - 10, width + 140, SLOT_SIZE + 20), Color(0.06, 0.05, 0.04, 0.0), Color(0.02, 0.02, 0.02, 0.85))
	KIT.gradient_rect(self, frame, Color(0.13, 0.11, 0.09, 0.92), Color(0.04, 0.035, 0.03, 0.95))
	draw_rect(frame, KIT.BRONZE_DARK, false, 2.0)
	draw_rect(frame.grow(-2), Color(KIT.BRONZE, 0.45), false, 1.0)
	var ranks := _upgrade_ranks()
	slot_rects.clear()
	for i in slots.size():
		var rect := Rect2(left + offsets[i], y, SLOT_SIZE, SLOT_SIZE)
		var key: StringName = slots[i][4]
		slot_rects.append([rect, key])
		if key == &"portrait":
			KIT.dragon_portrait(self, rect, KIT.portrait_color(player.profile_id), PORTRAITS.texture(player.profile_id, self))
		else:
			var node: Node = slots[i][0]
			var remaining: float = node.cooldown_remaining if node != null else 0.0
			var total: float = maxf(0.01, node.cooldown) if node != null else 1.0
			KIT.slot(self, rect, slots[i][1], remaining, remaining / total, slots[i][2], slots[i][3], node != null and player.can_act())
		if i < 5 and i < ranks.size():
			for k in mini(int(ranks[i]), 5):
				KIT.gem(self, rect.position + Vector2(9 + k * 8, SLOT_SIZE - 5), KIT.XP, 3.0)
	var recall: Node = player.get_node_or_null("SpellF")
	if recall != null and recall.has_method("is_recalling") and recall.is_recalling():
		var channel := Rect2(viewport.x * 0.5 - 90, viewport.y - 210, 180, 10)
		KIT.pill_bar(self, channel, 1.0 - recall._recall_left / recall.RECALL_TIME, SPELL_TINTS[&"recall"], false)
		KIT.text(self, channel.position + Vector2(0, -4), "Portal a la base", 12, Color("#e2d2ff"), HORIZONTAL_ALIGNMENT_CENTER, channel.size.x)
	if "upgrade_panel" in arena and arena.upgrade_panel != null and arena.upgrade_panel.has_method("place"):
		var rects := []
		for entry in slot_rects.slice(0, 5):
			rects.append(entry[0])
		arena.upgrade_panel.place(rects)
	var life: float = float(player.current_health) / maxf(1.0, player.max_health)
	KIT.orb(self, Vector2(left - 50, y + 22), 36, life, KIT.LIFE, str(int(player.current_health)), false)
	var mana: float = player.mana / player.max_mana if player.uses_mana else 1.0
	KIT.orb(self, Vector2(left + width + 50, y + 22), 34, mana, KIT.MANA if player.uses_mana else KIT.MANA.darkened(0.35),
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
