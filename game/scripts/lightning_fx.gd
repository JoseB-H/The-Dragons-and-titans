extends RefCounted
## Rayo quebrado: núcleo blanco y halo aditivo del color dado, seis tramos y un destello en
## el punto de llegada; se desvanece en 0,22 s. Lo usan la torre de rayos del MOBA y la W de hielo en
## cadena de Sentinela. Dibujo propio.

const SEGMENTS := 6


static func bolt(parent: Node, from: Vector3, to: Vector3, tint: Color, group: StringName) -> Node3D:
	var bolt := Node3D.new()
	bolt.name = "Rayo"
	bolt.add_to_group(group)
	bolt.top_level = true
	parent.add_child(bolt)
	var core := StandardMaterial3D.new()
	core.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	core.albedo_color = Color(1, 1, 1, 1)
	core.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glow.albedo_color = Color(tint, 0.55)
	var points := [from]
	var side := (to - from).cross(Vector3.UP).normalized()
	for k in range(1, SEGMENTS):
		var t := float(k) / SEGMENTS
		points.append(from.lerp(to, t) + side * randf_range(-0.5, 0.5) + Vector3.UP * randf_range(-0.35, 0.35))
	points.append(to)
	for k in points.size() - 1:
		var a: Vector3 = points[k]
		var b: Vector3 = points[k + 1]
		var piece := MeshInstance3D.new()
		piece.mesh = piece_mesh(a.distance_to(b), 0.075)
		piece.material_override = core
		piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		bolt.add_child(piece)
		var halo := MeshInstance3D.new()
		halo.mesh = piece_mesh(a.distance_to(b), 0.24)
		halo.material_override = glow
		halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		piece.add_child(halo)
		piece.global_transform = Transform3D(Basis(Quaternion(Vector3.UP, (b - a).normalized())), (a + b) * 0.5)
	var flash := MeshInstance3D.new()
	var ball := SphereMesh.new()
	ball.radius = 0.45
	ball.height = 0.9
	flash.mesh = ball
	flash.material_override = glow
	bolt.add_child(flash)
	flash.global_position = to
	var tween := bolt.create_tween().set_parallel()
	tween.tween_property(core, "albedo_color:a", 0.0, 0.22)
	tween.tween_property(glow, "albedo_color:a", 0.0, 0.22)
	tween.chain().tween_callback(bolt.queue_free)
	return bolt


static func piece_mesh(length: float, radius: float) -> CylinderMesh:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = length
	mesh.radial_segments = 6
	mesh.rings = 1
	return mesh
