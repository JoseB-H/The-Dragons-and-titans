extends Control
## Previa de la partida: antes de entrar en una modalidad, el jugador ve su dragón en 3D,
## con la jinete y el arma a la espalda, y elige dragón, arma y (con los controles
## originales) los hechizos D y F. «Jugar» pasa por la pantalla de carga.
## Interfaz propia del proyecto (paleta de hud_kit).

const KIT := preload("res://scripts/hud_kit.gd")
const SHOWCASE := preload("res://scripts/dragon_showcase.gd")
const LOADING := preload("res://scripts/loading_screen.gd")
const SPELL := preload("res://scripts/spell.gd")

## Destino y textos; los fija el atlas con prepare() antes de cambiar a esta escena.
static var destination := "res://scenes/arena.tscn"
static var mode_title := "Arena de vuelo"
static var mode_format := ""

@onready var roster: Node = get_node("/root/DragonRoster")
var stage := Node3D.new()
var model: Node3D
var dragon_buttons: Array[Button] = []
var weapon_buttons: Array[Button] = []
var spell_pickers: Array[OptionButton] = []
var stats := Label.new()
var play_button := Button.new()
var back_button := Button.new()
var shop: Button
var spin := 0.0


static func prepare(path: String, title: String, format: String) -> void:
	destination = path
	mode_title = title
	mode_format = format


func _ready() -> void:
	preload("res://scripts/sfx.gd").music(self, &"atlas")
	var background := ColorRect.new()
	background.color = Color("#0d1418")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.add_theme_constant_override("separation", 0)
	add_child(row)
	row.add_child(_build_stage())
	row.add_child(_build_panel())
	_refresh()


func _build_stage() -> Control:
	var view := SubViewportContainer.new()
	view.name = "Vista"
	view.stretch = true
	view.size_flags_horizontal = SIZE_EXPAND_FILL
	view.size_flags_vertical = SIZE_EXPAND_FILL
	var port := SubViewport.new()
	port.own_world_3d = true
	port.msaa_3d = Viewport.MSAA_2X
	view.add_child(port)
	port.add_child(stage)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#141c22")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.66, 0.74)
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var world := WorldEnvironment.new()
	world.environment = env
	stage.add_child(world)
	var key := DirectionalLight3D.new()
	key.rotation = Vector3(-0.75, 0.6, 0)
	key.light_energy = 1.0
	key.shadow_enabled = true
	stage.add_child(key)
	var rim := DirectionalLight3D.new()
	rim.rotation = Vector3(-0.3, PI + 0.4, 0)
	rim.light_color = Color("#9fc6ff")
	rim.light_energy = 0.7
	stage.add_child(rim)
	# Pedestal de piedra con runa, del kit de Proving Grounds.
	var P := preload("res://scripts/pg_props.gd")
	P.mount(stage, P.cylinder(2.3, 2.6, 0.5, 40), P.solid(Color("4a443b"), 0.0, 0.9), Vector3.DOWN * 0.25)
	P.mount(stage, P.cylinder(2.0, 2.0, 0.04, 48), P.shader(preload("res://assets/pg/rune_disc.gdshader"), {"radius": 2.0, "rune_color": KIT.BRONZE, "lit": 0.3}, true), Vector3.UP * 0.02)
	var camera := Camera3D.new()
	camera.fov = 38
	# looking_at sobre la transformación: la vista aún no está en el árbol (look_at fallaría).
	camera.transform = Transform3D(Basis(), Vector3(0, 3.6, 9.0)).looking_at(Vector3(0, 1.0, 0))
	stage.add_child(camera)
	return view


func _section(parent: Control, text: String) -> void:
	var label := Label.new()
	label.text = text
	label.add_theme_font_override("font", KIT.FONT)
	label.add_theme_font_size_override("font_size", 17)
	label.add_theme_color_override("font_color", KIT.BRONZE_LIGHT)
	parent.add_child(label)


func _build_panel() -> Control:
	var frame := PanelContainer.new()
	frame.name = "Panel"
	frame.custom_minimum_size.x = 400
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.05, 0.06, 0.96)
	style.border_color = KIT.BRONZE_DARK
	style.border_width_left = 2
	style.content_margin_left = 24
	style.content_margin_right = 24
	style.content_margin_top = 20
	style.content_margin_bottom = 20
	frame.add_theme_stylebox_override("panel", style)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	frame.add_child(scroll)
	var column := VBoxContainer.new()
	column.size_flags_horizontal = SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 10)
	scroll.add_child(column)
	var heading := Label.new()
	heading.text = mode_title
	heading.add_theme_font_override("font", KIT.FONT)
	heading.add_theme_font_size_override("font_size", 28)
	heading.add_theme_color_override("font_color", KIT.GOLD_TEXT)
	heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(heading)
	var format := Label.new()
	format.text = mode_format
	format.modulate = Color("#e4c88b")
	format.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(format)
	_build_dragon_section(column)
	_section(column, "Arma")
	var weapons := HBoxContainer.new()
	column.add_child(weapons)
	for weapon in roster.get_weapons():
		var button := _choice(weapon.display_name)
		button.pressed.connect(_pick_weapon.bind(weapon.id))
		button.set_meta("id", weapon.id)
		weapons.add_child(button)
		weapon_buttons.append(button)
	if roster.uses_original_controls():
		_section(column, "Hechizos del jinete (D · F)")
		var spells := HBoxContainer.new()
		column.add_child(spells)
		for slot in 2:
			var picker := OptionButton.new()
			picker.size_flags_horizontal = SIZE_EXPAND_FILL
			for kind in roster.SPELLS:
				picker.add_item("%s · %s" % ["DF"[slot], SPELL.SPECS[kind].name])
			picker.item_selected.connect(func(item: int):
				roster.select_spell(slot, roster.SPELLS[item])
				_refresh())
			spells.add_child(picker)
			spell_pickers.append(picker)
	stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stats.add_theme_color_override("font_color", Color(0.9, 0.88, 0.82))
	column.add_child(stats)
	if destination.ends_with("proving_grounds.tscn"):
		shop = Button.new()
		shop.pressed.connect(func():
			roster.buy_training_trail()
			_refresh())
		column.add_child(shop)
		var reward := Label.new()
		reward.text = "Primera victoria · 50 cristales"
		reward.modulate = Color("#e4c88b")
		column.add_child(reward)
	var spacer := Control.new()
	spacer.size_flags_vertical = SIZE_EXPAND_FILL
	column.add_child(spacer)
	play_button.custom_minimum_size.y = 52
	play_button.add_theme_font_override("font", KIT.FONT)
	play_button.add_theme_font_size_override("font_size", 20)
	play_button.pressed.connect(play)
	column.add_child(play_button)
	back_button.text = "Volver al atlas"
	back_button.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/world_menu.tscn"))
	column.add_child(back_button)
	(func(): if play_button.is_inside_tree(): play_button.grab_focus()).call_deferred()
	return frame


