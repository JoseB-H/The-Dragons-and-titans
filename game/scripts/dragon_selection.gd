extends Control
## Menú propio del prototipo: presenta el catálogo sin modificar sus recursos.

const FRONTIER_PATH := "res://scenes/frontier.tscn"
const SIEGE_ARENA_PATH := "res://scenes/siege_arena.tscn"
const BEACON_ARENA_PATH := "res://scenes/beacon_arena.tscn"
const ARENA_PATH := "res://scenes/arena.tscn"

@onready var copper_button: Button = $Margin/Content/Cards/CopperButton
@onready var jade_button: Button = $Margin/Content/Cards/JadeButton
@onready var play_button: Button = $Margin/Content/Footer/PlayButton
@onready var details: Label = $Margin/Content/Footer/Details
@onready var _roster: Node = get_node("/root/DragonRoster")

var _navigating := false
var weapon_buttons: Array[Button] = []
## Tarjetas de Sentinela y Ónix: copias de la de Jade con sus propios colores.
var sentinel_button: Button
var onix_button: Button
var tifon_button: Button
var carpa_button: Button


var spell_pickers: Array[OptionButton] = []


func _sync_spell_pickers() -> void:
	for slot in spell_pickers.size():
		spell_pickers[slot].select(_roster.SPELLS.find(_roster.selected_spells[slot]))


func _ready() -> void:
	preload("res://scripts/sfx.gd").music(self, &"atlas")
	sentinel_button = _extra_card(&"sentinela", "SentinelButton", Color("#2e5a7c"), Color("#cfe9ff"))
	onix_button = _extra_card(&"onix", "OnixButton", Color("#5a3c78"), Color("#ead8ff"))
	tifon_button = _extra_card(&"tifon", "TifonButton", Color("#8a6420"), Color("#fff0c8"))
	carpa_button = _extra_card(&"carpa", "CarpaButton", Color("#a04a1c"), Color("#ffe4d0"))
	# Seis tarjetas en fila: texto algo menor y menos separación para que quepan.
	$Margin/Content/Cards.add_theme_constant_override("separation", 12)
	for card: Button in [copper_button, jade_button, sentinel_button, onix_button, tifon_button, carpa_button]:
		card.add_theme_font_size_override("font_size", 16)
	var cards: Array[Button] = [copper_button, jade_button, sentinel_button, onix_button, tifon_button, carpa_button]
	for i in cards.size():
		cards[i].focus_neighbor_right = cards[i].get_path_to(cards[(i + 1) % cards.size()])
		cards[i].focus_neighbor_left = cards[i].get_path_to(cards[(i - 1 + cards.size()) % cards.size()])
	copper_button.pressed.connect(func(): select_profile(&"cobre"))
	jade_button.pressed.connect(func(): select_profile(&"jade"))
	play_button.pressed.connect(start_match)
	for profile: Resource in _roster.get_profiles():
		var card := _button_for(profile.id)
		if card != null:
			card.text = _profile_text(profile)
	var row := HBoxContainer.new()
	$Margin/Content.add_child(row)
	$Margin/Content.move_child(row, $Margin/Content/Footer.get_index())
	for item: Resource in _roster.get_weapons():
		var button := Button.new()
		button.text = item.display_name
		button.toggle_mode = true
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(func(): select_weapon(item.id))
		row.add_child(button)
		weapon_buttons.append(button)
	# Hechizos del jinete en D y F (se usan con el esquema de controles original).
	# Van en la fila de las armas para no añadir altura a la pantalla.
	var spells_row := HBoxContainer.new()
	spells_row.name = "SpellRow"
	row.add_child(spells_row)
	var spell_script := preload("res://scripts/spell.gd")
	for slot in 2:
		var label := Label.new()
		label.text = ["D", "F"][slot]
		spells_row.add_child(label)
		var picker := OptionButton.new()
		picker.name = "Spell%s" % ["D", "F"][slot]
		picker.focus_mode = Control.FOCUS_NONE
		picker.custom_minimum_size = Vector2(120, 0)
		for kind in _roster.SPELLS:
			picker.add_item(spell_script.SPECS[kind].name)
			picker.set_item_metadata(picker.item_count - 1, kind)
		spells_row.add_child(picker)
		spell_pickers.append(picker)
		picker.item_selected.connect(func(index: int):
			_roster.select_spell(slot, picker.get_item_metadata(index))
			_sync_spell_pickers())
	_sync_spell_pickers()
	# Solo con el esquema original, que es el que usa D y F; así no ocupa sitio en WASD.
	spells_row.visible = _roster.uses_original_controls()
	var atlas := Button.new()
	atlas.text = "Volver al atlas"
	row.add_child(atlas)
	atlas.pressed.connect(_open_arena.bind("res://scenes/world_menu.tscn"))
	var chain: Array[Button] = [copper_button, jade_button, sentinel_button, onix_button, tifon_button, carpa_button]
	chain.append_array(weapon_buttons)
	chain.append(atlas)
	chain.append(play_button)
	var gallery := Button.new()
	gallery.name = "GalleryButton"
	gallery.text = "Ver dragones 3D"
	gallery.custom_minimum_size = Vector2(160, 50)
	$Margin/Content/Footer.add_child(gallery)
	gallery.pressed.connect(open_gallery)
	chain.append(gallery)
	# Los cuatro modos, en una sola fila: deja sitio a las cinco tarjetas de dragón.
	var modes := HBoxContainer.new()
	modes.name = "ModeRow"
	$Margin/Content.add_child(modes)
	$Margin/Content.move_child(modes, $Margin/Content/Footer.get_index())
	var beacon_button := _mode_button(modes, "BeaconButton", "Santuario · balizas", start_beacon_match)
	var siege_button := _mode_button(modes, "SiegeButton", "La Caldera · 2 contra 2", start_siege_match)
	var frontier_button := _mode_button(modes, "FrontierButton", "Frontera de Ceniza · 5 contra 5", start_frontier_match)
	var nether := _mode_button(modes, "NethergateButton", "Nethergate · 5 contra 5", _open_arena.bind("res://scenes/nethergate.tscn"))
	$Margin/Content.add_theme_constant_override("separation", 6)
	chain.append_array([beacon_button, siege_button, frontier_button, nether])
	# Paleta del HUD (tinta y bronce) para los botones secundarios. Se duplica la caja del
	# tema por defecto para conservar sus márgenes: la disposición no cambia ni un píxel.
	for button: Button in [atlas, gallery, beacon_button, siege_button, frontier_button, nether] + weapon_buttons:
		_skin(button)
	$Background.color = Color("#0d1418")
	$TopAccent.color = preload("res://scripts/hud_kit.gd").BRONZE
	$Margin/Content/Title.add_theme_color_override("font_color", preload("res://scripts/hud_kit.gd").GOLD_TEXT)
	$Margin/Content/Eyebrow.add_theme_color_override("font_color", preload("res://scripts/hud_kit.gd").BRONZE_LIGHT)
	for i in range(chain.size()):
		chain[i].focus_next = chain[i].get_path_to(chain[(i + 1) % chain.size()])
		chain[i].focus_previous = chain[i].get_path_to(chain[(i - 1 + chain.size()) % chain.size()])
		chain[i].focus_neighbor_bottom = chain[i].focus_next
		chain[i].focus_neighbor_top = chain[i].focus_previous
	_refresh_selection()
	# Volver al menú enfoca la elección actual; Enter repetido no inicia Arena.
	# _ready ya está dentro del árbol; el foco no debe sobrevivir a una salida rápida.
	_button_for(selected_profile_id()).grab_focus()


