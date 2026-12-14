extends SceneTree
## ARAM: la balista dispara una saeta con modelo propio, retrocede y suena.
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
	change_scene_to_file("res://scenes/aram.tscn")
	await scene_changed
	var a = current_scene
	await process_frame
	expect(a.landscape != null and a.landscape.ballistas.size() == 2, "Dos ballestas en Halvalas")
	var root: Node3D = a.landscape.ballistas[0]
	var rest := root.position
	a.bank[0] = 80
	a._physics_process(1.0 / 60.0)
	expect(a.bank[0] == 5, "El disparo gasta 75 de oro")
	expect(a.bolts.size() == 1, "Sale una saeta")
	var shot: Node3D = a.bolts[0].shot
	expect(shot.name.begins_with("Saeta") and shot.get_child_count() >= 6, "La saeta tiene astil, punta, plumas y estela")
	var sounds := a.get_children().filter(func(n): return n is AudioStreamPlayer3D and n.stream == preload("res://assets/audio/tiro_potente.wav") and n.global_position.distance_to(shot.global_position) < 1.0)
	expect(sounds.size() == 1, "El disparo suena junto a la saeta")
	expect(not root.get_node("Cargada").visible, "La saeta cargada desaparece al disparar")
	for i in 6:
		await physics_frame
	expect(root.position.distance_to(rest) > 0.1, "La ballesta retrocede")
	await create_timer(1.6).timeout
	expect(root.position.distance_to(rest) < 0.01 and root.get_node("Cargada").visible, "La ballesta vuelve y se recarga")
	print("Balista: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
