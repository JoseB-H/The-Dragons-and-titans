extends SceneTree
## ARAM: los esbirros sueltan pociones con forma de matraz que flotan, giran y se recogen.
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
	change_scene_to_file("res://scenes/aram.tscn")
	await scene_changed
	var a = current_scene
	await process_frame
	a._spawn_wave()
	var rivals: Array = a.constructs.filter(func(c): return c.faction == 2)
	expect(not rivals.is_empty(), "Hay esbirros rivales")
	var minion: Node3D = rivals[0]
	minion.position = Vector3(-20, minion.position.y, 2)
	minion.take_damage(100000, 1)
	await physics_frame
	expect(a.potions.size() == 1, "El esbirro suelta una poción")
	var potion: Node3D = a.potions[0]
	expect(potion.name.begins_with("Pocion") and potion.get_node_or_null("Frasco") != null, "La poción es el frasco modelado")
	var looks := {}
	for found in potion.find_children("*", "MeshInstance3D", true, false):
		var mesh_node := found as MeshInstance3D
		for surface in mesh_node.mesh.get_surface_count():
			looks[mesh_node.mesh.surface_get_material(surface).resource_name] = mesh_node.get_surface_override_material(surface)
	expect(looks.has("Vidrio") and looks.has("Liquido") and looks.has("Corcho") and looks.has("Cordel"), "El frasco tiene vidrio, líquido, corcho y cordel")
	var liquid: StandardMaterial3D = looks.get("Liquido")
	expect(liquid != null and liquid.emission_enabled, "El líquido brilla con su color")
	var glass: StandardMaterial3D = looks.get("Vidrio")
	expect(glass != null and glass.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA, "El vidrio es transparente")
	expect(potion.find_children("*", "OmniLight3D", true, false).size() == 1, "La poción brilla")
	var y0 := potion.position.y
	var r0 := potion.rotation.y
	for i in 20:
		await physics_frame
	expect(not is_equal_approx(potion.rotation.y, r0), "La poción gira")
	expect(absf(potion.position.y - y0) > 0.001, "La poción flota")
	var dragon: Node3D = a.teams[0][1]
	dragon.current_health = dragon.max_health - 50
	var is_mana: bool = potion.get_meta("mana")
	if is_mana:
		a.player.mana = 10
		dragon = a.player
	dragon.position = Vector3(potion.position.x + 1.0, 1.5, potion.position.z)
	await physics_frame
	await physics_frame
	expect(a.potions.is_empty(), "Un dragón aliado encima la recoge (aunque vuele a 1,5 m)")
	if is_mana:
		expect(a.player.mana >= 45, "La poción azul da maná")
	else:
		expect(dragon.current_health >= dragon.max_health - 20, "La poción verde cura")
	print("Pociones: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)

