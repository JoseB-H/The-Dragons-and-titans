extends SceneTree
## HUD y controles como en la captura del original que pasó el usuario: barra con vida,
## Q, W, retrato del dragón, E, R, D (cura), F (portal) y maná; árbol de mejoras con cinco
## «+» y teclas 1–5; oro con tope; equipo con retrato y arma.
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


func keys_of(hud: Control) -> Array:
	var keys := []
	for slot in hud._action_slots(hud.arena.player):
		keys.append(slot[1])
	return keys


func run() -> void:
	var roster = root.get_node("DragonRoster")
	expect(roster.uses_original_controls() and roster.selected_spells == [&"rejuvenate", &"recall"],
		"Predeterminado: controles originales con Rejuvenate (D) y Recall (F)")
	change_scene_to_file("res://scenes/classic_moba.tscn")
	await scene_changed
	var a = current_scene
	for i in 3:
		await process_frame
	var p = a.player
	var hud: Control = a._tactical_hud
	expect(keys_of(hud) == ["Q", "W", "", "E", "R", "D", "F"], "Barra: Q, W, retrato, E, R, D y F")
	var drawn := []
	for entry in hud.slot_rects:
		drawn.append(entry[1])
	expect(drawn == [&"q", &"w", &"portrait", &"e", &"r", &"d", &"f"], "La barra dibuja las siete casillas en orden")
	expect(p.get_node("SpellF").kind == &"recall" and p.get_node("SpellD").kind == &"rejuvenate", "D cura y F abre el portal")

	# Árbol de mejoras: cinco «+» sobre Q, W, retrato, E y R; teclas 1–5.
	a.points[p] = 3
	a._refresh_upgrades()
	hud.queue_redraw()
	await process_frame
	await process_frame
	var panel = a.upgrade_panel
	expect(panel.visible and panel.buttons.size() == 5, "Con puntos se ve el árbol de cinco «+»")
	var aligned := true
	for i in 5:
		var slot: Rect2 = hud.slot_rects[i][0]
		var button: Button = panel.buttons[i]
		aligned = aligned and absf(button.position.x + button.size.x * 0.5 - slot.get_center().x) < 2.0 and button.position.y < slot.position.y
	expect(aligned, "Cada «+» queda encima de su casilla")
	var power: int = p.power_weapon.damage
	press(KEY_2)
	expect(a.points[p] == 2 and p.power_weapon.damage == power + preload("res://scripts/ability_upgrades.gd").POWER_DAMAGE
		and a.upgrades[p]["power"] == 1, "La tecla 2 mejora el ataque secundario")
	var burst: int = p.weapon_r.damage
	press(KEY_5)
	expect(a.points[p] == 1 and p.weapon_r.damage > burst, "La tecla 5 mejora la habilidad R del arma")
	expect(p.weapon_r.tint != Color.WHITE, "El estallido de la R tiene su propio color")
	var health: int = p.max_health
	press(KEY_3)
	expect(a.points[p] == 0 and p.max_health == health + a.SCALE_HEALTH and not panel.visible, "La tecla 3 mejora al dragón y se oculta el árbol")
	press(KEY_1)
	expect(a.upgrades[p]["claws"] == 0, "Sin puntos, las teclas no gastan")
	expect(hud._upgrade_ranks() == [0, 1, 1, 0, 1], "Los rangos se muestran por casilla")

	# Oro con tope y barra de oro.
	p.position = Vector3(-6, 1.5, 0)
	a.wallets[p] = 90
	a._award(p.position, 0, 50)
	expect(a.wallets[p] == a.GOLD_CAP and hud._player_gold() == Vector2i(a.GOLD_CAP, a.GOLD_CAP), "El oro que se lleva tiene tope")

	# Equipo con retrato del dragón y arma equipada.
	var complete := true
	for row in hud._allies():
		complete = complete and hud._dragon_id(row[1]) != &"" and hud._weapon_id(row[1]) != &""
	expect(complete and hud._allies().size() == 5, "Cada aliado muestra su dragón y su arma")
	var ally: Node3D = a.teams[0][1]
	a.experience[ally] = 70
	expect(hud._ally_level(ally) == 3 and hud._ally_level(ally) == a.level_of(ally), "La lista del equipo muestra el nivel de cada aliado")

	# Esquema WASD: Clic y Q para los ataques; sin hechizos D y F.
	roster.set_control_scheme(&"mixto")
	change_scene_to_file("res://scenes/proving_grounds.tscn")
	await scene_changed
	await process_frame
	expect(keys_of(current_scene.hud) == ["Clic", "Q", "", "E", "R"], "Con WASD: Clic, Q, retrato, E y R")
	roster.set_control_scheme(&"original")
	print("HUD original: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