func select_profile(id: StringName) -> bool:
	if _navigating or not _roster.select_dragon(id):
		return false
	_refresh_selection()
	return true


func selected_profile_id() -> StringName:
	return _roster.selected_id


func start_match() -> Error:
	return _open_arena(ARENA_PATH)


func start_beacon_match() -> Error:
	return _open_arena(BEACON_ARENA_PATH)


func start_siege_match() -> Error:
	return _open_arena(SIEGE_ARENA_PATH)


func start_frontier_match() -> Error:
	return _open_arena(FRONTIER_PATH)


func _open_arena(scene_path: String) -> Error:
	if _navigating:
		return OK
	_navigating = true
	play_button.disabled = true
	var error := get_tree().change_scene_to_file(scene_path)
	if error != OK:
		_navigating = false
		play_button.disabled = false
		details.text = "No se pudo abrir la arena. Inténtalo de nuevo."
	return error


func _button_for(id: StringName) -> Button:
	match id:
		&"cobre":
			return copper_button
		&"jade":
			return jade_button
		&"sentinela":
			return sentinel_button
		&"onix":
			return onix_button
		&"tifon":
			return tifon_button
		&"carpa":
			return carpa_button
	return null


## Botón de modo que ocupa su parte de la fila de modos.
func _mode_button(row: HBoxContainer, node_name: String, caption: String, action: Callable) -> Button:
	var button := Button.new()
	button.name = node_name
	button.text = caption
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(action)
	row.add_child(button)
	return button


