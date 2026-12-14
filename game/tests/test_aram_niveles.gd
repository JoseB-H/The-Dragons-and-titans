extends SceneTree
## Halvalas (ARAM): niveles, puntos y árbol de mejoras como en el MOBA. El oro se deposita
## solo, así que cada baja da experiencia al aliado más cercano.
var failures := 0
var checks := 0


func _initialize() -> void:
	run.call_deferred()


func expect(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr(label)


func press(code: int) -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.physical_keycode = code
		event.pressed = down
		Input.parse_input_event(event)
		Input.flush_buffered_events()


func run() -> void:
	change_scene_to_file("res://scenes/aram.tscn")
	await scene_changed
	for i in 3:
		await physics_frame
	var a = current_scene
	var p = a.player
	var hud: Control = a._tactical_hud
	expect(a.level_of(p) == 1 and a.points[p] == 0 and not a.upgrade_panel.visible, "Empieza en nivel 1 sin puntos")
	a._grant(p.position, 0, 65)
	expect(a.level_of(p) == 3 and a.points[p] == 2 and a.upgrade_panel.visible, "Una baja cercana da experiencia: nivel 3 y 2 puntos")
	expect(hud._player_level() == 3 and hud._player_xp_fraction() > 0.1, "El HUD muestra nivel y experiencia")
	var damage: int = p.weapon.damage
	press(KEY_1)
	expect(p.weapon.damage == damage + a.CLAW_DAMAGE and a.points[p] == 1, "La tecla 1 mejora el ataque principal")
	press(KEY_4)
	expect(a.points[p] == 0 and a.upgrades[p]["weapon_e"] == 1 and not a.upgrade_panel.visible, "La tecla 4 mejora la habilidad E y se oculta el árbol")
	# Un bot lejos del jugador recibe la experiencia y gasta solo.
	var bot: Node3D = a.teams[0][1]
	bot.position = p.position + Vector3(0, 0, 30)
	a._grant(bot.position, 0, 40)
	expect(a.level_of(bot) == 2 and a.points[bot] == 0 and a.upgrades[bot]["claws"] + a.upgrades[bot]["scales"] == 1, "El bot sube de nivel y gasta su punto")
	var far_before: int = a.experience[p]
	a._grant(p.position + Vector3(60, 0, 0), 0, 30)
	expect(a.experience[p] == far_before, "Una baja lejana no da experiencia")
	a.bank[0] = 40
	expect(hud._player_gold() == Vector2i(40, 75), "La barra de oro muestra el banco de la balista")
	print("ARAM niveles: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
