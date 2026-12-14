extends SceneTree
## Base enemiga de Proving Grounds (video A 10:25): río de lava con placas de costra por el
## centro, orillas de basalto y explanadas de losas oscuras a los lados.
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
	change_scene_to_file("res://scenes/proving_grounds.tscn")
	await scene_changed
	await process_frame
	var river := current_scene.find_child("RioLava", true, false) as MeshInstance3D
	expect(river != null, "Hay un río de lava")
	if river != null:
		var size: Vector2 = (river.mesh as PlaneMesh).size
		expect(size.y < 20.0, "El río no cubre toda la meseta (ancho %.1f m)" % size.y)
		expect(float((river.material_override as ShaderMaterial).get_shader_parameter("plates")) == 1.0, "La lava lleva placas de costra")
	var sides: Array = current_scene.find_children("ExplanadaBasalto*", "MeshInstance3D", true, false)
	expect(sides.size() == 2, "Explanadas de losas a ambos lados (%d)" % sides.size())
	for side: MeshInstance3D in sides:
		var material := side.material_override as ShaderMaterial
		expect(float(material.get_shader_parameter("setts")) == 1.0 and float(material.get_shader_parameter("gaps")) > 0.0, "%s: losas oscuras sueltas" % side.name)
	var cage: Node3D = current_scene.cage
	expect(absf(cage.global_position.z) < 9.0, "La jaula enemiga queda sobre el río")
	print("Río de lava: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
