extends Control
## Árbol de mejoras sobre la barra de habilidades, como en la captura del original que pasó
## el usuario: un medallón con los puntos disponibles del que salen cinco botones «+»
## numerados 1–5, uno sobre cada casilla (Q, W, retrato del dragón, E, R).
## Las teclas 1–5 hacen lo mismo que los botones (wiki «Getting Started», verificado).
## Lo usan el MOBA y Capture Points. Emite `chosen(kind)` al pulsar.

signal chosen(kind: String)

const FONT := preload("res://assets/fonts/Cinzel.ttf")
const KIT := preload("res://scripts/hud_kit.gd")
const UPGRADES := preload("res://scripts/ability_upgrades.gd")
const BUTTON_SIZE := Vector2(26, 26)

var label := Label.new()
var claws := Button.new()
var power := Button.new()
var scales := Button.new()
var weapon_e := Button.new()
var weapon_r := Button.new()
## Botones en el orden de las teclas 1–5.
var buttons: Array[Button] = [claws, power, scales, weapon_e, weapon_r]
var available := 0
var ranks := [0, 0, 0, 0, 0]
var _badge := Vector2.ZERO
var _placed := false


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font", FONT)
	label.add_theme_font_size_override("font_size", 11)
	label.add_theme_color_override("font_color", Color("#f2dfb0"))
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 4)
	label.size = Vector2(260, 16)
	add_child(label)
	for i in buttons.size():
		var button: Button = buttons[i]
		var kind: String = UPGRADES.KINDS[i]
		button.text = "+"
		button.tooltip_text = "%d · %s" % [i + 1, UPGRADES.NAMES[kind]]
		button.custom_minimum_size = BUTTON_SIZE
		button.size = BUTTON_SIZE
		button.focus_mode = Control.FOCUS_NONE
		button.add_theme_font_override("font", FONT)
		button.add_theme_font_size_override("font_size", 18)
		button.add_theme_color_override("font_color", Color("#fff3c8"))
		button.add_theme_color_override("font_hover_color", Color.WHITE)
		for state_name in ["normal", "hover", "pressed", "focus"]:
			var style := StyleBoxFlat.new()
			style.bg_color = Color("#2f7a2a") if state_name == "normal" else Color("#46a83a") if state_name == "hover" else Color("#1f5a1c")
			style.border_color = Color("#d9c27a")
			style.set_border_width_all(2)
			style.set_corner_radius_all(13)
			style.shadow_color = Color(0, 0, 0, 0.6)
			style.shadow_size = 3
			style.set_content_margin_all(0)
			button.add_theme_stylebox_override(state_name, style)
		button.pressed.connect(func(): chosen.emit(kind))
		add_child(button)
		var number := Label.new()
		number.text = str(i + 1)
		number.add_theme_font_override("font", FONT)
		number.add_theme_font_size_override("font_size", 11)
		number.add_theme_color_override("font_color", Color("#ffe9a8"))
		number.add_theme_color_override("font_outline_color", Color.BLACK)
		number.add_theme_constant_override("outline_size", 4)
		number.position = Vector2(BUTTON_SIZE.x - 3, -7)
		number.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(number)


## Coloca los botones sobre las casillas de la barra (rectángulos en píxeles del viewport).
func place(slots: Array) -> void:
	if slots.size() < buttons.size():
		return
	var top := INF
	for i in buttons.size():
		var rect: Rect2 = slots[i]
		top = minf(top, rect.position.y)
		buttons[i].position = Vector2(rect.get_center().x - BUTTON_SIZE.x * 0.5, rect.position.y - 46)
	var middle: Rect2 = slots[2]
	_badge = Vector2(middle.get_center().x, top - 82)
	label.position = _badge + Vector2(-130, -40)
	_placed = true
	queue_redraw()


func show_points(points: int, playing: bool, upgrades := {}) -> void:
	available = points
	ranks = UPGRADES.ranks_of(upgrades)
	visible = available > 0 and playing
	label.text = "Tienes %d punto%s de mejora · teclas 1–5" % [available, "" if available == 1 else "s"]
	if not _placed:
		# Sin HUD que los alinee (pruebas sin barra), una fila centrada abajo.
		var viewport := get_viewport_rect().size if is_inside_tree() else Vector2(1280, 720)
		var rects := []
		for i in buttons.size():
			rects.append(Rect2(Vector2(viewport.x * 0.5 - 140 + 56 * i, viewport.y - 62), Vector2(50, 50)))
		place(rects)
		_placed = false
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if not visible or not event is InputEventKey or not event.pressed or event.echo:
		return
	var index: int = event.physical_keycode - KEY_1
	if index >= 0 and index < buttons.size():
		get_viewport().set_input_as_handled()
		chosen.emit(UPGRADES.KINDS[index])


func _draw() -> void:
	if not visible:
		return
	# Ramas del medallón a cada «+».
	for button in buttons:
		var tip := button.position + BUTTON_SIZE * 0.5
		var knee := Vector2(tip.x, _badge.y + 22)
		var line_color := Color("#d9c27a")
		draw_polyline(PackedVector2Array([_badge, knee, tip]), Color(0, 0, 0, 0.7), 5.0, true)
		draw_polyline(PackedVector2Array([_badge, knee, tip]), line_color, 2.0, true)
	# Número de tecla junto a cada «+», en una placa pequeña (se dibuja en _draw_numbers).
	# Medallón con los puntos disponibles.
	draw_circle(_badge, 19, Color(0, 0, 0, 0.75))
	draw_circle(_badge, 17, Color("#b98a2e"))
	draw_circle(_badge, 14, Color("#e8c25a"))
	draw_arc(_badge, 17, 0, TAU, 32, Color("#5a3d12"), 2.0, true)
	KIT.text(self, _badge + Vector2(-20, 8), str(available), 22, Color("#3a2408"), HORIZONTAL_ALIGNMENT_CENTER, 40)
