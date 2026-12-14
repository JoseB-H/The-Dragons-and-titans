extends SceneTree
## La jinete se mueve por código: se inclina hacia el giro y hacia delante con la
## velocidad, y rebota con el aleteo.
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
	change_scene_to_file("res://scenes/proving_grounds.tscn")
	await scene_changed
	await process_frame
	var player = current_scene.player
	var presentation = player.get_node("Facing")
	expect(presentation.rider != null, "Cobre lleva a la jinete")
	var heights: Array[float] = []
	for i in 40:
		await process_frame
		heights.append(presentation.rider.position.y)
	expect(heights.max() - heights.min() > 0.01, "La jinete rebota con el aleteo")
	# Simula un giro rápido a la derecha a toda velocidad.
	for i in 30:
		presentation.model.rotation.z = 0.3
		presentation.previous_position = player.position - player.global_basis.z * 0.4
		presentation._animate_rider(1.0 / 60.0, 24.0)
	expect(presentation.rider.rotation.z > 0.1, "Se inclina hacia el giro")
	expect(presentation.rider.rotation.x < -0.1, "Se inclina hacia delante con la velocidad")
	print("Jinete viva: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
