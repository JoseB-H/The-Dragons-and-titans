extends VBoxContainer
## Panel «Tienes N puntos de mejora» con los botones Garras y Escamas, sobre la barra
## de habilidades. Lo usan el MOBA y Capture Points. Emite `chosen(kind)` al pulsar.

signal chosen(kind: String)

const FONT := preload("res://assets/fonts/Cinzel.ttf")

var label := Label.new()
var claws := Button.new()
var scales := Button.new()


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	offset_left = -150
	offset_right = 150
	offset_top = -138
	offset_bottom = -78
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font", FONT)
	label.add_theme_font_size_override("font_size", 13)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 4)
	add_child(label)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(row)
	for pair in [[claws, "+ Garras (daño)", "claws"], [scales, "+ Escamas (vida)", "scales"]]:
		var button: Button = pair[0]
		button.text = pair[1]
		button.add_theme_font_override("font", FONT)
		button.add_theme_font_size_override("font_size", 12)
		for state_name in ["normal", "hover", "pressed", "focus"]:
			var style := StyleBoxFlat.new()
			style.bg_color = Color(0.1, 0.09, 0.08, 0.92) if state_name != "hover" else Color(0.2, 0.16, 0.1, 0.95)
			style.border_color = Color("#b08d58")
			style.set_border_width_all(2)
			style.set_corner_radius_all(4)
			style.content_margin_left = 10
			style.content_margin_right = 10
			button.add_theme_stylebox_override(state_name, style)
		var kind: String = pair[2]
		button.pressed.connect(func(): chosen.emit(kind))
		row.add_child(button)


func show_points(available: int, playing: bool) -> void:
	visible = available > 0 and playing
	label.text = "Tienes %d punto%s de mejora" % [available, "" if available == 1 else "s"]
