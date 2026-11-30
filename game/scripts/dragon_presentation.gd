extends Node3D
## Modelos originales GLB: esqueleto y clips importados, aislados del actor físico.
const MODELS := {
	&"cobre": preload("res://assets/dragons/cobre.glb"),
	&"jade": preload("res://assets/dragons/jade.glb"),
	&"sentinela": preload("res://assets/dragons/sentinela.glb"),
}
var enabled := false
var bank_enabled := true
var actor: Node3D
var model: Node3D
var skeleton: Skeleton3D
var animation: AnimationPlayer
var kind: StringName
var breath: CPUParticles3D
var attack_time := 0.0
var hit_time := 0.0
var death_amount := 0.0
var last_health := 0
var previous_position := Vector3.ZERO
var active_clip: StringName
var materials: Array[StandardMaterial3D] = []
var motion: SkeletonModifier3D
var motion_phase := 0.0
var visual_yaw := 0.0
var turn_rate := 0.0
var _last_yaw := 0.0
var _attack_variant := 1.0
var _death_elapsed := 0.0
var _death_origin := Transform3D.IDENTITY
var _was_dead := false

func configure(owner_actor: Node3D, model_kind: StringName = &"") -> void:
	if enabled:
		return
	actor = owner_actor
	kind = model_kind if model_kind != &"" else actor.profile_id
	if not MODELS.has(kind):
		push_error("Modelo de dragón desconocido: " + str(kind))
		return
	enabled = true
	last_health = actor.current_health
	previous_position = actor.position
	model = MODELS[kind].instantiate()
	model.name = "Model"
	add_child(model)
	for node in model.find_children("*", "Skeleton3D", true, false):
		skeleton = node
	for node in model.find_children("*", "AnimationPlayer", true, false):
		animation = node
	motion = preload("res://scripts/dragon_motion_rig.gd").new()
	skeleton.add_child(motion)
	visual_yaw = global_rotation.y
	_last_yaw = visual_yaw
	motion_phase = float(actor.get_instance_id() % 17) * .37
	# Los recursos importados se comparten; efectos y edición local nunca los mutan.
	for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		for index in range(mesh.mesh.get_surface_count()):
			var source := mesh.get_active_material(index) as StandardMaterial3D
			if source != null:
				var local := source.duplicate() as StandardMaterial3D
				mesh.set_surface_override_material(index, local)
				materials.append(local)
	if animation != null:
		# Los Animation son compartidos de solo lectura; duplicar para fijar loop local.
		for library_name in animation.get_animation_library_list():
			var library := animation.get_animation_library(library_name).duplicate() as AnimationLibrary
			animation.remove_animation_library(library_name)
			animation.add_animation_library(library_name, library)
		for clip in animation.get_animation_list():
			var anim := animation.get_animation(clip).duplicate() as Animation
			anim.loop_mode = Animation.LOOP_LINEAR if clip == &"Flight" else Animation.LOOP_NONE
			animation.get_animation_library(&"").remove_animation(clip)
			animation.get_animation_library(&"").add_animation(clip, anim)
		_play(&"Flight")
	if kind == &"cobre":
		_setup_breath()
		actor.get_node("Weapon").fired.connect(breath.restart)
	actor.health_changed.connect(_on_health_changed)
	actor.get_node("Weapon").fired.connect(_on_attack)
	if actor.has_node("PowerWeapon"):
		actor.get_node("PowerWeapon").fired.connect(_on_attack)
	if actor.has_node("PulseAbility"):
		actor.get_node("PulseAbility").activated.connect(_on_attack)

func _on_attack() -> void:
	if not actor.is_alive():
		return
	_attack_variant = -_attack_variant
	attack_time = animation.get_animation(&"Attack").length
	if actor.is_alive():
		_play(&"Attack", true)

func _on_health_changed(current: int, _maximum: int) -> void:
	if current > 0 and last_health <= 0:
		_reset_motion()
	if current < last_health:
		hit_time = animation.get_animation(&"Hit").length
		if current > 0:
			_play(&"Hit", true)
	last_health = current

func _reset_motion() -> void:
	death_amount = 0.0
	_death_elapsed = 0.0
	_was_dead = false
	attack_time = 0.0
	hit_time = 0.0
	turn_rate = 0.0
	visual_yaw = global_rotation.y
	_last_yaw = visual_yaw
	model.transform = Transform3D.IDENTITY
	previous_position = actor.position
	motion.dead = false
	motion.attack = 0.0
	motion.hit = 0.0
	_play(&"Flight",true)

