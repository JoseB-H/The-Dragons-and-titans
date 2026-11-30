extends Camera3D
## Presets y zoom locales al piloto. WASD sigue relativo a la vista actual.
const VIEW_NAMES := ["Isométrica","Superior","Cercana"]
var view_index := 0
var target_size := 18.0
var _default_offset := Vector3.ZERO
var _default_rotation := Quaternion.IDENTITY
var _target_offset := Vector3.ZERO
var _target_rotation := Quaternion.IDENTITY
var _view_transition := false
var _zoom_transition := false
var _initialized := false

func _ready() -> void:
	_capture_default.call_deferred()

func _capture_default() -> void:
	# Los modos ajustan su cámara en el _ready del padre.
	_default_offset = position
	_default_rotation = quaternion
	target_size = size
	_initialized = true

func cycle_view() -> void:
	set_view((view_index+1)%VIEW_NAMES.size())

func set_view(index: int) -> void:
	if not _initialized:
		return
	view_index = posmod(index,VIEW_NAMES.size())
	_target_offset = [_default_offset,Vector3(.01,32,.01),Vector3(10,13,13)][view_index]
	_target_rotation = _default_rotation if view_index == 0 else Basis.looking_at(-_target_offset,Vector3.UP).get_rotation_quaternion()
	_view_transition = true

func zoom_by(step: float) -> void:
	if not _zoom_transition:
		target_size = size
	target_size = clampf(target_size+step,8.0,30.0)
	_zoom_transition = true

func _physics_process(delta: float) -> void:
	var weight := 1.0-exp(-9.0*delta)
	if _view_transition:
		position = position.lerp(_target_offset,weight)
		quaternion = quaternion.slerp(_target_rotation,weight)
		if position.distance_to(_target_offset) < .001 and quaternion.angle_to(_target_rotation) < .001:
			position = _target_offset
			quaternion = _target_rotation
			_view_transition = false
	if _zoom_transition:
		size = lerpf(size,target_size,weight)
		if absf(size-target_size) < .001:
			size = target_size
			_zoom_transition = false
