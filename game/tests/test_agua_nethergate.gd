extends SceneTree
## Agua y bruma de Nethergate (video B): agua gris azulada con destellos y una bruma que
## aclara el fondo del cañón en vez de hundirlo en negro. El resto de mapas no cambia.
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
	var water := current_scene.landscape.get_node_or_null("AguaCanon") as MeshInstance3D
	expect(water != null, "El cañón tiene su agua")
	if water != null:
		var material := water.material_override as ShaderMaterial
		expect(float(material.get_shader_parameter("glints")) > 1.0, "El agua lleva destellos")
		var shallow: Color = material.get_shader_parameter("shallow")
		expect(shallow.get_luminance() > 0.2, "El agua es gris azulada, no negra")
	var env: Environment = current_scene.find_children("*", "WorldEnvironment", true, false)[0].environment
	expect(env.fog_enabled and env.fog_light_color.get_luminance() > 0.12, "La bruma aclara el fondo del cañón")
	# El agua de otros mapas no lleva destellos (parámetro por defecto 0).
	var shader: Shader = load("res://assets/pg/water.gdshader")
	expect(shader.code.contains("uniform float glints = 0.0;"), "Los destellos vienen apagados por defecto")
	print("Agua de Nethergate: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
