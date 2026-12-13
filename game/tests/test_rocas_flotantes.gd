extends SceneTree
## Peñascos flotantes facetados (video A 8:30): roca oscura, casi plana arriba y afilada
## abajo, en Proving Grounds, el MOBA y Capture Points, sin relieve que separe sus caras.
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
	for scene in ["proving_grounds", "classic_moba", "capture_points"]:
		change_scene_to_file("res://scenes/%s.tscn" % scene)
		await scene_changed
		await process_frame
		var rocks := 0
		var flat := true
		var variants := {}
		for found in current_scene.find_children("*", "MeshInstance3D", true, false):
			var node := found as MeshInstance3D
			if node.mesh == null or not String(node.mesh.resource_name).begins_with("roca_flotante"):
				continue
			rocks += 1
			variants[node.mesh.resource_name] = true
			var material := node.material_override as ShaderMaterial
			flat = flat and material != null and is_zero_approx(float(material.get_shader_parameter("lump")))
		expect(rocks >= (60 if scene == "classic_moba" else 20), "%s: peñascos facetados (%d)" % [scene, rocks])
		expect(variants.size() == 3, "%s: las tres variantes" % scene)
		expect(flat, "%s: sin relieve en el sombreador (caras planas)" % scene)
	print("Rocas flotantes: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
