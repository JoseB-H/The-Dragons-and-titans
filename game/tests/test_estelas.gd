extends SceneTree
## Estelas en las puntas de las alas: aparecen al volar deprisa, siguen a las puntas y se
## desvanecen al frenar.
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
	for i in 3:
		await physics_frame
	var a = current_scene
	a.set_physics_process(false)
	var p = a.player
	var trails: MeshInstance3D = p.find_child("EstelaAlas", true, false)
	expect(trails != null, "El dragón lleva estelas en las alas")
	if trails == null:
		print("Estelas: %d comprobaciones, %d fallos" % [checks, failures])
		quit(1)
		return
	expect(trails.tips.size() == 2, "Una por cada punta de ala")
	p.set_physics_process(false)
	p.velocity = Vector3.ZERO
	for i in 10:
		await process_frame
	expect(trails.visible_trails() == 0, "Parado, sin estelas")
	p.velocity = Vector3(9, 0, 0)
	for i in 20:
		p.position += Vector3(0.15, 0, 0)
		await process_frame
	expect(trails.visible_trails() == 2, "Al volar deprisa aparecen las dos estelas")
	var left: Vector3 = trails.tips[0].global_position
	var right: Vector3 = trails.tips[1].global_position
	expect(left.distance_to(right) > 2.5, "Las estelas salen de las puntas, separadas por la envergadura")
	p.velocity = Vector3.ZERO
	for i in 40:
		await process_frame
	expect(trails.visible_trails() == 0, "Al frenar se desvanecen")
	var bots := 0
	for bot in a.bots:
		if bot.find_child("EstelaAlas", true, false) != null:
			bots += 1
	expect(bots == a.bots.size(), "Los bots también las llevan")
	print("Estelas: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