## Sección de dragón; el lobby de ARAM la sustituye por el sorteo.
func _build_dragon_section(column: Control) -> void:
	_section(column, "Dragón")
	var dragons := HBoxContainer.new()
	column.add_child(dragons)
	for profile in roster.get_profiles():
		var button := _choice(profile.display_name)
		button.pressed.connect(_pick_dragon.bind(profile.id))
		button.set_meta("id", profile.id)
		dragons.add_child(button)
		dragon_buttons.append(button)


## Dragón que se muestra y con el que se jugará.
func _current_profile() -> Resource:
	return roster.selected_profile()


func _play_text(profile: Resource) -> String:
	return "Jugar con %s" % profile.display_name


func _choice(text: String) -> Button:
	var button := Button.new()
	button.text = text
	button.toggle_mode = true
	button.size_flags_horizontal = SIZE_EXPAND_FILL
	button.custom_minimum_size.y = 40
	# Elegido: fondo de bronce; libre: tinta con filo de bronce.
	var idle := StyleBoxFlat.new()
	idle.bg_color = Color(0.09, 0.08, 0.07)
	idle.border_color = KIT.BRONZE_DARK
	idle.set_border_width_all(1)
	idle.set_corner_radius_all(3)
	var chosen := idle.duplicate() as StyleBoxFlat
	chosen.bg_color = KIT.BRONZE_DARK
	chosen.border_color = KIT.BRONZE_LIGHT
	chosen.set_border_width_all(2)
	button.add_theme_stylebox_override("normal", idle)
	button.add_theme_stylebox_override("hover", idle)
	button.add_theme_stylebox_override("pressed", chosen)
	button.add_theme_stylebox_override("hover_pressed", chosen)
	button.add_theme_color_override("font_pressed_color", KIT.GOLD_TEXT)
	return button


func _pick_dragon(id: StringName) -> void:
	roster.select_dragon(id)
	_refresh()


func _pick_weapon(id: StringName) -> void:
	roster.select_weapon(id)
	_refresh()


func _refresh() -> void:
	var profile: Resource = _current_profile()
	var weapon: Resource = roster.selected_weapon()
	for button in dragon_buttons:
		button.set_pressed_no_signal(button.get_meta("id") == profile.id)
	for button in weapon_buttons:
		button.set_pressed_no_signal(button.get_meta("id") == weapon.id)
	for slot in spell_pickers.size():
		spell_pickers[slot].select(roster.SPELLS.find(roster.selected_spells[slot]))
	stats.text = "%s\n\nSalud %d · Velocidad %s\nBásico con %s: %d daño cada %.2f s\nQ tiro potente: %d daño · E: %s" % [
		profile.description, profile.max_health, String.num(profile.movement_speed, 1),
		weapon.display_name, weapon.damage_for(profile), weapon.cooldown_for(profile),
		profile.power_damage, "aura de la Guitarra" if weapon.ability == &"aura" else "pulso de %d daño" % profile.pulse_damage]
	play_button.text = _play_text(profile)
	if shop != null:
		var record: ConfigFile = roster.training_record()
		var balance := int(record.get_value("mission", "crystals", 0))
		var owned := bool(record.get_value("mission", "trail", false))
		shop.text = "Estela turquesa equipada" if owned else "Estela turquesa · 50 cristales (tienes %d)" % balance
		shop.disabled = owned or balance < 50
	_show_model(profile.id, weapon.id)


func _show_model(kind: StringName, weapon_id: StringName) -> void:
	if is_instance_valid(model):
		stage.remove_child(model)
		model.queue_free()
	model = SHOWCASE.flying(kind, weapon_id)
	if model == null:
		return
	model.name = "Dragon"
	model.position = Vector3(0, 0.9, 0)
	model.rotation.y = spin
	stage.add_child(model)


func _process(delta: float) -> void:
	spin += delta * 0.45
	if is_instance_valid(model):
		model.rotation.y = spin
		model.position.y = 0.9 + sin(spin * 2.6) * 0.08


## Entra en la modalidad a través de la pantalla de carga.
func play() -> void:
	LOADING.go(get_tree(), destination, mode_title)
