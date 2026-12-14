extends Control
## Previa de la partida: antes de entrar en una modalidad, el jugador ve su dragón en 3D,
## con la jinete y el arma a la espalda, y elige dragón, arma y (con los controles
## originales) los hechizos D y F. «Jugar» pasa por la pantalla de carga.
## Interfaz propia del proyecto (paleta de hud_kit).

const KIT := preload("res://scripts/hud_kit.gd")
const SHOWCASE := preload("res://scripts/dragon_showcase.gd")
## Vitrina del video A (2:00): estrado de losas entre menhires con anillos morados, en un
## bosque oscuro. Modelos de tools/art/build_vitrina.py.
const DAIS := preload("res://assets/menu/vitrina/estrado.glb")
const MENHIR := preload("res://assets/menu/vitrina/menhir.glb")
const PINE := preload("res://assets/menu/vitrina/pino.glb")
const RING_COLOR := Color(0.62, 0.36, 1.0)
var rings: Array[Node3D] = []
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
var rune_buttons: Array[Button] = []
## Modos con niveles, donde se activan las runas (runes.gd).
const RUNE_MODES := ["classic_moba.tscn", "capture_points.tscn", "aram.tscn", "nethergate.tscn"]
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
	env.background_color = Color("#0b0f12")
	env.fog_enabled = true
	env.fog_light_color = Color(0.07, 0.09, 0.11)
	env.fog_density = 0.045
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
	_build_showcase(stage)
	var camera := Camera3D.new()
	camera.fov = 38
	# looking_at sobre la transformación: la vista aún no está en el árbol (look_at fallaría).
	camera.transform = Transform3D(Basis(), Vector3(0, 3.6, 9.0)).looking_at(Vector3(0, 1.0, 0))
	stage.add_child(camera)
	return view


## Estrado de losas, tres menhires detrás con dos anillos morados cada uno y un anillo de
## pinos oscuros que la niebla funde con el fondo.
func _build_showcase(stage: Node3D) -> void:
	var P := preload("res://scripts/pg_props.gd")
	var dais: Node3D = DAIS.instantiate()
	dais.name = "Estrado"
	dais.position = Vector3.DOWN * 0.27
	stage.add_child(dais)
	P.override_materials(dais, {
		"Losa": P.rock_material(Color("2b2925"), Color("504b43"), Color("7b7368"), 0.0, 0.0),
		"Roca": P.rock_material(Color("1c1a18"), Color("383430"), Color("5c554d"), 0.0, 0.0),
	})
	var stone := P.rock_material(Color("2a2530"), Color("554b5e"), Color("877b92"), 0.0, 0.0)
	var glow := P.shader(P.ENERGY, {"color": RING_COLOR, "mode": 0, "intensity": 1.4})
	for index in 3:
		var angle := deg_to_rad(-150.0 + index * 60.0)
		var menhir: Node3D = MENHIR.instantiate()
		menhir.name = "Menhir%d" % index
		menhir.position = Vector3(cos(angle), 0, sin(angle)) * 3.9 + Vector3.DOWN * 0.3
		menhir.rotation.y = -angle
		menhir.scale = Vector3.ONE * 1.1
		stage.add_child(menhir)
		P.override_materials(menhir, {"Roca": stone})
		# Bruma morada que sale de la base del menhir y luz del mismo color (video A 2:00).
		stage.add_child(_menhir_mist(menhir.position + Vector3.UP * 0.25, index))
		var light := OmniLight3D.new()
		light.light_color = RING_COLOR
		light.light_energy = 0.9
		light.omni_range = 3.2
		light.position = menhir.position + Vector3.UP * 1.4
		stage.add_child(light)
		for level in 2:
			var ring := TorusMesh.new()
			ring.inner_radius = 0.82
			ring.outer_radius = 0.9
			ring.rings = 40
			var holder := Node3D.new()
			holder.position = menhir.position + Vector3.UP * (1.0 + level * 0.95)
			holder.rotation = Vector3(0.18 - level * 0.3, 0, 0.12)
			stage.add_child(holder)
			var band := MeshInstance3D.new()
			band.mesh = ring
			band.material_override = glow
			band.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			holder.add_child(band)
			rings.append(holder)
	# Siluetas: sin luz, para que la luz principal no aclare las copas; la niebla las funde.
	var leaves := StandardMaterial3D.new()
	leaves.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	leaves.albedo_color = Color("0a130f")
	var bark := leaves
	var random := RandomNumberGenerator.new()
	random.seed = 2000
	for index in 18:
		var angle := deg_to_rad(-180.0 + index * 10.0 + random.randf_range(-3.0, 3.0))
		var reach := random.randf_range(11.0, 17.0)
		var pine: Node3D = PINE.instantiate()
		pine.position = Vector3(cos(angle) * reach, -0.4, sin(angle) * reach)
		pine.scale = Vector3.ONE * random.randf_range(1.3, 2.0)
		stage.add_child(pine)
		P.override_materials(pine, {"Copa": leaves, "Tronco": bark})


