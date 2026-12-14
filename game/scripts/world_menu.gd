extends Control

const MODES := [
	["Frontera de Ceniza", "MOBA · 5 contra 5 con bots", "Avanza con las oleadas de ángeles. Derriba las tres torres rivales para retirar el escudo del núcleo y destruirlo.", "frontier", Vector2(.23,.19)],
	["Nethergate", "Asedio con titanes · 5 contra 5 con bots", "Domina las runas para invocar antes a tu titán. Escóltalo hasta la puerta enemiga y rompe el cristal para liberar a tu titán.", "nethergate", Vector2(.77,.20)],
	["Santuario", "Captura de balizas · Solitario", "Mantente sobre las dos balizas hasta capturarlas. Vence al Sentinela para asegurar el santuario.", "beacon_arena", Vector2(.47,.50)],
	["Arena de vuelo", "Entrenamiento · Solitario", "Practica el vuelo, el disparo y las habilidades de tu dragón en un duelo contra el Sentinela.", "arena", Vector2(.18,.77)],
	["La Caldera", "Asedio · 2 contra 2 con bots", "Combate junto a tu aliado. Derriba la torre que protege el núcleo rival y destruye el núcleo antes de perder el tuyo.", "siege_arena", Vector2(.79,.81)],
	["Las Agujas", "Multijugador LAN · 1 contra 1", "Crea una sala o entra con la IP del anfitrión. Dos jinetes se enfrentan en tiempo real. Gana quien agote primero la salud rival.", "lan_duel", Vector2(.83,.49)],
	["Cinco bastiones","Capture Points · 5 contra 5 con bots","Ocupa cinco puntos para desgastar la jaula rival. Cada bastión conquistado levanta cuatro torretas y activa un portal de tu base.","capture_points",Vector2(.30,.46)],
	["Halvalas","ARAM · 5 contra 5 con bots","Recibe un dragón al azar, elige el arma y combate en un solo carril. El oro del equipo activa la balista.","aram_lobby",Vector2(.53,.78)],
	["El Pacto","MOBA clásico · 5 contra 5 con bots","Derriba torres, santuarios y obeliscos. Deposita oro para llamar al Titán del Caos y abre la jaula rival.","classic_moba",Vector2(.55,.25)],
	["Mire Bog","Aventura · misión original del prototipo","Vence al guardián, recoge al anciano de Morth y vuelve con él a la aldea. La primera victoria guarda una estrella.","mire_bog",Vector2(.14,.58)],
	["Proving Grounds","Tutorial PvE · Un jugador","Elige tu equipo, defiende el obelisco y rompe el escudo de la jaula enemiga.","proving_grounds",Vector2(.54,.94)],
	["Práctica de vuelo","Laboratorio · Movimiento","Vuela entre las balizas y apunta mientras te alejas. F12 guarda una captura.","levels/flight_lab",Vector2(.37,.66)]
]
const KIT := preload("res://scripts/hud_kit.gd")
## Largo del alfiler que une la cinta de cada marcador con su lugar en el mapa.
const PIN_LENGTH := 16.0
var index := 0
var map_area := TextureRect.new()
var markers: Array[Button] = []
var title := Label.new()
var format_label := Label.new()
var description := Label.new()
var enter := Button.new()
var panel := VBoxContainer.new()


