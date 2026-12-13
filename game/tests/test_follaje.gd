extends SceneTree
## Follaje de Nethergate: matas colgantes en cada pedestal, copas sobre las paredes del
## cañón, sombreadores de hojas puestos y nada por encima del plano de vuelo dentro del mapa.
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
	var counts := {}
	var shaded := true
	var highest := -INF
	for node in landscape.get_children():
		if not node.name.begins_with("Follaje_"):
			continue
		var kind: String = node.name.split("_")[1]
		counts[kind] = counts.get(kind, 0) + 1
		for found in node.find_children("*", "MeshInstance3D", true, false):
			var mesh_node := found as MeshInstance3D
			for surface in mesh_node.mesh.get_surface_count():
				var material := mesh_node.get_surface_override_material(surface)
				if material == null:
					shaded = false
			var box: AABB = mesh_node.global_transform * mesh_node.mesh.get_aabb()
			# Área de juego de Nethergate: |x| ≤ 47 y |z| ≤ 27 (frontier.gd).
			if absf(mesh_node.global_position.z) < 26.0 and absf(mesh_node.global_position.x) < 47.0:
				highest = maxf(highest, box.end.y)
	var pedestals: int = landscape.points.size()
	expect(counts.get("colgante", 0) >= pedestals * 2 + 8, "Dos matas colgantes por pedestal y una por manto de pared (%s)" % counts)
	expect(counts.get("copa", 0) >= 8, "Copas de árbol sobre las paredes del cañón (%s)" % counts)
	expect(counts.get("redonda", 0) >= pedestals + 15, "Matas redondas en pedestales, pilares sueltos y mantos de las paredes (%s)" % counts)
	expect(counts.get("colgante", 0) >= pedestals * 2, "Matas colgantes en pedestales y paredes (%s)" % counts)
	expect(shaded, "Todas las superficies llevan el sombreador de hojas o de corteza")
	expect(highest < 1.3, "Dentro del mapa el follaje queda por debajo del vuelo (máximo %.2f m)" % highest)
	print("Follaje: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
