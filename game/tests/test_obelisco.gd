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
	expect(built.get("main") != null and (built["main"] as Node3D).get_child_count() >= 8, "Siguen los cristales amarillos")
	expect(core.find_children("*", "MeshInstance3D", false, false).all(func(m): return not (m.mesh is TorusMesh)), "Sin el aro inclinado anterior")
	var cracked := P.rock_material(Color.BLACK, Color.GRAY, Color.WHITE, 0.0, 0.0, 1.0)
	expect(float(cracked.get_shader_parameter("cracks")) == 1.0, "La roca puede cuartearse")
	expect(P.ROCK.code.contains("uniform float cracks = 0.0;"), "Sin grietas por defecto en el resto de rocas")
	print("Obelisco: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
