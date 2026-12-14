extends Node3D
## Modelos originales GLB: esqueleto y clips importados, aislados del actor físico.
const MODELS := {
	&"cobre": preload("res://assets/dragons/cobre.glb"),
	&"jade": preload("res://assets/dragons/jade.glb"),
	&"sentinela": preload("res://assets/dragons/sentinela.glb"),
	&"onix": preload("res://assets/dragons/onix.glb"),
	# Dragón serpiente sin alas (tools/art/build_serpiente.py); por ahora solo de los bots.
	&"tifon": preload("res://assets/dragons/tifon.glb"),
	# Dragón koi con aletas por alas (tools/art/build_koi.py).
	&"carpa": preload("res://assets/dragons/carpa.glb"),
}
const SFX := preload("res://scripts/sfx.gd")
const RIDER := preload("res://assets/riders/jinete.glb")
const GUITAR := preload("res://assets/weapons/guitarra.glb")
## Armas con modelo propio que la jinete lleva a la espalda (origen = empuñadura).
const WEAPON_MODELS := {
	&"guitarra": GUITAR,
	&"martillo": preload("res://assets/weapons/martillo.glb"),
	&"ascua": preload("res://assets/weapons/ascua.glb"),
	&"tridente": preload("res://assets/weapons/tridente.glb"),
}
## Punto de la silla en el espacio del modelo, medido sobre el lomo de cada dragón.
## Dragones v3: Cobre y Jade comparten cuerpo, así que la silla está en el mismo sitio.
const SADDLES := {&"cobre": Vector3(0, 0.535, -0.30), &"jade": Vector3(0, 0.535, -0.30), &"sentinela": Vector3(0, 0.535, -0.30), &"onix": Vector3(0, 0.535, -0.30), &"tifon": Vector3(0, 0.535, -0.30), &"carpa": Vector3(0, 0.535, -0.30)}
var enabled := false
var trails: MeshInstance3D
var rider: Node3D
var guitar: Node3D
var playing_guitar := false
var _guitar_tween: Tween
var _beat := 0.0
var _rider_rest := Vector3.ZERO
## Colgada en diagonal a la espalda: cuerpo abajo (+Z del modelo) y mástil sobre el hombro.
const GUITAR_SLUNG := Transform3D(Basis(Vector3(0.660268, 0.451714, 0.0), Vector3(0.0, 0.0, 0.8), Vector3(0.451714, -0.660268, 0.0)), Vector3(0.02, 0.6, 0.22))
var guitar_slung := Transform3D(
	(Basis(Vector3.BACK, 0.6) * Basis(Vector3.RIGHT, PI * 0.5)).scaled(Vector3.ONE * 0.8), Vector3(0.02, 0.6, 0.22))
## Al frente, cruzada sobre el regazo: cuerpo a la derecha, mástil a la izquierda
## inclinado hacia arriba y cuerdas hacia delante.
var guitar_playing := Transform3D(
	(Basis(Vector3.BACK, -0.45) * Basis(Vector3(0, -1, 0), Vector3(0, 0, -1), Vector3(1, 0, 0))).scaled(Vector3.ONE * 0.8),
	Vector3(0.08, 0.42, -0.24))
var bank_enabled := false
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
static var _polished := {}

func configure(owner_actor: Node3D, model_kind: StringName = &"") -> void:
	if enabled:
		return
	actor = owner_actor
	kind = model_kind if model_kind != &"" else actor.profile_id
	if not MODELS.has(kind):
		push_error("Modelo de dragón desconocido: " + str(kind))
		return
	enabled = true
	polish(kind)
	last_health = actor.current_health
	previous_position = actor.position
	model = MODELS[kind].instantiate()
	model.name = "Model"
	add_child(model)
	for node in model.find_children("*", "Skeleton3D", true, false):
		skeleton = node
	for node in model.find_children("*", "AnimationPlayer", true, false):
		animation = node
	_mount_rider()
	# Estelas en las puntas de las alas cuando vuela deprisa.
	if skeleton != null and actor.get("velocity") != null:
		trails = preload("res://scripts/wing_trails.gd").new()
		add_child(trails)
		trails.setup(skeleton, actor, Color(0.9, 0.95, 1.0))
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

