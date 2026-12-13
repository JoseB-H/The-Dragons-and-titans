extends SceneTree
## Capture Points: nivel máximo 15 y 1 punto de mejora por nivel, como en el MOBA.
var failures := 0
var checks := 0

func _initialize() -> void:
	run.call_deferred()

func expect(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr(label)

func run() -> void:
	change_scene_to_file("res://scenes/capture_points.tscn")
	await scene_changed
	var a = current_scene
	await process_frame
	var p = a.player
	expect(a.level[p] == 1 and a.points[p] == 0 and not a.upgrade_panel.visible, "Empieza en nivel 1 sin puntos")
	a.xp[p] = 61.0
	a._physics_process(0.016)
	expect(a.level[p] == 3 and a.points[p] == 2 and a.upgrade_panel.visible, "Nivel 3 con 2 puntos y panel visible")
	var damage: int = p.weapon.damage
	a.upgrade_panel.claws.pressed.emit()
	expect(p.weapon.damage == damage + a.CLAW_DAMAGE and a.points[p] == 1, "Garras suben el daño")
	a.upgrade_panel.scales.pressed.emit()
	expect(a.points[p] == 0 and not a.upgrade_panel.visible, "Escamas gastan el último punto")
	a.xp[p] = 5000.0
	a._physics_process(0.016)
	expect(a.level[p] == a.MAX_LEVEL and a.points[p] == a.MAX_LEVEL - 3, "Tope en nivel 15")
	var bot: Node3D = a.bots[0]
	a.xp[bot] = 95.0
	a._physics_process(0.016)
	expect(a.points[bot] == 0 and a.upgrades[bot].claws + a.upgrades[bot].scales == 3, "Los bots gastan sus puntos solos")
	print("Capture mejoras: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