func _menhir_mist(at: Vector3, index: int) -> CPUParticles3D:
	var puff := GradientTexture2D.new()
	puff.fill = GradientTexture2D.FILL_RADIAL
	puff.fill_from = Vector2(0.5, 0.5)
	puff.fill_to = Vector2(1.0, 0.5)
	var fade := Gradient.new()
	fade.set_color(0, Color(1, 1, 1, 0.5))
	fade.set_color(1, Color(1, 1, 1, 0.0))
	puff.gradient = fade
	var material := StandardMaterial3D.new()
	material.albedo_texture = puff
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	material.vertex_color_use_as_albedo = true
	var quad := QuadMesh.new()
	quad.size = Vector2(1.4, 1.4)
	quad.material = material
	var mist := CPUParticles3D.new()
	mist.name = "BrumaMenhir%d" % index
	mist.mesh = quad
	mist.amount = 14
	mist.lifetime = 3.5
	mist.preprocess = 3.5
	mist.position = at
	mist.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	mist.emission_sphere_radius = 0.6
	mist.direction = Vector3(0, 0.3, 1)
	mist.spread = 70.0
	mist.gravity = Vector3.ZERO
	mist.initial_velocity_min = 0.25
	mist.initial_velocity_max = 0.6
	var grow := Curve.new()
	grow.add_point(Vector2(0, 0.6))
	grow.add_point(Vector2(1, 1.8))
	mist.scale_amount_curve = grow
	var ramp := Gradient.new()
	ramp.set_color(0, Color(RING_COLOR, 0.0))
	ramp.add_point(0.3, Color(RING_COLOR, 0.45))
	ramp.set_color(ramp.get_point_count() - 1, Color(RING_COLOR, 0.0))
	mist.color_ramp = ramp
	mist.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mist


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
	if RUNE_MODES.any(func(scene: String): return destination.ends_with(scene)):
		_section(column, "Página de runas (2 por nivel)")
		var pages := HBoxContainer.new()
		pages.name = "PaginasRunas"
		column.add_child(pages)
		for page in roster.RUNE_PAGES:
			var button := _choice(preload("res://scripts/runes.gd").PAGE_NAMES[page])
			button.set_meta("id", page)
			button.pressed.connect(func():
				roster.select_rune_page(page)
				_refresh())
			pages.add_child(button)
			rune_buttons.append(button)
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
	var dragons := HFlowContainer.new()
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
	for button in rune_buttons:
		button.set_pressed_no_signal(button.get_meta("id") == roster.selected_rune_page)
	# Teclas según el esquema: con los controles originales el tiro potente va en la W.
	var power_key := "W" if roster.uses_original_controls() else "Q"
	var power_name: String = {&"explosion": "explosión", &"enredo": "enredo que aturde", &"cadena": "hielo en cadena", &"drenaje": "robo de vida", &"rafaga": "ráfaga que atraviesa", &"abanico": "abanico de burbujas"}.get(profile.power_kind, "tiro potente")
	# Nombre de la R de cada arma (equipment_profile.r_ability).
	var r_name: String = {&"llamarada": "llamarada", &"sismo": "sismo que aturde", &"acorde": "acorde", &"marea": "marea"}.get(weapon.r_ability, "estallido")
	stats.text = "%s\n\nSalud %d · Velocidad %s\nAliento con %s: %d daño cada %.2f s\n%s %s: %d daño · E: %s · R: %s" % [
		profile.description, profile.max_health, String.num(profile.movement_speed, 1),
		weapon.display_name, weapon.damage_for(profile), weapon.cooldown_for(profile),
		power_key, power_name, profile.power_damage, "aura de la Guitarra" if weapon.ability == &"aura" else "pulso de %d daño" % profile.pulse_damage, r_name]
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
	for ring in rings:
		ring.rotate_object_local(Vector3.UP, delta * 0.9)
	if is_instance_valid(model):
		model.rotation.y = spin
		model.position.y = 0.9 + sin(spin * 2.6) * 0.08


## Entra en la modalidad a través de la pantalla de carga.
func play() -> void:
	LOADING.go(get_tree(), destination, mode_title)
