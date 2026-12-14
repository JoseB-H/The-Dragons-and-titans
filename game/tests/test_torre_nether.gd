extends SceneTree
## Torres de Nethergate (video B 0:05): dado de piedra oscura con gemas del equipo y un
## cristal oscuro en rombo encima, que se oculta cuando cae la torre.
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
	for tower in [current_scene.home_tower, current_scene.rival_tower]:
		var plinth := tower.get_node_or_null("TorreNetherBase") as Node3D
		var crystal := tower.get_node_or_null("CristalTorre") as Node3D
		expect(plinth != null and crystal != null, "%s: dado y cristal modelados" % tower.name)
		if plinth == null or crystal == null:
			continue
		var gems := false
		for found in plinth.find_children("*", "MeshInstance3D", true, false):
			var mesh_node := found as MeshInstance3D
			for surface in mesh_node.mesh.get_surface_count():
				if mesh_node.mesh.surface_get_material(surface).resource_name == "Gema":
					var applied := mesh_node.get_surface_override_material(surface) as StandardMaterial3D
					gems = applied != null and applied.emission_enabled
		expect(gems, "%s: gemas que brillan con el color del equipo" % tower.name)
	var rival: Node3D = current_scene.rival_tower
	rival.take_damage(100000, 1)
	await process_frame
	expect(not rival.get_node("CristalTorre").visible, "Al caer la torre se apaga su cristal")
	print("Torre de Nethergate: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
