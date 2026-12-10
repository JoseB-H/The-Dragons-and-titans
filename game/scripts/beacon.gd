extends Node3D

const RADIUS := 2.4
const CAPTURE_SECONDS := 2.0
const INACTIVE := Color(1.0, 0.68, 0.24)
const CAPTURED := Color(0.33, 1.0, 0.72)

@export var beacon_name := ""

var progress := 0.0
var captured := false
var _marker := Label3D.new()
## Runa tallada en un zócalo de piedra (kit de Proving Grounds); se ilumina al capturar.
var _material: ShaderMaterial
var _beam: MeshInstance3D


func _ready() -> void:
	const P := preload("res://scripts/pg_props.gd")
	P.mount(self, P.cylinder(RADIUS + 0.25, RADIUS + 0.4, 0.3, 40),
		P.shader(preload("res://assets/pg/stone.gdshader"), {"blocks": 1.0, "block_size": 0.4, "base": Color("6b6655")}), Vector3.UP * 0.0)
	_material = P.shader(preload("res://assets/pg/rune_disc.gdshader"), {"radius": RADIUS}, true)
	var zone := P.mount(self, P.cylinder(RADIUS, RADIUS, 0.05, 64), _material, Vector3.UP * 0.17)
	zone.name = "Runa"
	_beam = P.mount(self, P.cylinder(RADIUS * 0.8, RADIUS * 0.9, 4.0, 24),
		P.shader(preload("res://assets/pg/energy.gdshader"), {"color": CAPTURED, "mode": 1, "intensity": 0.7}), Vector3.UP * 2.2)
	_beam.name = "Haz"
	_beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_marker.font = P.FONT
	_marker.outline_size = 12

	_marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_marker.font_size = 36
	_marker.pixel_size = 0.012
	_marker.position.y = 2.65
	add_child(_marker)
	_refresh_marker()


func update_capture(player_position: Vector3, delta: float) -> void:
	if captured:
		return
	var offset := player_position - global_position
	if Vector2(offset.x, offset.z).length_squared() <= RADIUS * RADIUS:
		progress = minf(progress + delta, CAPTURE_SECONDS)
	else:
		progress = 0.0
	captured = progress >= CAPTURE_SECONDS
	_refresh_marker()


func _refresh_marker() -> void:
	var fraction := progress / CAPTURE_SECONDS
	_material.set_shader_parameter("rune_color", INACTIVE.lerp(CAPTURED, fraction))
	_material.set_shader_parameter("lit", 0.15 + fraction * 0.85)
	_beam.visible = captured
	_marker.modulate = CAPTURED if captured else INACTIVE
	_marker.text = "%s · %d%%" % [beacon_name, int(fraction * 100)]
