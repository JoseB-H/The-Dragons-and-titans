extends SceneTree
## Campos de cristales de Nethergate (video B 2:50): dos macizos de púas azules por meseta,
## con su sombreador de punta clara y una roca en medio; sin el racimo anterior de 9 púas.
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
	change_scene_to_file("res://scenes/nethergate.tscn")
	await scene_changed
	await process_frame
	var landscape: Node = current_scene.landscape
	var fields: Array[Node3D] = []
	for child in landscape.get_children():
		if child.name.begins_with("CampoCristales"):
			fields.append(child)
	expect(fields.size() == 4, "Dos campos de cristales por meseta (%d)" % fields.size())
	var shaded := true
	var triangles := 0
	for field in fields:
		for found in field.find_children("*", "MeshInstance3D", true, false):
			var mesh_node := found as MeshInstance3D
			for surface in mesh_node.mesh.get_surface_count():
				var source := mesh_node.mesh.surface_get_material(surface)
				var applied := mesh_node.get_surface_override_material(surface)
				if source.resource_name == "Cristal":
					shaded = shaded and applied is ShaderMaterial and (applied as ShaderMaterial).shader.resource_path.ends_with("cristal.gdshader")
					triangles += mesh_node.mesh.surface_get_array_index_len(surface) / 3
	expect(shaded, "Las púas usan el sombreador de cristal")
	expect(triangles / maxi(fields.size(), 1) > 3000, "Cientos de púas por campo (%d triángulos)" % [triangles / maxi(fields.size(), 1)])
	expect(not landscape.get_script().source_code.contains("crystal_patch"), "Ya no se usa el racimo de 9 púas")
	print("Cristales: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
