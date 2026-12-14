extends Node3D
## Visor de los mismos GLB que usa la partida. Nunca altera la selección de combate.
const ASSETS := preload("res://scripts/dragon_presentation.gd").MODELS
## Titanes de la partida (modelos propios de tools/art/build_titan.py).
const TITANS := {
	&"titan": preload("res://assets/titans/titan.glb"),
	&"demonio": preload("res://assets/titans/titan_demon.glb"),
	&"serafin": preload("res://assets/titans/titan_seraph.glb"),
}
const DRAGON_ACTIONS := [[&"Flight", "Vuelo"], [&"Attack", "Ataque"], [&"Hit", "Impacto"], [&"Death", "Muerte"]]
const TITAN_ACTIONS := [[&"Walk", "Caminar"], [&"Attack", "Golpe"], [&"Idle", "Reposo"]]
const NAMES := {&"cobre": "Cobre", &"jade": "Jade", &"sentinela": "Sentinela", &"onix": "Ónix", &"tifon": "Tifón", &"carpa": "Carpa", &"titan": "Titán de piedra", &"demonio": "Titán demonio", &"serafin": "Titán serafín"}
const NOTES := {
	&"cobre": "Coraza de bronce y alas carmesí. Con la jinete.",
	&"jade": "Cuerpo esbelto, alas de hoz y aletas de aurora. Con la jinete.",
	&"sentinela": "Guardián de armadura glacial y ojos de hielo. Con la jinete.",
	&"onix": "Escamas negro violáceo, corona de hueso y maza en la cola. Con la jinete.",
	&"tifon": "Dragón serpiente sin alas: vuela ondulando. Cuernos de ciervo, bigotes y melena de fuego. Con la jinete.",
	&"carpa": "Dragón koi: nada en el aire con grandes aletas que baten como alas. Blanco con manchas naranja y negras. Con la jinete.",
	&"titan": "Gólem de piedra con grietas de runa: Nether y Caos.",
	&"demonio": "Titán de la jaula aliada: alas de murciélago y cuernos.",
	&"serafin": "Titán de la jaula rival: alas de plumas y halo.",
}
var action_buttons: Array[Button] = []
var model: Node3D
var animation: AnimationPlayer
var camera: Camera3D
var info: Label
var angle := -0.55
var distance := 7.0
var chosen: StringName = &"cobre"
var clip: StringName = &"Flight"
var dragging := false
var navigating := false

func _ready() -> void:
	var environment := WorldEnvironment.new()
	var settings := Environment.new()
	settings.background_mode = Environment.BG_COLOR
	settings.background_color = Color(0.025,0.038,0.055)
	settings.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	settings.ambient_light_color = Color(0.55,0.68,0.84)
	settings.ambient_light_energy = 0.65
	environment.environment = settings
	add_child(environment)
	for spec in [[Vector3(-0.8,-0.6,0), Color(1,0.88,0.71),1.4], [Vector3(-0.3,2.3,0),Color(0.37,0.65,1),0.8]]:
		var light := DirectionalLight3D.new()
		light.rotation = spec[0]
		light.light_color = spec[1]
		light.light_energy = spec[2]
		add_child(light)
	camera = Camera3D.new()
	camera.current = true
	camera.fov = 42
	add_child(camera)
	var layer := CanvasLayer.new()
	add_child(layer)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left",24)
	margin.add_theme_constant_override("margin_top",18)
	margin.add_theme_constant_override("margin_right",24)
	margin.add_theme_constant_override("margin_bottom",18)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(margin)
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(column)
	var title := Label.new()
	title.text = "DRAGONES  /  GALERÍA 3D"
	title.add_theme_font_size_override("font_size",25)
	column.add_child(title)
	info = Label.new()
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(info)
	var subjects := HBoxContainer.new()
	column.add_child(subjects)
	for id: StringName in [&"cobre", &"jade", &"sentinela", &"onix", &"tifon", &"carpa"]:
		_button(subjects, NAMES[id], func(): show_model(id))
	var titans := HBoxContainer.new()
	titans.name = "Titans"
	column.add_child(titans)
	for pair in [[&"titan", "Titán"], [&"demonio", "Demonio"], [&"serafin", "Serafín"]]:
		_button(titans, pair[1], func(): show_model(pair[0]))
	var space := Control.new()
	space.size_flags_vertical = Control.SIZE_EXPAND_FILL
	space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(space)
	var actions := HBoxContainer.new()
	column.add_child(actions)
	for index in 4:
		_button(actions, DRAGON_ACTIONS[index][1], func(): _action(index))
		action_buttons.append(actions.get_child(actions.get_child_count() - 1))
	_button(actions, "Volver", leave)
	var help := Label.new()
	help.text = "Arrastra el fondo: girar · Rueda: acercar / alejar · Esc: volver"
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(help)
	show_model(&"cobre")

