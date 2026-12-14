extends Node3D
## Anillo propio sin lógica de daño. El pulso ya se resolvió al activarse.

@export_range(0.01, 30.0, 0.01, "or_greater") var radius: float = 4.0
@export_range(0.01, 10.0, 0.01, "or_greater") var lifetime: float = 0.5

var _remaining_lifetime: float = 0.0
var tint := Color.WHITE


func _ready() -> void:
	if not is_finite(radius) or radius <= 0.0 or not is_finite(lifetime) or lifetime <= 0.0:
		queue_free()
		return
	var torus := $Visual.mesh.duplicate() as TorusMesh
	torus.inner_radius = maxf(radius - 0.10, radius * 0.9)
	torus.outer_radius = radius
	$Visual.mesh = torus
	if tint != Color.WHITE:
		var material := StandardMaterial3D.new()
		material.albedo_color = tint
		material.emission_enabled = true
		material.emission = tint
		material.emission_energy_multiplier = 2.0
		$Visual.material_override = material
		_add_spikes()
	_remaining_lifetime = lifetime


func _physics_process(delta: float) -> void:
	_remaining_lifetime = maxf(_remaining_lifetime - delta, 0.0)
	if _remaining_lifetime <= 0.0:
		queue_free()


## Púas de luz que salen del anillo (estallido de la R del arma; dibujo propio).
func _add_spikes() -> void:
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	glow.albedo_color = tint
	for k in 12:
		var spike := MeshInstance3D.new()
		var mesh := PrismMesh.new()
		mesh.size = Vector3(0.35, radius * 0.55, 0.08)
		spike.mesh = mesh
		spike.material_override = glow
		spike.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var angle := TAU * k / 12.0
		var outward := Vector3(cos(angle), 0.0, sin(angle))
		spike.position = outward * radius * 0.72
		# La punta del prisma (eje Y) mira hacia fuera, tumbada sobre el plano.
		spike.basis = Basis(Quaternion(Vector3.UP, outward))
		add_child(spike)
