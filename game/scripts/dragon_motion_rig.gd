extends SkeletonModifier3D
## Capa aditiva local, aplicada después del clip importado. Nunca mueve al actor.
var phase := 0.0
var speed_ratio := 0.0
var turn := 0.0
var attack := 0.0
var hit := 0.0
var dead := false
var flying_clip := true
var variant := 1.0
var _bones: Dictionary = {}

func _ready() -> void:
	for bone_name in ["Spine","Neck","Head","Jaw","WingL","WingR","TipL","TipR","Tail1","Tail2","Tail3","FrontL","FrontR","HindL","HindR"]:
		_bones[bone_name] = get_skeleton().find_bone(bone_name)

func _process_modification_with_delta(_delta: float) -> void:
	if dead:
		return
	# Los clips Attack/Hit no aleteaban. Mantener sustentación durante la reacción.
	var flap := .045 if flying_clip else .26
	for side in [-1.0,1.0]:
		var tag := "L" if side < 0 else "R"
		_rotate("Wing"+tag,Vector3(0,side*(sin(phase)*flap + attack*.12),turn*side*.025))
		_rotate("Tip"+tag,Vector3(0,side*sin(phase-.7)*flap*.7,0))
		_rotate("Front"+tag,Vector3(sin(phase+.7*side)*.075-attack*.16,0,0))
		_rotate("Hind"+tag,Vector3(sin(phase-1.1+.4*side)*.09-speed_ratio*.10,0,0))
	_rotate("Spine",Vector3(-speed_ratio*.045+attack*.12,0,sin(phase)*.025+hit*.08))
	_rotate("Neck",Vector3(-attack*.16,sin(phase*.43)*.025+turn*.035,attack*variant*.045))
	_rotate("Head",Vector3(sin(phase*.7)*.018,attack*variant*.05,0))
	_rotate("Jaw",Vector3(-attack*.16,0,0))
	for i in range(1,4):
		_rotate("Tail"+str(i),Vector3(sin(phase-i*.6)*.025,turn*(.07+i*.025)+sin(phase-i*.8)*.045,-attack*variant*.06))

func _rotate(bone_name: String, euler: Vector3) -> void:
	var index: int = _bones.get(bone_name,-1)
	if index >= 0:
		var skeleton := get_skeleton()
		skeleton.set_bone_pose_rotation(index,(skeleton.get_bone_pose_rotation(index)*Quaternion.from_euler(euler)).normalized())
