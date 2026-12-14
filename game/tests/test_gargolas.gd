extends SceneTree
## Gárgolas del borde de la plaza (video A 6:40): cuatro cabezas de dragón de piedra que
## asoman del acantilado y echan un chorro de bruma que cae al vacío, lejos de la ruta.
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
	var heads: Array = current_scene.find_children("GargolaPlaza*", "Node3D", true, false)
	var streams: Array = current_scene.find_children("Chorro*", "CPUParticles3D", true, false)
	expect(heads.size() == 4, "Cuatro gárgolas (%d)" % heads.size())
	expect(streams.size() == 4, "Un chorro por gárgola (%d)" % streams.size())
	for head: Node3D in heads:
		expect(absf(head.global_position.z) > 8.0, "%s queda lejos de la ruta (z = %.1f)" % [head.name, head.global_position.z])
		var stone := true
		for found in head.find_children("*", "MeshInstance3D", true, false):
			stone = stone and (found as MeshInstance3D).get_surface_override_material(0) is ShaderMaterial
		expect(stone, "%s es de piedra" % head.name)
	for stream: CPUParticles3D in streams:
		expect(stream.emitting and stream.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "%s cae sin sombra" % stream.name)
		expect(stream.direction.y < 0.0 and stream.gravity.y < 0.0 and stream.global_position.y < 0.0, "%s cae hacia el vacío, por debajo del vuelo" % stream.name)
	print("Gárgolas: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