func _button(row: Control, text: String, action: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(108,42)
	button.pressed.connect(action)
	row.add_child(button)

func _is_titan() -> bool:
	return TITANS.has(chosen)


## Los botones de acción cambian según el modelo: clips de dragón o de titán.
func _action(index: int) -> void:
	var actions: Array = TITAN_ACTIONS if _is_titan() else DRAGON_ACTIONS
	if index < actions.size():
		play_clip(actions[index][0])


func _relabel_actions() -> void:
	var actions: Array = TITAN_ACTIONS if _is_titan() else DRAGON_ACTIONS
	for index in action_buttons.size():
		action_buttons[index].visible = index < actions.size()
		if index < actions.size():
			action_buttons[index].text = actions[index][1]


func show_model(id: StringName) -> void:
	if not ASSETS.has(id) and not TITANS.has(id):
		return
	if is_instance_valid(model):
		remove_child(model)
		model.queue_free()
	chosen = id
	model = (TITANS[id] if TITANS.has(id) else ASSETS[id]).instantiate()
	add_child(model)
	# Cobre y Jade se muestran con la jinete y el arma equipada a la espalda.
	var roster := get_node_or_null("/root/DragonRoster")
	var weapon_id: StringName = roster.selected_weapon_id if roster != null else &""
	preload("res://scripts/dragon_presentation.gd").mount_rider_on(model, id, weapon_id)
	animation = model.find_children("*", "AnimationPlayer", true, false)[0]
	# Duplicar cada Animation evita modificar recursos de partida o de otra vista.
	var source := animation.get_animation_library(&"")
	var library := AnimationLibrary.new()
	for name_text in source.get_animation_list():
		var item := source.get_animation(name_text).duplicate() as Animation
		item.loop_mode = Animation.LOOP_LINEAR if name_text in [&"Flight", &"Walk", &"Idle"] else Animation.LOOP_NONE
		library.add_animation(name_text,item)
	animation.remove_animation_library(&"")
	animation.add_animation_library(&"",library)
	_relabel_actions()
	play_clip(&"Walk" if _is_titan() else &"Flight")

func play_clip(value: StringName) -> void:
	clip = value
	animation.stop()
	animation.play(clip)
	var labels := {}
	for pair in DRAGON_ACTIONS + TITAN_ACTIONS:
		labels[pair[0]] = pair[1]
	info.text = "%s · %s\n%s" % [NAMES[chosen], labels[clip], NOTES[chosen]]

func _process(_delta: float) -> void:
	# Los titanes miden unos 3 m con el origen en los pies: se mira más arriba y desde más lejos.
	var focus := Vector3(0, 1.5, 0) if _is_titan() else Vector3(0, 0.05, 0.15)
	var reach := distance * (1.45 if _is_titan() else 1.0)
	camera.position = focus + Vector3(sin(angle)*reach, reach*0.42 - focus.y*0.5, -cos(angle)*reach)
	camera.look_at(focus)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			dragging = event.pressed
		elif event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			distance = clampf(distance + (-0.45 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 0.45),4.5,11)
	elif event is InputEventMouseMotion and dragging:
		angle += event.relative.x * 0.009
	elif event.is_action_pressed("ui_cancel"):
		leave()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		dragging = false

func leave() -> void:
	if navigating:
		return
	navigating = true
	if get_tree().change_scene_to_file("res://scenes/dragon_selection.tscn") != OK:
		navigating = false
