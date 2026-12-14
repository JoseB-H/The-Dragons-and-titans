extends SceneTree
## Torretas de Capture Points: tambor de sillares, cornisa y emisor modelados en Blender
## (tools/art/build_torreta.py) bajo la cúpula de energía del color del equipo.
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
	for i in 3:
		await physics_frame
	var a = current_scene
	a.set_physics_process(false)
	a._occupy(2, 1)
	await physics_frame
	var towers: Array = a.guards[2]
	expect(towers.size() == 4, "Ocupar un punto levanta cuatro torretas")
	for tower: Node3D in towers:
		var drum := tower.find_child("Tambor", true, false)
		expect(drum != null, "La torreta usa el tambor modelado")
		if drum == null:
			continue
		var looks := {}
		for found in drum.find_children("*", "MeshInstance3D", true, false):
			var mesh_node := found as MeshInstance3D
			for surface in mesh_node.mesh.get_surface_count():
				looks[mesh_node.mesh.surface_get_material(surface).resource_name] = mesh_node.get_surface_override_material(surface)
		expect(looks.get("Piedra") is ShaderMaterial and looks.get("Metal") is StandardMaterial3D, "Piedra con el shader de piedra y metal oscuro")
		var domes := 0
		for found in tower.find_children("*", "MeshInstance3D", true, false):
			var mesh_node := found as MeshInstance3D
			if mesh_node.mesh is SphereMesh and (mesh_node.mesh as SphereMesh).is_hemisphere:
				domes += 1
		expect(domes == 1, "Conserva la cúpula de energía")
	print("Torreta: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
