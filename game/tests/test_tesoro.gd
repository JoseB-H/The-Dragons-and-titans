extends SceneTree
## Tesoro modelado (video A 5:05-5:20): borde de bloques, cuatro colmillos de cristal con
## haces cian hacia fuera, estanque de oro y monedas alrededor, en todos los mapas que lo usan.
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
	var hoard := P.hoard(holder, Vector3(3, 0, -2), 0.5)
	var model := hoard.get_node_or_null("TesoroModelo") as Node3D
	expect(model != null, "El tesoro lleva el modelo de Blender")
	var names := {}
	var overridden := true
	if model != null:
		for found in model.find_children("*", "MeshInstance3D", true, false):
			var mesh_node := found as MeshInstance3D
			for surface in mesh_node.mesh.get_surface_count():
				names[mesh_node.mesh.surface_get_material(surface).resource_name] = true
				overridden = overridden and mesh_node.get_surface_override_material(surface) != null
	expect(names.has("Borde") and names.has("Cristal") and names.has("Moneda"), "Borde, colmillos y monedas (%s)" % [names.keys()])
	expect(overridden, "Cada parte lleva el material del juego")
	var beams := 0
	var outward := true
	for child in hoard.get_children():
		if child is MeshInstance3D and child.mesh is CylinderMesh and (child.mesh as CylinderMesh).height > 5.0:
			beams += 1
			var axis: Vector3 = child.basis.y.normalized()
			var flat := Vector3(child.position.x, 0, child.position.z)
			outward = outward and axis.y > 0.8 and axis.dot(flat.normalized()) > 0.2
	expect(beams == 4, "Cuatro haces de luz (%d)" % beams)
	expect(outward, "Los haces suben y se abren hacia fuera")
	expect(hoard.position.is_equal_approx(Vector3(3, 0.5, -2)), "El tesoro se coloca a la altura de la plaza")
	print("Tesoro: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
