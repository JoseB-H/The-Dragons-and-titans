extends SceneTree
## Mesetas de Nethergate (video B 3:20): losas grises sueltas sobre tierra oscura y un portal
## grande con llamas que suben por el aro. Los portales sin llamas (otros mapas) no cambian.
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
	change_scene_to_file("res://scenes/nethergate.tscn")
	await scene_changed
	await process_frame
	var landscape: Node = current_scene.landscape
	var loose := 0
	for found in landscape.find_children("*", "MeshInstance3D", false, false):
		var material := (found as MeshInstance3D).material_override as ShaderMaterial
		if material != null and material.shader == P.COBBLE and float(material.get_shader_parameter("gaps")) > 0.2:
			loose += 1
	expect(loose == 2, "Las dos mesetas tienen losas sueltas sobre tierra (%d)" % loose)
	var flames := landscape.find_children("LlamasPortal", "CPUParticles3D", true, false)
	expect(flames.size() == 2, "Los dos portales tienen llamas (%d)" % flames.size())
	if flames.size() > 0:
		expect((flames[0] as CPUParticles3D).emitting, "Las llamas arden")
	var hoards := landscape.find_children("TesoroBase*", "Node3D", false, false)
	expect(hoards.size() == 2, "Cada base tiene su tesoro, como en el video B 0:05 (%d)" % hoards.size())
	var holder := Node3D.new()
	root.add_child(holder)
	var plain := P.portal(holder, Vector3.ZERO, 0.0)
	expect(plain.find_children("LlamasPortal", "", true, false).is_empty(), "Un portal normal no lleva llamas")
	print("Meseta de Nethergate: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
