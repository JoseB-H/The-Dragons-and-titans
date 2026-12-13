extends SceneTree
## Nethergate: niveles por bajas cercanas (como Halvalas), árbol de mejoras y HUD.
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
	change_scene_to_file("res://scenes/nethergate.tscn")
	await scene_changed
	for i in 3:
		await physics_frame
	var a = current_scene
	var p = a.player
	var hud: Control = a._tactical_hud
	expect(a.level_of(p) == 1 and a.points[p] == 0 and not a.upgrade_panel.visible and hud._player_level() == 1, "Empieza en nivel 1 sin puntos")
	# Un esbirro rival abatido cerca da 10 de experiencia.
	a._spawn_wave()
	var minion: Node3D = null
	for unit in a.constructs:
		if unit.faction == 2:
			minion = unit
			break
	expect(minion != null, "Hay esbirros rivales")
	if minion != null:
		minion.position = p.position + Vector3(3, 0, 0)
		minion.take_damage(10000, 1)
		expect(a.experience[p] == a.MINION_XP, "Un esbirro abatido cerca da experiencia")
	# Un dragón rival abatido cerca da 25.
	var rival: Node3D = a.teams[1][0]
	rival.position = p.position + Vector3(4, 0, 1)
	a._record_defeat(rival)
	expect(a.experience[p] == a.MINION_XP + a.DRAGON_XP and a.level_of(p) == 2 and a.points[p] == 1, "Un dragón abatido cerca sube de nivel")
	expect(a.upgrade_panel.visible and hud._player_level() == 2 and hud._player_xp_fraction() > 0.0, "El árbol de mejoras y el HUD lo muestran")
	var power: int = p.power_weapon.damage
	press(KEY_2)
	expect(p.power_weapon.damage > power and a.points[p] == 0 and hud._upgrade_ranks()[1] == 1, "La tecla 2 mejora el ataque secundario")
	print("Nethergate niveles: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
