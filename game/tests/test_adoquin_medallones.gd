extends SceneTree
## Medallones y canales de la plaza (video A 5:20): adoquín menudo y gris en anillos, con
## abombado simulado, y agua azul media con ondas pequeñas. El adoquín de las calles y de la
## arena no cambia (setts vale 0 por defecto).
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
	var holder := Node3D.new()
	root.add_child(holder)
	var medallion := P.medallion(holder, Vector3(4, 0, 2), 3.3, 0.5)
	var floor_material: ShaderMaterial = null
	for child in medallion.get_children():
		var material := (child as MeshInstance3D).material_override as ShaderMaterial
		if material != null and material.shader == P.COBBLE:
			floor_material = material
	expect(floor_material != null, "El medallón tiene suelo de adoquín")
	if floor_material != null:
		expect(float(floor_material.get_shader_parameter("setts")) == 1.0, "Adoquín menudo de cantos redondeados")
		expect(float(floor_material.get_shader_parameter("dome")) > 0.0, "Abombado simulado")
		expect(is_equal_approx(float(floor_material.get_shader_parameter("disc_radius")), 3.3), "El abombado usa el radio del medallón")
		var stone: Color = floor_material.get_shader_parameter("stone_b")
		expect(absf(stone.r - stone.b) < 0.08, "Piedra gris, no parda")
	expect(P.COBBLE.code.contains("uniform float setts = 0.0;"), "Las calles y la arena conservan su adoquín")
	var water: Shader = load("res://assets/pg/water.gdshader")
	expect(water.code.contains("uniform float ripples = 1.0;"), "El agua lleva ondas pequeñas por defecto")
	print("Adoquín de medallones: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