func _ready() -> void:
	preload("res://scripts/sfx.gd").music(self, &"atlas")
	# Clic suave en todos los botones del atlas (se conectan al estar listos).
	ready.connect(func():
		for button: BaseButton in find_children("*", "BaseButton", true, false):
			button.pressed.connect(func(): preload("res://scripts/sfx.gd").play_ui(self, &"clic", -10.0)), CONNECT_ONE_SHOT)
	var background := ColorRect.new()
	background.color = Color("#10191d")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	var frame := MarginContainer.new()
	add_child(frame)
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for edge in ["left","right","top","bottom"]:
		frame.add_theme_constant_override("margin_"+edge, 26)
	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation", 14)
	frame.add_child(page)
	var header := HBoxContainer.new()
	page.add_child(header)
	var heading := Label.new()
	heading.text = "Dragons and Titans   /   Atlas de los reinos"
	heading.add_theme_font_size_override("font_size", 23)
	heading.size_flags_horizontal = SIZE_EXPAND_FILL
	header.add_child(heading)
	var lan := Button.new()
	lan.text = "Multijugador LAN"
	header.add_child(lan)
	lan.pressed.connect(func(): select_mode(5))
	var guide := AcceptDialog.new()
	guide.title = "Guía de modos"
	var summaries := PackedStringArray([
		"CÓMO JUGAR\n"
		+ "Controles Original (predeterminados): Q o clic izquierdo, ataque principal · W, ataque secundario · E y R, habilidades del arma (pulso o aura de la Guitarra, y la R propia de cada arma: llamarada, sismo, acorde o marea) · D y F, hechizos (Rejuvenate cura y Recall te lleva a la base) · clic derecho o Shift vuela al cursor; Espacio retrocede.\n"
		+ "Controles WASD: WASD mueve; clic dispara; Q tiro potente; E y R habilidades del arma.\n"
		+ "MOBA y Capture Points: deposita oro en el tesoro (llevas un tope) para subir de nivel (máximo 15) y gasta cada punto con los «+» o las teclas 1–5.\n"
		+ "«Vol.» ajusta el volumen; la elección de dragón, arma y hechizos se recuerda.",
	])
	for destination in MODES:
		summaries.append("%s · %s" % [destination[0], destination[2]])
	# Texto con desplazamiento: la guía completa no cabe en 720 px de alto.
	var scroll := ScrollContainer.new()
	scroll.name = "GuideScroll"
	scroll.custom_minimum_size = Vector2(900, 520)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var guide_text := Label.new()
	guide_text.name = "GuideText"
	guide_text.text = "\n\n".join(summaries)
	guide_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	guide_text.custom_minimum_size = Vector2(880, 0)
	scroll.add_child(guide_text)
	guide.add_child(scroll)
	add_child(guide)
	var help := Button.new()
	help.text = "Guía de modos"
	header.add_child(help)
	help.pressed.connect(func(): guide.popup_centered())
	var controls := Button.new()
	var roster := get_node("/root/DragonRoster")
	var label_controls := func():
		match roster.get_control_scheme():
			&"clic":
				controls.text = "Controles: Clic para mover"
				controls.tooltip_text = "Clic derecho: vuela a ese punto. El aliento apunta solo al enemigo más cercano a su alcance."
			&"original":
				controls.text = "Controles: Original"
				controls.tooltip_text = "Original: clic derecho o Shift vuela al cursor, espacio retrocede."
			_:
				controls.text = "Controles: WASD"
				controls.tooltip_text = "WASD mueve; clic derecho, Shift y espacio también funcionan."
	label_controls.call()
	controls.name = "ControlScheme"
	header.add_child(controls)
	controls.pressed.connect(func():
		# Original → Clic para mover → WASD → Original.
		var next := {&"original": &"clic", &"clic": &"mixto", &"mixto": &"original"}
		roster.set_control_scheme(next.get(roster.get_control_scheme(), &"original"))
		label_controls.call())
	var volume_label := Label.new()
	volume_label.text = "Vol."
	header.add_child(volume_label)
	var volume := HSlider.new()
	volume.name = "Volume"
	volume.min_value = 0.0
	volume.max_value = 1.0
	volume.step = 0.05
	volume.custom_minimum_size = Vector2(80, 0)
	volume.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	volume.value = roster.get_volume()
	volume.tooltip_text = "Volumen general de efectos y ambiente"
	header.add_child(volume)
	volume.value_changed.connect(func(value: float): roster.set_volume(value))
	var equipment := Button.new()
	equipment.text = "Dragones y equipo"
	header.add_child(equipment)
	equipment.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/dragon_selection.tscn"))
	var row := HBoxContainer.new()
	row.size_flags_vertical = SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 24)
	page.add_child(row)
	map_area.texture = preload("res://assets/menu/atlas.jpg")
	map_area.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	map_area.size_flags_horizontal = SIZE_EXPAND_FILL
	row.add_child(map_area)
	# Dragones que sobrevuelan el mapa, por debajo de los marcadores.
	map_area.add_child(preload("res://scripts/atlas_flyers.gd").new())
	for i in MODES.size():
		var pin := Button.new()
		pin.text = MODES[i][0]
		pin.toggle_mode = true
		_style_marker(pin)
		map_area.add_child(pin)
		pin.pressed.connect(select_mode.bind(i))
		markers.append(pin)
	map_area.resized.connect(_place_markers)
	panel.custom_minimum_size.x = 310
	panel.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_theme_constant_override("separation", 16)
	row.add_child(panel)
	title.add_theme_font_size_override("font_size", 31)
	format_label.modulate = Color("#e4c88b")
	for label in [title, format_label, description]:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		panel.add_child(label)
	enter.custom_minimum_size.y = 48
	panel.add_child(enter)
	enter.pressed.connect(_enter_destination)
	var codex := preload("res://scripts/codex.gd").new()
	add_child(codex)
	var read := Button.new()
	read.text = "Códice de los jinetes"
	panel.add_child(read)
	read.pressed.connect(func(): codex.popup_centered_clamped(Vector2i(720,510)))
	select_mode(0)
	markers[0].grab_focus()
	_place_markers.call_deferred()


