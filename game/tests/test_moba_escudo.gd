extends SceneTree
## MOBA: el escudo de la jaula baja de golpe por obelisco y se desgasta por santuario (wiki).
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
	change_scene_to_file("res://scenes/classic_moba.tscn")
	await scene_changed
	var a = current_scene
	await process_frame
	expect(is_equal_approx(a.cage_shield[1], a.CAGE_SHIELD) and a.rival_core.shielded, "Escudo completo al empezar")
	for tower in a.defenses[1]:
		tower.take_damage(10000, 1)
	var obelisks: Array = a.structures[1].filter(func(o): return o.skin == "obelisk")
	var shrines: Array = a.structures[1].filter(func(o): return o.skin == "shrine")
	expect(obelisks.size() == 4 and shrines.size() == 2, "4 obeliscos y 2 santuarios por equipo")
	obelisks[0].take_damage(10000, 1)
	expect(is_equal_approx(a.cage_shield[1], a.CAGE_SHIELD - a.OBELISK_CHUNK) and a.rival_core.shielded, "Un obelisco quita un trozo de golpe")
	var before: float = a.cage_shield[1]
	a._physics_process(1.0)
	expect(is_equal_approx(a.cage_shield[1], before), "Sin santuarios caídos no hay desgaste")
	shrines[0].take_damage(10000, 1)
	a._physics_process(1.0)
	expect(is_equal_approx(a.cage_shield[1], before - a.SHRINE_DECAY), "Un santuario caído desgasta el escudo")
	shrines[1].take_damage(10000, 1)
	before = a.cage_shield[1]
	a._physics_process(1.0)
	expect(is_equal_approx(a.cage_shield[1], before - 2.0 * a.SHRINE_DECAY), "Dos santuarios lo desgastan el doble")
	var hud = a.find_children("*", "Control", true, false).filter(func(c): return c.has_method("_banner_value"))[0]
	expect(hud._banner_value(1) == str(ceili(a.cage_shield[1])), "El estandarte muestra el escudo")
	for obelisk in obelisks.slice(1):
		obelisk.take_damage(10000, 1)
	expect(not a.rival_core.shielded and a.cage_shield[1] == 0.0, "Sin escudo, la jaula queda vulnerable")
	expect(hud._banner_value(1) == str(int(a.rival_core.current_health)), "Después el estandarte muestra la vida de la jaula")
	expect(a.home_core.shielded and is_equal_approx(a.cage_shield[0], a.CAGE_SHIELD), "El equipo aliado no se ve afectado")
	print("Escudo de la jaula: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
