extends SceneTree
## Tifón, dragón serpiente sin alas (tools/art/build_serpiente.py): modelo con las cuatro
## animaciones del juego, montura con la jinete, y entre los bots de los modos 5 contra 5.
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
	var presentation := preload("res://scripts/dragon_presentation.gd")
	expect(presentation.MODELS.has(&"tifon"), "Tifón tiene modelo")
	var model: Node3D = presentation.MODELS[&"tifon"].instantiate()
	root.add_child(model)
	var player: AnimationPlayer = model.find_children("*", "AnimationPlayer", true, false)[0]
	for clip in [&"Flight", &"Attack", &"Hit", &"Death"]:
		expect(player.has_animation(clip), "Animación %s" % clip)
	var skeleton: Skeleton3D = model.find_children("*", "Skeleton3D", true, false)[0]
	expect(skeleton.find_bone("Spine") >= 0 and skeleton.find_bone("Tail9") >= 0 and skeleton.find_bone("TipL") < 0, "Cuerpo largo de serpiente y sin alas")
	expect(not presentation.mount_rider_on(model, &"tifon").is_empty(), "La jinete monta a Tifón")
	model.queue_free()
	change_scene_to_file("res://scenes/classic_moba.tscn")
	await scene_changed
	for i in 3:
		await physics_frame
	var a = current_scene
	a.set_physics_process(false)
	var serpents := []
	for bot in a.bots:
		if bot.model_id == &"tifon":
			serpents.append(bot)
	expect(not serpents.is_empty(), "Tifón vuela entre los bots del MOBA")
	if not serpents.is_empty():
		var visual: Node = serpents[0].find_child("Model", true, false)
		expect(visual != null, "El bot muestra el modelo de Tifón")
		expect(serpents[0].find_child("EstelaAlas", true, false) == null or serpents[0].find_child("EstelaAlas", true, false).tips.is_empty(), "Sin alas, sin estelas")
	print("Tifón: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
