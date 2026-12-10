extends Node3D
## Cuerpo del titán (Nether, Caos y el liberado de Nethergate): gólem de piedra con
## grietas de runa, modelo propio `assets/titans/titan.glb` (tools/art/build_titan.py).
## Las runas se tiñen por equipo: cian aliado, rojo rival. Clips: Idle, Walk, Attack.

const MODEL := preload("res://assets/titans/titan.glb")
const RUNE_TINTS := {1: Color("#45edec"), 2: Color("#ff6748")}
## El origen del modelo está en el suelo; el del actor, a la altura del torso.
const FEET_OFFSET := -1.55

var model: Node3D
var animation: AnimationPlayer
var rune_material: StandardMaterial3D


func sculpt(side: int) -> void:
	model = MODEL.instantiate()
	model.position.y = FEET_OFFSET
	add_child(model)
	var tint: Color = RUNE_TINTS.get(side, RUNE_TINTS[2])
	for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		for index in mesh.mesh.get_surface_count():
			var source := mesh.get_active_material(index) as StandardMaterial3D
			if source == null or source.resource_name != "Rune":
				continue
			rune_material = source.duplicate() as StandardMaterial3D
			rune_material.albedo_color = tint
			rune_material.emission_enabled = true
			rune_material.emission = tint
			rune_material.emission_energy_multiplier = 3.0
			mesh.set_surface_override_material(index, rune_material)
	for node in model.find_children("*", "AnimationPlayer", true, false):
		animation = node
	if animation != null:
		for clip in [&"Idle", &"Walk"]:
			if animation.has_animation(clip):
				animation.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
		play(&"Idle")


func play(clip: StringName) -> void:
	if animation == null or not animation.has_animation(clip):
		return
	if animation.current_animation == clip and clip != &"Attack":
		return
	animation.play(clip, 0.15)
	if clip == &"Attack":
		animation.queue(&"Walk")
