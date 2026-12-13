extends SceneTree
## Vitrina de la vista previa (video A 2:00): estrado de losas, tres menhires con anillos
## morados que giran y un bosque oscuro al fondo.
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
	var prematch_script: GDScript = load("res://scripts/prematch.gd")
	prematch_script.prepare("res://scenes/classic_moba.tscn", "El Pacto", "MOBA clásico")
	change_scene_to_file("res://scenes/prematch.tscn")
	await scene_changed
	await process_frame
	var screen: Node = current_scene
	var stage: Node3D = screen.stage
	expect(stage.get_node_or_null("Estrado") != null, "Estrado de losas")
	var menhirs := 0
	for index in 3:
		if stage.get_node_or_null("Menhir%d" % index) != null:
			menhirs += 1
	expect(menhirs == 3, "Tres menhires (%d)" % menhirs)
	expect(screen.rings.size() == 6, "Dos anillos por menhir (%d)" % screen.rings.size())
	var before: Basis = screen.rings[0].basis
	for frame in 10:
		await process_frame
	expect(not screen.rings[0].basis.is_equal_approx(before), "Los anillos giran")
	var lit := true
	for found in stage.find_children("*", "MeshInstance3D", true, false):
		var mesh_node := found as MeshInstance3D
		if mesh_node.mesh is CylinderMesh and is_equal_approx((mesh_node.mesh as CylinderMesh).top_radius, 2.0):
			lit = false
	expect(lit, "Sin el disco de runas anterior")
	var mists := stage.find_children("BrumaMenhir*", "CPUParticles3D", false, false)
	expect(mists.size() == 3 and mists.all(func(m): return m.emitting), "Bruma morada al pie de cada menhir (%d)" % mists.size())
	print("Vitrina: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
