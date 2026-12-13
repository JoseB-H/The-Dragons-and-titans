extends SceneTree
## Arena de vuelo y Santuario: isla de adoquín del kit, sin colisiones nuevas, y balizas
## con runa que se ilumina y haz al capturarlas.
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
	change_scene_to_file("res://scenes/arena.tscn")
	await scene_changed
	await process_frame
	var arena = current_scene
	var art: Node3D = arena.get_node("ArenaPresentation")
	expect(not arena.get_node("Ground").visible, "El suelo gris del prototipo se oculta")
	expect(art.find_children("*", "CollisionObject3D", true, false).is_empty(), "La decoración no agrega obstáculos")
	var plaza: MeshInstance3D = art.get_node("Plaza")
	var floor_material: StandardMaterial3D = plaza.material_override
	expect(floor_material.albedo_texture.resource_path == "res://assets/pg/cobble_albedo.png" and floor_material.normal_enabled, "Plaza de adoquín horneado con relieve")
	var shaders: Array = art.find_children("*", "MeshInstance3D", true, false).filter(func(m): return m.material_override is ShaderMaterial).map(func(m): return m.material_override.shader.resource_path)
	expect(shaders.has("res://assets/pg/rock.gdshader") and shaders.has("res://assets/pg/stone.gdshader"), "Roca e isla con los shaders del kit")
	var world: WorldEnvironment = arena.get_node("WorldEnvironment")
	expect(world.environment.tonemap_mode == Environment.TONE_MAPPER_FILMIC and world.environment.fog_enabled, "Entorno del kit aplicado")
	expect(arena.get_node("Controls/Panel/Margin/Label").is_visible_in_tree(), "El panel de estado sigue visible")
	change_scene_to_file("res://scenes/beacon_arena.tscn")
	await scene_changed
	await process_frame
	var beacon_scene = current_scene
	var west: Node3D = beacon_scene.beacons[0]
	expect(west.has_node("Runa") and west.has_node("Haz"), "La baliza tiene runa y haz")
	expect(not west.get_node("Haz").visible, "Sin capturar, el haz está apagado")
	var rune: ShaderMaterial = west.get_node("Runa").material_override
	var dim: float = rune.get_shader_parameter("lit")
	for i in 130:
		west.update_capture(west.global_position, 1.0 / 60.0)
	expect(west.captured and west.get_node("Haz").visible, "Capturada, se enciende el haz")
	expect(rune.get_shader_parameter("lit") > dim and rune != beacon_scene.beacons[1].get_node("Runa").material_override, "La runa se ilumina y cada baliza tiene la suya")
	print("Arena isla: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
