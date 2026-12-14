extends SceneTree
## Keep Gate modelada (video B 2:20 y 6:25): muro de bloques facetados con pilares y una
## puerta de tablones con herrajes y la runa del equipo, que desaparece al caer la puerta.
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
	for core in [current_scene.home_core, current_scene.rival_core]:
		var wall := core.get_node_or_null("KeepMuro") as Node3D
		var door := core.get_node_or_null("PuertaKeep") as Node3D
		expect(wall != null and door != null, "%s: muro y puerta modelados" % core.name)
		if wall == null or door == null:
			continue
		var looks := {}
		for found in door.find_children("*", "MeshInstance3D", true, false):
			var mesh_node := found as MeshInstance3D
			for surface in mesh_node.mesh.get_surface_count():
				var source := mesh_node.mesh.surface_get_material(surface)
				if source != null:
					looks[source.resource_name] = mesh_node.get_surface_override_material(surface) != null
		expect(looks.get("Madera", false) and looks.get("Hierro", false), "%s: tablones de madera con herrajes" % core.name)
		expect(core.gem_node == door, "%s: la puerta es la pieza que cae" % core.name)
	var rival: Node3D = current_scene.rival_core
	rival.shatter()
	expect(not rival.get_node("PuertaKeep").visible and rival.get_node("KeepMuro").visible, "Al caer, desaparece la puerta y queda el muro")
	print("Keep Gate: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
