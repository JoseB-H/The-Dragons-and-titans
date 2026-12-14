extends SceneTree
## Esquema de controles «Original»: se elige en el atlas, se guarda y libera WASD.
var failures := 0
var checks := 0

func _initialize() -> void:
	run.call_deferred()

func expect(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr(label)

func press(code: int, down: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func run() -> void:
	var roster = root.get_node("DragonRoster")
	expect(roster.get_control_scheme() == &"original", "Esquema por defecto: el del original (Q/W/E/R y D/F)")
	change_scene_to_file("res://scenes/world_menu.tscn")
	await scene_changed
	var button: Button = current_scene.find_child("ControlScheme", true, false)
	expect(button != null and button.text.contains("Original"), "Botón de controles en el atlas")
	button.pressed.emit()
	expect(roster.uses_click_to_move() and roster.uses_original_controls() and button.text.contains("Clic"), "El botón pasa a clic para mover")
	button.pressed.emit()
	expect(not roster.uses_original_controls() and button.text.contains("WASD"), "El botón cambia al esquema WASD")
	button.pressed.emit()
	expect(roster.uses_original_controls() and not roster.uses_click_to_move() and button.text.contains("Original"), "El botón vuelve al esquema original")
	var saved := ConfigFile.new()
	expect(saved.load(roster.SETTINGS) == OK and saved.get_value("controles", "esquema", "") == "original", "Esquema guardado")
	expect(not roster.set_control_scheme(&"inventado"), "Rechaza esquemas desconocidos")

	change_scene_to_file("res://scenes/proving_grounds.tscn")
	await scene_changed
	var game = current_scene
	var player = game.player
	expect(player.original_controls, "El dragón lee el esquema original")
	expect(game.hud._controls_hint().contains("Shift"), "Ayuda de controles original")
	game._physics_process(1.7)
	expect(game.hud._mode_objective().contains("clic derecho"), "Instrucción adaptada al esquema")
	root.warp_mouse(root.get_visible_rect().size * 0.5 + Vector2(180, 65))
	await process_frame
	await process_frame
	var start: Vector3 = player.position
	Input.action_press("move_forward")
	Input.action_press("move_right")
	player._physics_process(0.2)
	Input.action_release("move_forward")
	Input.action_release("move_right")
	expect(player.position.is_equal_approx(start), "WASD no mueve en el esquema original")
	Input.action_press("fly_to_cursor")
	player._physics_process(0.2)
	Input.action_release("fly_to_cursor")
	expect(not player.position.is_equal_approx(start), "Clic derecho o Shift vuela al cursor")
	# Teclas del original (wiki «Getting Started»): Q principal, W secundario, R arma.
	player.mana = 100.0
	for spec in [[KEY_Q, player.weapon, "Q dispara el ataque principal"], [KEY_W, player.power_weapon, "W lanza el ataque secundario"],
			[KEY_R, player.weapon_r, "R usa la segunda habilidad del arma"]]:
		spec[1].cooldown_remaining = 0.0
		press(spec[0], true)
		player._physics_process(0.016)
		press(spec[0], false)
		expect(spec[1].cooldown_remaining > 0.0, spec[2])

	button = null
	roster.set_control_scheme(&"mixto")
	change_scene_to_file("res://scenes/proving_grounds.tscn")
	await scene_changed
	game = current_scene
	player = game.player
	game._physics_process(1.7)
	start = player.position
	Input.action_press("move_forward")
	player._physics_process(0.2)
	Input.action_release("move_forward")
	expect(not player.original_controls and not player.position.is_equal_approx(start), "WASD vuelve a mover en el esquema mixto")
	print("Esquema de controles: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
