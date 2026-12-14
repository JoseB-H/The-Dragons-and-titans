extends RefCounted
## Follaje de Nethergate (video B): matas que cuelgan del borde de los pedestales, copas de
## árbol sobre las paredes del cañón y matas redondas. Modelos de tools/art/build_follaje.py;
## los sombreadores de hojas se ponen aquí por material («Copa», «Hojas», «Corteza»).

const SCENES := {
	&"colgante": preload("res://assets/nethergate/mata_colgante.glb"),
	&"copa": preload("res://assets/nethergate/copa_arbol.glb"),
	&"redonda": preload("res://assets/nethergate/mata_redonda.glb"),
}
const CROWN := preload("res://assets/nethergate/follaje.gdshader")
const CARDS := preload("res://assets/nethergate/follaje_hojas.gdshader")
const LEAVES := preload("res://assets/nethergate/hojas.png")
const CLUSTER := preload("res://assets/nethergate/hojas_racimo.png")
const BARK := Color("2b2118")

static var _materials := {}


## Coloca una mata. `yaw` orienta su «fuera» (+Z del modelo): en la colgante, la cara del
## pilar por la que cae. `tint` aclara o amarillea las hojas (las copas del original van
## más hacia el lima).
static func place(parent: Node3D, kind: StringName, at: Vector3, yaw: float, size: float, tint := Color.WHITE, shadows := false) -> Node3D:
	var node: Node3D = SCENES[kind].instantiate()
	node.name = "Follaje_%s_%d" % [kind, parent.get_child_count()]
	node.position = at
	node.rotation.y = yaw
	node.scale = Vector3.ONE * size
	parent.add_child(node)
	var set := _material_set(tint)
	for found in node.find_children("*", "MeshInstance3D", true, false):
		var mesh_node := found as MeshInstance3D
		mesh_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for surface in mesh_node.mesh.get_surface_count():
			var source := mesh_node.mesh.surface_get_material(surface)
			var key := source.resource_name if source != null else "Copa"
			if set.has(key):
				mesh_node.set_surface_override_material(surface, set[key])
	return node


static func _material_set(tint: Color) -> Dictionary:
	var key := tint.to_html()
	if _materials.has(key):
		return _materials[key]
	var crown := ShaderMaterial.new()
	crown.shader = CROWN
	crown.set_shader_parameter("leaves", LEAVES)
	crown.set_shader_parameter("tint", tint)
	var cards := ShaderMaterial.new()
	cards.shader = CARDS
	cards.set_shader_parameter("cluster", CLUSTER)
	cards.set_shader_parameter("tint", tint)
	var bark := StandardMaterial3D.new()
	bark.albedo_color = BARK
	bark.roughness = 1.0
	var set := {"Copa": crown, "Hojas": cards, "Corteza": bark}
	_materials[key] = set
	return set
