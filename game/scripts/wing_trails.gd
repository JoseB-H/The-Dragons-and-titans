extends MeshInstance3D
## Estelas en las puntas de las alas: dos cintas finas que siguen la punta de cada ala
## cuando el dragón vuela deprisa y se desvanecen al frenar. Dan sensación de velocidad y
## dejan ver el aleteo. Diseño propio; cintas de ImmediateMesh en espacio de mundo.

const POINTS := 16
## Por encima de esta velocidad (m/s) aparecen las estelas.
const MIN_SPEED := 4.5
## Longitud del hueso Tip (de la muñeca a la punta del ala) en build_dragon_v3.py.
const TIP_LENGTH := 0.82
const WIDTH := 0.14

var actor: Node3D
var tips: Array[Node3D] = []
var history: Array = [[], []]
var strength := 0.0
var tint := Color(0.9, 0.95, 1.0)
var _mesh := ImmediateMesh.new()


## Cuelga un punto en la punta de cada ala (huesos TipL y TipR) y prepara la cinta.
func setup(skeleton: Skeleton3D, owner_actor: Node3D, color: Color) -> void:
	actor = owner_actor
	tint = color
	name = "EstelaAlas"
	top_level = true
	mesh = _mesh
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.vertex_color_use_as_albedo = true
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material_override = material
	for side in ["L", "R"]:
		if skeleton.find_bone("Tip" + side) < 0:
			continue
		var attach := BoneAttachment3D.new()
		attach.name = "PuntaAla" + side
		attach.bone_name = "Tip" + side
		skeleton.add_child(attach)
		var tip := Node3D.new()
		tip.position = Vector3(0, TIP_LENGTH, 0)
		attach.add_child(tip)
		tips.append(tip)


func visible_trails() -> int:
	return _mesh.get_surface_count()


func _process(delta: float) -> void:
	if not is_instance_valid(actor) or not actor.is_inside_tree():
		return
	global_transform = Transform3D.IDENTITY
	var moving: bool = actor.is_alive() and Vector2(actor.velocity.x, actor.velocity.z).length() > MIN_SPEED
	strength = move_toward(strength, 1.0 if moving else 0.0, delta * 3.0)
	for i in tips.size():
		var points: Array = history[i]
		points.push_front(tips[i].global_position)
		if points.size() > POINTS:
			points.pop_back()
	_mesh.clear_surfaces()
	if strength <= 0.01:
		return
	var center: Vector3 = actor.global_position
	for i in tips.size():
		var points: Array = history[i]
		if points.size() < 3:
			continue
		_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for k in points.size():
			var point: Vector3 = points[k]
			var fade := 1.0 - float(k) / float(points.size() - 1)
			var span := point - center
			span.y = 0.0
			var side := span.normalized() * WIDTH * (0.3 + 0.7 * fade)
			var color := Color(tint, 0.6 * fade * fade * strength)
			_mesh.surface_set_color(color)
			_mesh.surface_add_vertex(point + side)
			_mesh.surface_set_color(color)
			_mesh.surface_add_vertex(point - side)
		_mesh.surface_end()
