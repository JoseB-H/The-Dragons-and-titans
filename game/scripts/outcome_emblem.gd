extends Label
## Cartel de fin de partida de Frontera y Nethergate. Conserva el texto («VICTORIA» o
## «DERROTA») para la lógica y las pruebas, pero se dibuja como el emblema del video A
## (11:10) con `hud_kit.outcome_emblem()`.

const KIT := preload("res://scripts/hud_kit.gd")


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# El texto del Label queda invisible: lo dibuja el emblema.
	add_theme_color_override("font_color", Color(0, 0, 0, 0))
	add_theme_constant_override("outline_size", 0)


func _draw() -> void:
	var won := text == "VICTORIA"
	KIT.outcome_emblem(self, Vector2(size.x * 0.5, 120.0), 0.82, won, "¡VICTORIA!" if won else "DERROTA")