func _play(clip: StringName, restart := false) -> void:
	if animation == null or not animation.has_animation(clip):
		return
	if active_clip != clip or restart:
		animation.play(clip, 0.07)
		active_clip = clip

func _process(delta: float) -> void:
	if not enabled or not is_instance_valid(actor):
		return
	attack_time = maxf(0, attack_time - delta)
	hit_time = maxf(0, hit_time - delta)
	if not actor.is_alive():
		if not _was_dead:
			_death_origin = model.transform
			_was_dead = true
		_death_elapsed += delta
		death_amount = minf(1, death_amount + delta)
		motion.dead = true
		var fall := smoothstep(.05,1.9,_death_elapsed)
		model.position = _death_origin.origin + Vector3(0,-fall*.7,fall*.3)
		var tumble := Quaternion.from_euler(Vector3(-fall*.3,fall*.55,fall*1.05))
		model.quaternion = _death_origin.basis.get_rotation_quaternion()*tumble
		animation.speed_scale = 1.0
		_play(&"Death")
		return
	var yaw := global_rotation.y
	var angular_speed := clampf(wrapf(yaw-_last_yaw,-PI,PI)/maxf(delta,.0001),-7,7)
	_last_yaw = yaw
	turn_rate = lerpf(turn_rate,angular_speed,1.0-exp(-9.0*delta))
	visual_yaw = lerp_angle(visual_yaw,yaw,1.0-exp(-22.0*delta))
	# Suavizar la malla por el arco corto sin retrasar la dirección física del arma.
	model.rotation.y = wrapf(visual_yaw-yaw,-PI,PI)
	var speed_ratio := clampf(actor.velocity.length()/8.0,0,1)
	motion_phase += delta*(5.3+speed_ratio*1.5)
	var attack_length: float = animation.get_animation(&"Attack").length
	var recoil := sin(PI*clampf(1.0-attack_time/attack_length,0,1)) if attack_time > 0 else 0.0
	var hit_length: float = animation.get_animation(&"Hit").length
	var flinch := sin(TAU*clampf(1.0-hit_time/hit_length,0,1))*hit_time/hit_length if hit_time > 0 else 0.0
	model.position = Vector3(0,sin(motion_phase)*.065,recoil*.12)
	model.rotation.x = lerpf(model.rotation.x,-speed_ratio*.065+recoil*.10,1.0-exp(-8.0*delta))
	var roll := clampf(-turn_rate*.045 + actor.velocity.dot(global_basis.x)*.025,-.34,.34) if bank_enabled else 0.0
	model.rotation.z = lerpf(model.rotation.z,roll+flinch*.08,1.0-exp(-8.0*delta))
	motion.phase = motion_phase
	motion.speed_ratio = speed_ratio
	motion.turn = turn_rate
	motion.attack = recoil
	motion.hit = flinch
	motion.variant = _attack_variant
	var speed := actor.position.distance_to(previous_position) / maxf(delta, 0.0001)
	previous_position = actor.position
	if hit_time > 0:
		_play(&"Hit")
	elif attack_time > 0:
		_play(&"Attack")
	else:
		_play(&"Flight")
	motion.flying_clip = active_clip == &"Flight"
	animation.speed_scale = 1.0 + minf(speed / 24.0, 0.35) if active_clip == &"Flight" else 1.0

func _setup_breath() -> void:
	breath = CPUParticles3D.new()
	breath.emitting = false
	breath.one_shot = true
	breath.amount = 28
	breath.lifetime = 0.27
	breath.explosiveness = 0.67
	breath.local_coords = true
	breath.direction = Vector3.FORWARD
	breath.spread = 14.0
	breath.gravity = Vector3(0, 0.35, 0)
	breath.initial_velocity_min = 4.2
	breath.initial_velocity_max = 9.5
	breath.scale_amount_min = 0.09
	breath.scale_amount_max = 0.25
	var colors := Gradient.new()
	colors.colors = PackedColorArray([Color("#fff9a5"), Color("#ff8d17"), Color("#b6351600")])
	colors.offsets = PackedFloat32Array([0, 0.46, 1])
	breath.color_ramp = colors
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var ember := SphereMesh.new()
	ember.radial_segments = 6
	ember.rings = 3
	ember.material = material
	breath.mesh = ember
	breath.position = Vector3(0, 0.28, -1.78)
	model.add_child(breath)
