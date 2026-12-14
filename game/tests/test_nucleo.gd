extends SceneTree
## Núcleo modelado de La Caldera y la Frontera de Ceniza: zócalo con garras y runas y gema
## tallada (tools/art/build_nucleo.py), con el color del equipo, que se apaga al caer.
var failures := 0
var checks := 0


func _initialize() -> void:
	run.call_deferred()


func expect(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr(label)


func looks_of(model: Node) -> Dictionary:
	var looks := {}
	for found in model.find_children("*", "MeshInstance3D", true, false):
		var mesh_node := found as MeshInstance3D
		for surface in mesh_node.mesh.get_surface_count():
			looks[mesh_node.mesh.surface_get_material(surface).resource_name] = mesh_node.get_surface_override_material(surface)
	return looks


func run() -> void:
	change_scene_to_file("res://scenes/siege_arena.tscn")
	await scene_changed
	for i in 3:
		await physics_frame
	var a = current_scene
	a.set_physics_process(false)
	for side in 2:
		var core: Node3D = [a.home_core, a.rival_core][side]
		var base := core.get_node_or_null("NucleoBase")
		expect(base != null, "Núcleo %d: zócalo modelado" % side)
		expect(core.gem_node != null and core.gem_node.name == "Gema", "Núcleo %d: la gema es el modelo tallado" % side)
		var looks := looks_of(base)
		var gem_looks := looks_of(core.gem_node)
		expect(looks.has("Marco") and looks.has("Runa"), "Núcleo %d: marco y runas" % side)
		var crystal: StandardMaterial3D = gem_looks.get("Cristal")
		expect(crystal != null and crystal.emission_enabled and crystal.emission.is_equal_approx(core.team_color), "Núcleo %d: la gema brilla con el color del equipo" % side)
		expect(looks.get("Runa") == crystal, "Núcleo %d: las runas brillan con la gema" % side)
	var rival: Node3D = a.rival_core
	var rival_crystal: StandardMaterial3D = looks_of(rival.gem_node).get("Cristal")
	rival.drop_shield()
	rival.take_damage(rival.current_health + 10, 0)
	await physics_frame
	expect(not rival.is_alive() and not rival_crystal.emission_enabled, "La gema y las runas se apagan al caer el núcleo")
	print("Núcleo: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
