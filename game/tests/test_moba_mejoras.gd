extends SceneTree
## MOBA: 1 punto de mejora por nivel y nivel máximo 15 (guía de runas, verificado).
var failures := 0
var checks := 0

func _initialize() -> void:
	run.call_deferred()

func expect(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr(label)

func deposit(a, dragon: Node3D, gold: int) -> void:
	a.wallets[dragon] = gold
	dragon.position = a.hoards[dragon.faction - 1][1]
	a._physics_process(0.016)

func run() -> void:
	change_scene_to_file("res://scenes/classic_moba.tscn")
	await scene_changed
	var a = current_scene
	await process_frame
	var p = a.player
	expect(a.level_of(p) == 1 and a.points[p] == 0 and not a.upgrade_panel.visible, "Empieza en nivel 1 sin puntos")
	deposit(a, p, 65)
	expect(a.level_of(p) == 3 and a.points[p] == 2, "65 de experiencia: nivel 3 y 2 puntos")
	expect(a.upgrade_panel.visible and a.points_label.text.contains("2 puntos"), "Panel de mejora visible con los puntos")
	var damage: int = p.weapon.damage
	a.upgrade_claws.pressed.emit()
	expect(p.weapon.damage == damage + a.CLAW_DAMAGE and a.points[p] == 1, "Garras suben el daño")
	var health: int = p.max_health
	a.upgrade_scales.pressed.emit()
	expect(p.max_health == health + a.SCALE_HEALTH and a.points[p] == 0 and not a.upgrade_panel.visible, "Escamas suben la vida y el panel se oculta")
	expect(not a.spend(p, "claws"), "Sin puntos no se puede mejorar")
	deposit(a, p, 1000)
	expect(a.level_of(p) == a.MAX_LEVEL and a.points[p] == a.MAX_LEVEL - 3, "Nivel máximo 15: solo los puntos hasta 15")
	deposit(a, p, 500)
	expect(a.level_of(p) == a.MAX_LEVEL and a.points[p] == a.MAX_LEVEL - 3, "Por encima de 15 no hay más puntos")
	var hud = a.find_children("*", "Control", true, false).filter(func(c): return c.has_method("_player_level"))[0]
	expect(hud._player_level() == 15 and is_equal_approx(hud._player_xp_fraction(), 1.0), "El HUD muestra nivel 15 con la barra llena")
	var bot: Node3D = a.bots[0]
	var bot_side: int = bot.faction - 1
	var bot_damage: int = bot.weapon.damage
	a.wallets[bot] = 60
	bot.position = a.hoards[bot_side][1]
	a._physics_process(0.016)
	expect(a.points[bot] == 0 and a.upgrades[bot].claws + a.upgrades[bot].scales == 2 and bot.weapon.damage >= bot_damage, "Los bots gastan sus puntos solos")
	print("MOBA mejoras: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
