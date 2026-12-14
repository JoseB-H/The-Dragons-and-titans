extends RefCounted
## Subida de nivel: anillo dorado que se abre bajo el dragón con destellos que suben y, si
## es el jugador, aviso en la banda de anuncios del HUD. Dibujo propio; en el original el
## nivel se ve en el escudo del HUD (captura del usuario).

const GOLD := Color(1.0, 0.82, 0.3)
const TIME := 0.9


static func celebrate(arena: Node, dragon: Node3D, level: int) -> void:
	if not is_instance_valid(dragon) or not dragon.is_inside_tree():
		return
	var burst := Node3D.new()
	burst.name = "SubidaNivel"
	burst.add_to_group("level_up_fx")
	dragon.add_child(burst)
	burst.position = Vector3(0, -1.0, 0)
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glow.albedo_color = Color(GOLD, 0.95)
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 1.0
	torus.outer_radius = 1.22
	torus.rings = 40
	ring.mesh = torus
	ring.material_override = glow
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	burst.add_child(ring)
	var sparks := CPUParticles3D.new()
	sparks.amount = 48
	sparks.lifetime = 0.8
	sparks.one_shot = true
	sparks.explosiveness = 0.85
	sparks.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	sparks.emission_ring_axis = Vector3.UP
	sparks.emission_ring_radius = 1.3
	sparks.emission_ring_inner_radius = 0.6
	sparks.emission_ring_height = 0.05
	sparks.direction = Vector3.UP
	sparks.spread = 12.0
	sparks.gravity = Vector3.ZERO
	sparks.initial_velocity_min = 2.5
	sparks.initial_velocity_max = 4.0
	sparks.scale_amount_min = 0.05
	sparks.scale_amount_max = 0.11
	var dot := SphereMesh.new()
	dot.radius = 1.0
	dot.height = 2.0
	dot.radial_segments = 6
	dot.rings = 3
	dot.material = glow
	sparks.mesh = dot
	burst.add_child(sparks)
	sparks.emitting = true
	var tween := burst.create_tween().set_parallel()
	tween.tween_property(ring, "scale", Vector3.ONE * 2.6, TIME).from(Vector3.ONE * 0.4)
	tween.tween_property(glow, "albedo_color:a", 0.0, TIME)
	tween.chain().tween_callback(burst.queue_free)
	if dragon == arena.get("player"):
		var hud = arena.get("_tactical_hud")
		if hud != null and hud.has_method("announce"):
			hud.announce("¡Has subido a nivel %d!" % level, true)
		preload("res://scripts/sfx.gd").play_at(dragon, &"nivel", -8.0)
