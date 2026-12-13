extends Node3D
## Aura de la guitarra (arma propia del proyecto, diseño del usuario; balance provisional):
## durante `duration` segundos rodea al dragón con un anillo de música que daña `dps`
## por segundo a cada hostil dentro de `radius`. Quien permanece dentro `stun_after`
## segundos seguidos queda aturdido `stun_time` segundos y su cuenta vuelve a cero.
## Hijo directo de CombatActor, como PulseAbility; ocupa la tecla E con la guitarra.

signal activated()
signal stunned_target(target: Node3D)

const COMBAT_ACTOR := preload("res://scripts/combat_actor.gd")
const ENERGY := preload("res://assets/pg/energy.gdshader")
const AURA_COLOR := Color(1.0, 0.45, 0.62)

@export var duration := 4.0
@export var radius := 3.5
@export var dps := 12.0
@export var stun_after := 1.5
@export var stun_time := 1.2
@export var cooldown := 14.0

var cooldown_remaining := 0.0
var active_remaining := 0.0
var _damage_owed := {}
var _exposure := {}
var _visual: Node3D
var _beat := 0.0


func is_active() -> bool:
	return active_remaining > 0.0


func try_activate() -> bool:
	if not is_inside_tree() or cooldown_remaining > 0.0 or is_active():
		return false
	var actor := get_parent() as COMBAT_ACTOR
	if actor == null or not actor.can_act() or actor.is_stunned():
		return false
	active_remaining = duration
	cooldown_remaining = cooldown
	_damage_owed.clear()
	_exposure.clear()
	_show_visual(true)
	activated.emit()
	return true


func _physics_process(delta: float) -> void:
	cooldown_remaining = maxf(cooldown_remaining - delta, 0.0)
	if not is_active():
		return
	var actor := get_parent() as COMBAT_ACTOR
	if actor == null or not actor.is_alive():
		_finish()
		return
	active_remaining = maxf(active_remaining - delta, 0.0)
	var origin := actor.global_position
	var inside := {}
	for candidate in get_tree().get_nodes_in_group("combat_actors"):
		if not is_instance_valid(candidate) or candidate == actor or candidate.is_queued_for_deletion():
			continue
		var target_faction: Variant = candidate.get("faction")
		if not target_faction is int or target_faction == actor.faction or not candidate.is_alive():
			continue
		var offset: Vector3 = candidate.global_position - origin
		if offset.x * offset.x + offset.z * offset.z > radius * radius:
			continue
		var id: int = candidate.get_instance_id()
		inside[id] = true
		_damage_owed[id] = _damage_owed.get(id, 0.0) + dps * delta
		var whole := floori(_damage_owed[id])
		if whole > 0:
			_damage_owed[id] -= whole
			candidate.take_damage(whole, actor.faction)
		if not is_instance_valid(candidate) or not candidate.is_alive():
			continue
		_exposure[id] = _exposure.get(id, 0.0) + delta
		if _exposure[id] >= stun_after and candidate.has_method("stun"):
			_exposure[id] = 0.0
			candidate.stun(stun_time)
			_mark_stunned(candidate)
			stunned_target.emit(candidate)
	# Salir del aura reinicia la cuenta de aturdimiento.
	for id in _exposure.keys():
		if not inside.has(id):
			_exposure.erase(id)
	if active_remaining <= 0.0:
		_finish()


func _process(delta: float) -> void:
	if _visual == null or not _visual.visible:
		return
	_beat += delta
	# Late a ~2 golpes por segundo, como un compás.
	var pulse := 1.0 + 0.05 * sin(_beat * TAU * 2.0)
	_visual.scale = Vector3(pulse, 1.0, pulse)
	_visual.rotation.y += delta * 0.8


func _finish() -> void:
	active_remaining = 0.0
	_damage_owed.clear()
	_exposure.clear()
	_show_visual(false)


func _show_visual(on: bool) -> void:
	if _visual == null:
		_visual = _build_visual()
		add_child(_visual)
	_visual.visible = on
	_beat = 0.0


func _build_visual() -> Node3D:
	var root := Node3D.new()
	root.name = "AuraVisual"
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = radius - 0.12
	torus.outer_radius = radius
	torus.rings = 48
	ring.mesh = torus
	var ring_material := StandardMaterial3D.new()
	ring_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ring_material.albedo_color = AURA_COLOR.lightened(0.3)
	ring_material.emission_enabled = true
	ring_material.emission = AURA_COLOR
	ring_material.emission_energy_multiplier = 2.5
	ring.material_override = ring_material
	ring.position.y = -0.2
	root.add_child(ring)
	var wall := MeshInstance3D.new()
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = radius
	cylinder.bottom_radius = radius
	cylinder.height = 1.4
	cylinder.cap_top = false
	cylinder.cap_bottom = false
	cylinder.radial_segments = 48
	wall.mesh = cylinder
	var wall_material := ShaderMaterial.new()
	wall_material.shader = ENERGY
	wall_material.set_shader_parameter("color", AURA_COLOR)
	wall_material.set_shader_parameter("intensity", 0.9)
	wall_material.set_shader_parameter("mode", 0)
	wall.material_override = wall_material
	wall.position.y = 0.4
	root.add_child(wall)
	# Notas que suben dentro del aura.
	var notes := CPUParticles3D.new()
	notes.amount = 26
	notes.lifetime = 1.2
	notes.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	notes.emission_ring_axis = Vector3.UP
	notes.emission_ring_radius = radius * 0.85
	notes.emission_ring_inner_radius = radius * 0.3
	notes.emission_ring_height = 0.1
	notes.direction = Vector3.UP
	notes.spread = 12.0
	notes.gravity = Vector3.ZERO
	notes.initial_velocity_min = 0.8
	notes.initial_velocity_max = 1.6
	notes.scale_amount_min = 0.6
	notes.scale_amount_max = 1.0
	var note_mesh := SphereMesh.new()
	note_mesh.radius = 0.09
	note_mesh.height = 0.18
	note_mesh.radial_segments = 6
	note_mesh.rings = 3
	var note_material := StandardMaterial3D.new()
	note_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	note_material.albedo_color = Color(1.0, 0.85, 0.95)
	note_mesh.material = note_material
	notes.mesh = note_mesh
	root.add_child(notes)
	return root


func _mark_stunned(target: Node3D) -> void:
	preload("res://scripts/sfx.gd").play_at(target, &"aturdido", -6.0)
	# Halo de notas girando sobre la cabeza del aturdido.
	var halo := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.32
	torus.outer_radius = 0.4
	halo.mesh = torus
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color(1.0, 0.9, 0.35)
	halo.material_override = material
	halo.name = "StunHalo"
	halo.position = Vector3.UP * 1.9
	target.add_child(halo)
	var spin := halo.create_tween()
	spin.tween_property(halo, "rotation:y", TAU * 2.0, stun_time)
	spin.tween_callback(halo.queue_free)
