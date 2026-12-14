extends SceneTree
## Obelisco del video A (7:25): corona de losas oscuras que se abren alrededor de los
## cristales amarillos, y roca cuarteada en la base y en los peñascos.
const P := preload("res://scripts/pg_props.gd")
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
	var core := Node3D.new()
	root.add_child(core)
	var built: Dictionary = P.skin(core, "obelisk", Color.WHITE)
	var slabs := core.get_node_or_null("ObeliscoLosas") as Node3D
	expect(slabs != null, "El obelisco tiene su corona de losas")
	if slabs != null:
		var ready := true
		for found in slabs.find_children("*", "MeshInstance3D", true, false):
			ready = ready and (found as MeshInstance3D).get_surface_override_material(0) is ShaderMaterial
		expect(ready, "Las losas son de roca")
	var main := built.get("main") as Node3D
	var lit := false
	if main != null:
		for found in main.find_children("*", "MeshInstance3D", true, false):
			var look := (found as MeshInstance3D).get_surface_override_material(0) as StandardMaterial3D
			lit = lit or (look != null and look.emission_enabled and look.albedo_color.r > look.albedo_color.b)
	expect(main != null and main.name == "ObeliscoCristales" and lit, "Siguen los cristales amarillos, ahora modelados (PR #100)")
	var stairs := core.get_node_or_null("ObeliscoEscalera") as Node3D
	expect(stairs != null and stairs.find_children("*", "MeshInstance3D", true, false).size() == 1, "La escalera en espiral es un solo modelo")
	expect(core.find_children("*", "MeshInstance3D", false, false).size() <= 3, "Sin las veinte cajas ni los nueve cilindros sueltos")
	# Santuario modelado: corona de cuernos, vetas al rojo y corazón.
	var holy := Node3D.new()
	root.add_child(holy)
	var shrine: Dictionary = P.skin(holy, "shrine", Color.RED)
	var model := holy.get_node_or_null("SantuarioModelo") as Node3D
	var veins := false
	if model != null:
		for found in model.find_children("*", "MeshInstance3D", true, false):
			var mesh_node := found as MeshInstance3D
			for surface in mesh_node.mesh.get_surface_count():
				var look := mesh_node.get_surface_override_material(surface) as StandardMaterial3D
				veins = veins or (look != null and look in shrine["lights"])
	expect(model != null and veins, "El santuario es un modelo con vetas que se apagan al caer")
	expect(shrine.get("main") != null and holy.find_children("*", "MeshInstance3D", false, false).size() <= 3, "Solo el corazón y la roca quedan como primitivas")
	expect(core.find_children("*", "MeshInstance3D", false, false).all(func(m): return not (m.mesh is TorusMesh)), "Sin el aro inclinado anterior")
	var cracked := P.rock_material(Color.BLACK, Color.GRAY, Color.WHITE, 0.0, 0.0, 1.0)
	expect(float(cracked.get_shader_parameter("cracks")) == 1.0, "La roca puede cuartearse")
	expect(P.ROCK.code.contains("uniform float cracks = 0.0;"), "Sin grietas por defecto en el resto de rocas")
	print("Obelisco: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