func _place_markers() -> void:
	for i in markers.size():
		var pin := markers[i]
		pin.size = pin.get_combined_minimum_size() + Vector2(16,8)
		# La gema del alfiler marca el lugar; la cinta queda encima.
		var anchor: Vector2 = map_area.size * Vector2(MODES[i][4]) - Vector2(pin.size.x / 2, pin.size.y + PIN_LENGTH)
		pin.position = anchor.clamp(Vector2.ZERO, (map_area.size - pin.size - Vector2(0, PIN_LENGTH)).max(Vector2.ZERO))


## Marcadores como en el mapa del original (video A 0:30): cinta con el nombre en letras con
## borde y, debajo, un alfiler con una gema que señala el lugar y brilla al elegirlo.
func _style_marker(pin: Button) -> void:
	pin.add_theme_font_override("font", KIT.FONT)
	pin.add_theme_font_size_override("font_size", 15)
	pin.add_theme_color_override("font_color", Color("#f3ead2"))
	pin.add_theme_color_override("font_hover_color", Color.WHITE)
	pin.add_theme_color_override("font_pressed_color", Color("#ffe28a"))
	pin.add_theme_color_override("font_hover_pressed_color", Color("#ffe28a"))
	pin.add_theme_color_override("font_focus_color", Color("#ffe28a"))
	pin.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	pin.add_theme_constant_override("outline_size", 6)
	for state in ["normal", "hover", "pressed", "hover_pressed", "focus"]:
		var box := StyleBoxFlat.new()
		var chosen: bool = state in ["pressed", "hover_pressed"]
		box.bg_color = Color(0.36, 0.22, 0.08, 0.88) if chosen else Color(0.07, 0.05, 0.04, 0.62 if state != "hover" else 0.8)
		box.border_color = KIT.BRONZE_LIGHT if chosen else KIT.BRONZE
		box.set_border_width_all(1)
		box.border_width_bottom = 2
		box.set_corner_radius_all(3)
		box.content_margin_left = 10
		box.content_margin_right = 10
		box.content_margin_top = 3
		box.content_margin_bottom = 4
		if state == "focus":
			box.draw_center = false
			box.border_color = Color("#ffe28a")
		pin.add_theme_stylebox_override(state, box)
	var needle := Control.new()
	needle.name = "Alfiler"
	needle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pin.add_child(needle)
	needle.draw.connect(func():
		var top := Vector2(pin.size.x / 2, pin.size.y)
		var tip := top + Vector2(0, PIN_LENGTH)
		var lit := pin.button_pressed
		needle.draw_line(top, tip, KIT.BRONZE_LIGHT if lit else KIT.BRONZE, 2.0)
		if lit:
			needle.draw_circle(tip, 9.0, Color(1.0, 0.85, 0.4, 0.25))
		KIT.gem(needle, tip, Color("#ffd257") if lit else Color("#c9a46a"), 4.0))
	pin.toggled.connect(func(_on): needle.queue_redraw())
	pin.resized.connect(needle.queue_redraw)


func select_mode(i: int) -> void:
	index = i
	for j in markers.size():
		markers[j].set_pressed_no_signal(i == j)
		var needle := markers[j].get_node_or_null("Alfiler") as Control
		if needle != null:
			needle.queue_redraw()
	title.text = MODES[i][0]
	format_label.text = MODES[i][1]
	description.text = MODES[i][2]
	enter.text = "Abrir sala LAN" if i == 5 else ("Entrar" if MODES[i][3] in DIRECT else "Elegir dragón y arma")

## Modos sin previa: la sala LAN y el lobby de ARAM tienen su propia elección y la
## práctica de vuelo no usa dragón de combate. El resto pasa por la previa (dragón y arma).
const DIRECT := ["lan_duel", "aram_lobby", "levels/flight_lab"]


func _enter_destination() -> void:
	var path := "res://scenes/%s.tscn" % MODES[index][3]
	if MODES[index][3] in DIRECT:
		preload("res://scripts/loading_screen.gd").go(get_tree(), path, MODES[index][0])
		return
	preload("res://scripts/prematch.gd").prepare(path, MODES[index][0], MODES[index][1])
	get_tree().change_scene_to_file("res://scenes/prematch.tscn")
