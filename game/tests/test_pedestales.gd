extends SceneTree
## Pedestales de Nethergate (video B 0:35): disco de cuatro medallones de nudos con gemas y
## aro de tachones. Las demás runas (Capture Points, faro, vitrina) siguen con el anillo trenzado.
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
	var count: int = landscape.points.size()
	var rims := 0
	for index in count:
		if landscape.get_node_or_null("AroPedestal%d" % index) != null:
			rims += 1
	expect(rims == count, "Cada pedestal tiene su aro de tachones (%d de %d)" % [rims, count])
	var medallions := true
	for material in landscape.rune_materials:
		medallions = medallions and int(material.get_shader_parameter("style")) == 1
	expect(medallions and landscape.rune_materials.size() == count, "Los discos usan los cuatro medallones")
	landscape.show_rune(0, 1, 1.0)
	expect(landscape.rune_materials[0].get_shader_parameter("rune_color") == landscape.RUNE_COLORS[1], "Al capturar, el disco toma el color del equipo")
	var shader: Shader = load("res://assets/pg/rune_disc.gdshader")
	expect(shader.code.contains("uniform int style = 0;"), "Las demás runas siguen con el anillo trenzado por defecto")
	print("Pedestales: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