## Acabado propio de las escamas, como el brillo de los dragones del video B (4:30): contorno
## iluminado en la piel y en la membrana, escamas algo más lustrosas, cuernos y garras
## pulidos y ojos que brillan. Se aplica una sola vez a los materiales importados de cada
## modelo (los comparten todas sus copias).
static func polish(model_kind: StringName) -> void:
	if _polished.has(model_kind) or not MODELS.has(model_kind):
		return
	_polished[model_kind] = true
	var probe: Node3D = MODELS[model_kind].instantiate()
	for found in probe.find_children("*", "MeshInstance3D", true, false):
		var mesh_node := found as MeshInstance3D
		for index in mesh_node.mesh.get_surface_count():
			var material := mesh_node.mesh.surface_get_material(index) as StandardMaterial3D
			if material != null:
				_finish(material)
	probe.free()


static func _finish(material: StandardMaterial3D) -> void:
	match material.resource_name:
		"Skin", "Ventral":
			material.rim_enabled = true
			material.rim = 0.5
			material.rim_tint = 0.4
			material.roughness = 0.42
		"Membrane":
			material.rim_enabled = true
			material.rim = 0.7
			material.rim_tint = 0.85
		"Horn", "Claw", "Tooth":
			material.roughness = minf(material.roughness, 0.28)
		"Eye":
			material.emission_enabled = true
			material.emission = material.albedo_color
			material.emission_energy_multiplier = 1.6


func _on_attack() -> void:
	attack_time = animation.get_animation(&"Attack").length
	if actor.is_alive():
		_play(&"Attack", true)

func _on_health_changed(current: int, _maximum: int) -> void:
	if current < last_health:
		SFX.play_at(actor, &"impacto", -8.0)
		hit_time = animation.get_animation(&"Hit").length
		if current > 0:
			_play(&"Hit", true)
	last_health = current

func _play(clip: StringName, restart := false) -> void:
	if animation == null or not animation.has_animation(clip):
		return
	if active_clip != clip or restart:
		animation.play(clip, 0.07)
		active_clip = clip

func _process(delta: float) -> void:
	if not enabled or not is_instance_valid(actor):
		return
	if playing_guitar:
		_animate_guitar(delta)
	attack_time = maxf(0, attack_time - delta)
	hit_time = maxf(0, hit_time - delta)
	if not actor.is_alive():
		death_amount = minf(1, death_amount + delta)
		animation.speed_scale = 1.0
		_play(&"Death")
		return
	if bank_enabled:
		var lateral_speed: float = actor.velocity.dot(global_basis.x)
		var roll := clampf(lateral_speed * 0.042, -0.32, 0.32)
		model.rotation.z = lerpf(model.rotation.z, roll, 1.0 - exp(-8.0 * delta))
	var speed := actor.position.distance_to(previous_position) / maxf(delta, 0.0001)
	previous_position = actor.position
	if hit_time > 0:
		_play(&"Hit")
	elif attack_time > 0:
		_play(&"Attack")
	else:
		_play(&"Flight")
	animation.speed_scale = 1.0 + minf(speed / 24.0, 0.35) if active_clip == &"Flight" else 1.0
	_animate_rider(delta, speed)


## La jinete no tiene huesos: se mueve por código encima de la silla. Se inclina hacia
## el giro y hacia delante con la velocidad, rebota con un leve retraso respecto al
## aleteo y da un respingo al recibir un golpe. No actúa mientras toca la guitarra.
func _animate_rider(delta: float, speed: float) -> void:
	if rider == null or not is_instance_valid(rider) or playing_guitar:
		return
	var lean_turn := clampf(model.rotation.z * 0.7, -0.22, 0.22)
	var lean_forward := -minf(speed / 24.0, 1.0) * 0.16
	if hit_time > 0:
		lean_forward += 0.22 * hit_time / maxf(hit_time, 0.35)
	var phase := 0.0
	if active_clip == &"Flight" and animation.current_animation_length > 0:
		phase = animation.current_animation_position / animation.current_animation_length * TAU
	var weight := 1.0 - exp(-10.0 * delta)
	rider.rotation.z = lerpf(rider.rotation.z, lean_turn, weight)
	rider.rotation.x = lerpf(rider.rotation.x, lean_forward, weight)
	rider.position = _rider_rest + Vector3.UP * 0.018 * sin(phase - 0.9)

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


