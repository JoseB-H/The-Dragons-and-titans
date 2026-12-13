extends SceneTree
## Mire Bog: pantano con modelos propios, sin colisiones nuevas, y anciano con figura.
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
	change_scene_to_file("res://scenes/mire_bog.tscn")
	await scene_changed
	await process_frame
	var bog = current_scene
	var land: Node3D = bog.get_children().filter(func(n): return n.get_script() == preload("res://scripts/mire_landscape.gd"))[0]
	expect(not bog.get_node("Ground").visible and not bog.get_node("ArenaPresentation").visible, "Se ocultan el suelo gris y las ruinas del prototipo")
	expect(land.find_children("*", "CollisionObject3D", true, false).is_empty(), "El pantano no agrega obstáculos")
	var mud: StandardMaterial3D = land.get_node("Claro").material_override
	expect(mud.albedo_texture.resource_path == "res://assets/pantano/lodo_albedo.png", "Claro de barro horneado")
	var trees: Array = land.get_children().filter(func(n): return n.scene_file_path.begins_with("res://assets/pantano/arbol_pantano"))
	expect(trees.size() >= 12, "Corro de árboles retorcidos")
	var near: Array = trees.filter(func(t): return Vector2(t.position.x, t.position.z).length() < 15.0)
	expect(near.is_empty(), "Los árboles quedan lejos del claro y no tapan al jugador")
	var huts: Array = land.get_children().filter(func(n): return n.scene_file_path == "res://assets/pantano/choza.glb")
	expect(huts.size() == 1 and huts[0].position.distance_to(Vector3(bog.VILLAGE.x, 0, bog.VILLAGE.z)) < 4.0, "Choza junto a la aldea")
	expect(trees.all(func(t): return t.position.distance_to(huts[0].position) >= 7.0), "Ningún árbol tapa la choza")
	expect(bog.elder.has_node("Figura") and bog.elder.get_node("Figura").find_children("*", "MeshInstance3D", true, false).size() > 0, "El anciano tiene figura propia")
	bog.enemy.take_damage(1000, 1)
	bog.player.position = bog.GROVE + Vector3(1.5, 0, 0)
	for i in 3:
		await physics_frame
	bog.player.position = bog.VILLAGE
	for i in 20:
		await physics_frame
	expect(bog.rescued and absf(bog.elder.rotation.y) > 0.01, "Al escoltarlo, el anciano mira hacia el dragón")
	print("Mire Bog: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
