extends "res://scripts/combat_actor.gd"

@export var team_color := Color.WHITE
## Alcance de la torre. El usuario confirma que en el original las torres alcanzan lo mismo
## que un dragón o más: 13 m, igual que el ataque secundario de los dragones (provisional).
@export var attack_range := 13.0
## Torre de fuego: sus bolas persiguen al objetivo (torres Fireball de la wiki, verificado).
@export var seeking := false
const SEEK_TURN := 150.0
## Forma propia opcional: "elemental" (pilón de obsidiana), "crystal" (tambor con cristal)
## o "turret" (tambor con domo de energía del tutorial). Vacío = torre genérica.
@export var skin := ""

@onready var weapon: Node3D = $Weapon


func _ready() -> void:
	super._ready()
	weapon.sound = &""
	if skin != "":
		var props := preload("res://scripts/pg_props.gd")
		var beacon_node: Node3D
		match skin:
			"crystal":
				beacon_node = props.crystal_tower(self, team_color)
			"turret":
				# El suelo de las plazas queda 2,5 m por debajo del plano de vuelo.
				beacon_node = props.turret_drum(self, Vector3.ZERO, -2.5, team_color)
			_:
				beacon_node = props.tower_skin(self, team_color)
		died.connect(beacon_node.hide)
		return
	var tower := CylinderMesh.new()
	tower.top_radius = 0.62
	tower.bottom_radius = 1.05
	tower.height = 2.65
	tower.radial_segments = 6
	var stone := StandardMaterial3D.new()
	stone.albedo_color = Color(0.30, 0.23, 0.22)
	_mount(tower, stone, -0.1)

	var lens := SphereMesh.new()
	lens.radius = 0.50
	lens.height = 1.0
	var light := StandardMaterial3D.new()
	light.albedo_color = team_color
	light.emission_enabled = true
	light.emission = team_color
	var beacon := _mount(lens, light, 1.25)
	died.connect(beacon.hide)


func defend(opponents: Array[Node3D]) -> void:
	if not can_act() or is_stunned():
		return
	var nearest := Vector3.ZERO
	var limit := attack_range * attack_range
	for opponent in opponents:
		if not opponent.can_act():
			continue
		var offset := opponent.global_position - global_position
		offset.y = 0.0
		var distance := offset.length_squared()
		if distance > 0.0001 and distance < limit:
			nearest = offset
			limit = distance
	if not nearest.is_zero_approx():
		# El proyectil vive lo justo para cubrir el alcance (y un poco más si persigue).
		weapon.set_range(attack_range + (3.0 if seeking else 1.0))
		weapon.homing_turn = SEEK_TURN if seeking else 0.0
		weapon.try_fire(nearest)


func _mount(mesh: Mesh, material: Material, height: float) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position.y = height
	add_child(instance)
	return instance