## La jinete va sujeta al hueso Spine para seguir el aleteo; la guitarra, a su espalda.
## Monta a la jinete (y, si se pide, la guitarra colgada) sobre el hueso Spine de un
## modelo de dragón. La usan la partida y la galería. Devuelve {rider, guitar} o {}.
## Sienta a la jinete en Cobre o Jade y le cuelga el arma `weapon_id` si tiene modelo.
## Devuelve {rider, weapon, guitar}; guitar solo con la Guitarra (la toca en el aura).
static func mount_rider_on(dragon_model: Node3D, dragon_kind: StringName, weapon_id: StringName = &"") -> Dictionary:
	if not SADDLES.has(dragon_kind):
		return {}
	var skeletons := dragon_model.find_children("*", "Skeleton3D", true, false)
	if skeletons.is_empty():
		return {}
	var skel: Skeleton3D = skeletons[0]
	var bone := skel.find_bone("Spine")
	if bone < 0:
		return {}
	var skeleton_in_model := Transform3D()
	var node: Node = skel
	while node != dragon_model and node != null:
		skeleton_in_model = (node as Node3D).transform * skeleton_in_model
		node = node.get_parent()
	var saddle: Vector3 = skeleton_in_model.affine_inverse() * SADDLES[dragon_kind]
	var mount := BoneAttachment3D.new()
	mount.name = "RiderMount"
	mount.bone_name = "Spine"
	skel.add_child(mount)
	var seated: Node3D = RIDER.instantiate()
	seated.name = "Rider"
	seated.transform = skel.get_bone_global_rest(bone).affine_inverse() * Transform3D(Basis(), saddle)
	mount.add_child(seated)
	var strung: Node3D = null
	if WEAPON_MODELS.has(weapon_id):
		strung = WEAPON_MODELS[weapon_id].instantiate()
		strung.name = "Guitar" if weapon_id == &"guitarra" else "Weapon"
		strung.transform = GUITAR_SLUNG
		seated.add_child(strung)
	return {"rider": seated, "weapon": strung, "guitar": strung if weapon_id == &"guitarra" else null}


func _mount_rider() -> void:
	var weapon_id: Variant = actor.get("equipment_id")
	var mounted := mount_rider_on(model, kind, weapon_id if weapon_id is StringName else &"")
	if mounted.is_empty():
		return
	# Con el arma a la espalda de la jinete sobra el marcador genérico del arma.
	var marker := get_node_or_null("EquipmentMarker") as Node3D
	if marker != null and mounted.weapon != null:
		marker.visible = false
	rider = mounted.rider
	_rider_rest = rider.position
	if mounted.guitar != null:
		guitar = mounted.guitar
		var aura: Node = actor.get_node_or_null("GuitarAura")
		if aura != null:
			aura.activated.connect(_play_guitar)
			aura.activated.connect(func(): SFX.play_at(actor, &"aura_guitarra", -2.0, true))


## Al activar el aura, la jinete pasa la guitarra al frente y toca al compás;
## al terminar, la cuelga de nuevo. Animación procedimental: el modelo no tiene huesos.
func _play_guitar() -> void:
	if guitar == null or not is_instance_valid(guitar):
		return
	if _guitar_tween != null and _guitar_tween.is_valid():
		_guitar_tween.kill()
	_guitar_tween = create_tween()
	_guitar_tween.tween_property(guitar, "transform", guitar_playing, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	playing_guitar = true
	_beat = 0.0


func _stow_guitar() -> void:
	playing_guitar = false
	rider.position = _rider_rest
	rider.rotation = Vector3.ZERO
	if _guitar_tween != null and _guitar_tween.is_valid():
		_guitar_tween.kill()
	_guitar_tween = create_tween()
	_guitar_tween.tween_property(guitar, "transform", guitar_slung, 0.35).set_trans(Tween.TRANS_SINE)


func _animate_guitar(delta: float) -> void:
	var aura: Node = actor.get_node_or_null("GuitarAura")
	if aura == null or not aura.is_active() or not actor.is_alive():
		_stow_guitar()
		return
	_beat += delta
	# Dos golpes por segundo: la jinete marca el ritmo y la guitarra vibra al rasguear.
	var strum := sin(_beat * TAU * 2.0)
	rider.position = _rider_rest + Vector3.UP * 0.025 * absf(strum)
	if _guitar_tween == null or not _guitar_tween.is_running():
		guitar.transform = guitar_playing.rotated_local(Vector3.FORWARD, 0.06 * strum)
