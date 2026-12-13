extends SceneTree
## Jaula del titán modelada (video A 6:15): barrotes curvos como cuernos que se cierran
## sobre el titán, rayos azules entre ellos, disco brillante y el titán dentro.
const P := preload("res://scripts/pg_props.gd")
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
	for kind in ["cage_demon", "cage_seraph"]:
		var core := Node3D.new()
		root.add_child(core)
		var built: Dictionary = P.skin(core, kind, Color.WHITE)
		expect(built.get("main") != null, "%s: el titán es la pieza principal" % kind)
		var model := core.find_child("JaulaModelo", true, false) as Node3D
		expect(model != null, "%s lleva el modelo de jaula" % kind)
		if model == null:
			continue
		var names := {}
		var ready := true
		for found in model.find_children("*", "MeshInstance3D", true, false):
			var mesh_node := found as MeshInstance3D
			for surface in mesh_node.mesh.get_surface_count():
				names[mesh_node.mesh.surface_get_material(surface).resource_name] = mesh_node.get_surface_override_material(surface)
				ready = ready and mesh_node.get_surface_override_material(surface) != null
		expect(names.has("Piedra") and names.has("Cuerno") and names.has("Rayo"), "%s: zócalo, cuernos y rayos" % kind)
		expect(ready, "%s: cada parte lleva su material" % kind)
		if names.has("Rayo"):
			var bolt := names["Rayo"] as ShaderMaterial
			expect(bolt != null and int(bolt.get_shader_parameter("mode")) == 2, "%s: los rayos chisporrotean" % kind)
		expect(core.find_children("*", "AnimationPlayer", true, false).size() > 0, "%s: el titán sigue dentro" % kind)
		core.queue_free()
	print("Jaula: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
