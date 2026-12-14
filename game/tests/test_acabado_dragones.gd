extends SceneTree
## Acabado de las escamas (video B 4:30): contorno iluminado en piel y membrana, escamas más
## lustrosas y ojos que brillan, en los tres dragones, tanto en partida como en los menús.
const PRESENTATION := preload("res://scripts/dragon_presentation.gd")
const SHOWCASE := preload("res://scripts/dragon_showcase.gd")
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
	for kind in [&"cobre", &"jade", &"sentinela", &"onix"]:
		var model: Node3D = SHOWCASE.flying(kind)
		root.add_child(model)
		var looks := {}
		for found in model.find_children("*", "MeshInstance3D", true, false):
			var mesh_node := found as MeshInstance3D
			for index in mesh_node.mesh.get_surface_count():
				var material := mesh_node.get_active_material(index) as StandardMaterial3D
				if material != null:
					looks[material.resource_name] = material
		var skin: StandardMaterial3D = looks.get("Skin")
		var membrane: StandardMaterial3D = looks.get("Membrane")
		var eye: StandardMaterial3D = looks.get("Eye")
		expect(skin != null and skin.rim_enabled and skin.roughness < 0.5, "%s: escamas lustrosas con contorno iluminado" % kind)
		expect(membrane != null and membrane.rim_enabled, "%s: membrana con contorno iluminado" % kind)
		expect(eye != null and eye.emission_enabled, "%s: ojos que brillan" % kind)
		model.queue_free()
	PRESENTATION.polish(&"cobre")
	expect(PRESENTATION._polished.size() == 4, "El acabado se aplica una sola vez por modelo")
	print("Acabado de dragones: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