## Tarjeta copiada de la de Jade, con su color, añadida al final de la fila.
func _extra_card(id: StringName, node_name: String, base: Color, text: Color) -> Button:
	var card := jade_button.duplicate() as Button
	card.name = node_name
	$Margin/Content/Cards.add_child(card)
	_tint_card(card, base, text)
	card.pressed.connect(func(): select_profile(id))
	return card


## Estilos propios de la tarjeta (duplicados: cada selector tiene los suyos) con borde y
## fondo del color dado; el texto, en el tono claro.
func _tint_card(card: Button, base: Color, text: Color) -> void:
	for state: String in ["normal", "hover", "pressed", "hover_pressed"]:
		var box := card.get_theme_stylebox(state).duplicate() as StyleBoxFlat
		if box == null:
			continue
		var bright: bool = state != "normal"
		box.bg_color = Color(base.darkened(0.55 if not bright else 0.35), box.bg_color.a)
		box.border_color = base.lightened(0.15 if not bright else 0.45)
		card.add_theme_stylebox_override(state, box)
	card.add_theme_color_override("font_color", text.darkened(0.08))
	card.add_theme_color_override("font_pressed_color", text)
	card.add_theme_color_override("font_hover_color", text)


func _profile_text(profile: Resource) -> String:
	return "%s\n%s\n\nSalud: %s\nVelocidad: %s\nBásico: %s daño · %s s\nQ: %s daño · %s s\nE: %s daño · radio %s · %s s" % [
		profile.display_name, profile.description, profile.max_health,
		String.num(profile.movement_speed, 2), profile.basic_damage,
		String.num(profile.basic_cooldown, 2), profile.power_damage,
		String.num(profile.power_cooldown, 2), profile.pulse_damage,
		String.num(profile.pulse_radius, 2), String.num(profile.pulse_cooldown, 2)
	]


func _refresh_selection() -> void:
	var profile: Resource = _roster.selected_profile()
	copper_button.set_pressed_no_signal(profile.id == &"cobre")
	jade_button.set_pressed_no_signal(profile.id == &"jade")
	sentinel_button.set_pressed_no_signal(profile.id == &"sentinela")
	onix_button.set_pressed_no_signal(profile.id == &"onix")
	tifon_button.set_pressed_no_signal(profile.id == &"tifon")
	carpa_button.set_pressed_no_signal(profile.id == &"carpa")
	var equipment: Resource = _roster.selected_weapon()
	for i in range(weapon_buttons.size()):
		weapon_buttons[i].set_pressed_no_signal(_roster.get_weapons()[i].id == equipment.id)
	details.text = "Elegido: %s\nBalance provisional · La elección se conserva al reiniciar." % profile.display_name
	details.text = "%s / %s · Básico: %d daño · %.2f s\nQ/E del dragón · Balance provisional" % [profile.display_name, equipment.display_name, equipment.damage_for(profile), equipment.cooldown_for(profile)]
	play_button.text = "Jugar con %s" % profile.display_name

func select_weapon(id: StringName) -> bool:
	if _navigating or not _roster.select_weapon(id):
		return false
	_refresh_selection()
	return true

func open_gallery() -> Error:
	if _navigating:
		return OK
	_navigating = true
	var error := get_tree().change_scene_to_file("res://scenes/model_gallery.tscn")
	if error != OK:
		_navigating = false
	return error


func _skin(button: Button) -> void:
	const KIT := preload("res://scripts/hud_kit.gd")
	var looks := {
		"normal": [Color(0.09, 0.08, 0.07), KIT.BRONZE_DARK],
		"hover": [Color(0.16, 0.12, 0.09), KIT.BRONZE_LIGHT],
		"pressed": [KIT.BRONZE_DARK, KIT.BRONZE_LIGHT],
		"hover_pressed": [KIT.BRONZE_DARK, KIT.GOLD_TEXT],
	}
	for state: String in looks:
		var base := button.get_theme_stylebox(state, "Button")
		if not base is StyleBoxFlat:
			continue
		var box := base.duplicate() as StyleBoxFlat
		box.bg_color = looks[state][0]
		box.border_color = looks[state][1]
		button.add_theme_stylebox_override(state, box)
	button.add_theme_color_override("font_pressed_color", KIT.GOLD_TEXT)
	button.add_theme_color_override("font_hover_color", KIT.GOLD_TEXT)
