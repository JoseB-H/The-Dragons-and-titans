extends Node3D
## Nethergate según el original (video B): un cañón profundo con agua oscura muy abajo,
## paredes de roca con musgo, pilares que sostienen los pedestales tallados de captura y,
## en cada extremo, una meseta empedrada con su Keep Gate, cristales azules y un portal.
## Forma y paleta recreadas con recursos propios (docs/referencia/REFERENCIA_ORIGINAL.md).
## Interfaz que usa nethergate.gd: `points`, `lintels` y `show_rune()`.

const P := preload("res://scripts/pg_props.gd")
const WATER := preload("res://assets/pg/water.gdshader")
const CLOUDS := preload("res://assets/pg/clouds.gdshader")
const COBBLE := preload("res://assets/pg/cobble.gdshader")
const STONE := preload("res://assets/pg/stone.gdshader")
const RUNE := preload("res://assets/pg/rune_disc.gdshader")
const STUDDED_RIM := preload("res://assets/nethergate/aro_pedestal.glb")
const FOLIAGE := preload("res://scripts/foliage.gd")
## Copas del original (video B): verde hoja con luces lima, algo más amarillas en lo alto.
const CROWN_TINT := Color(1.12, 1.08, 0.72)
## Copas doradas de otoño que rodean las bases (video B 0:05).
const GOLDEN_TINT := Color(1.45, 1.15, 0.4)
## Lado de cada pedestal por el que cae la mata (ángulo desde +Z, hacia la cámara).
const HANGING_SIDES := [0.55, -0.35, 0.85]

const CANYON_FLOOR := -24.0
const PLATEAU_TOP := -0.6
const PEDESTAL_TOP := -0.1
## Colores de runa: neutral (verde del original), aliado y rival.
const RUNE_COLORS := [Color("5f9c45"), Color("49cff1"), Color("f56749")]

var points: Array
var lintels: Array[Node3D] = []
var rune_materials: Array[ShaderMaterial] = []
var signs: Array[Label3D] = []
var random := RandomNumberGenerator.new()
var cliff: ShaderMaterial
var mossy: ShaderMaterial
var cliff_flat: ShaderMaterial


func _ready() -> void:
	random.seed = 81472
	cliff = P.rock_material(Color("121610"), Color("232c1f"), Color("3f4a37"), 0.55, 0.35)
	mossy = P.rock_material(Color("1a1f14"), Color("2f3a24"), Color("4d5a3c"), 0.95, 0.3)
	# Para pilares con algo encima (meseta, pedestales): casi sin relieve, porque el relieve
	# se escala con la altura del pilar y asomaba por encima del empedrado.
	cliff_flat = P.rock_material(Color("121610"), Color("232c1f"), Color("3f4a37"), 0.55, 0.04)
	_environment()
	_canyon()
	for edge in [-1.0, 1.0]:
		_plateau(edge)
	for index in range(points.size()):
		_pedestal(index)
		show_rune(index, 0, 0)


func _environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("15191d")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.62, 0.66)
	env.ambient_light_energy = 0.3
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 0.95
	env.glow_enabled = true
	env.glow_intensity = 0.7
	env.glow_hdr_threshold = 1.0
	env.fog_enabled = true
	# Bruma gris azulada que sube del agua: el fondo del cañón se aclara con la
	# profundidad, como en el video B, en vez de hundirse en negro.
	env.fog_light_color = Color(0.15, 0.18, 0.19)
	env.fog_density = 0.0015
	env.fog_height = -7.0
	env.fog_height_density = 0.07
	P.apply_environment(self, env)


func _canyon() -> void:
	# Agua oscura en el fondo y una capa de bruma a media altura.
	# Gris azulado con destellos, como el agua del cañón en el video B (0:35, 1:10).
	var water := _plane(Vector2(240, 170), Vector3(0, CANYON_FLOOR, 0), P.shader(WATER, {
		"deep": Color("1f272a"), "shallow": Color("3b474b"), "crest": Color("8c9da3"), "speed": 0.2,
		"glints": 2.2}))
	water.name = "AguaCanon"
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_plane(Vector2(220, 150), Vector3(0, -12.0, 0), P.shader(CLOUDS, {
		"wisp": 1.0, "scale": 0.06, "drift": 0.02,
		"low": Color("0b0d0e"), "mid": Color("15191b"), "high": Color("2c3336")}))
	# Paredes del cañón: grandes pilares de roca a ambos lados del mapa.
	for edge in [-1.0, 1.0]:
		for index in range(16):
			var x := -60.0 + index * 8.0 + random.randf_range(-1.5, 1.5)
			var z: float = edge * random.randf_range(30.0, 34.0)
			var top := random.randf_range(-0.5, 4.5)
			P.rock_pillar(self, Vector3(x, 0, z), top, top - CANYON_FLOOR, random.randf_range(4.5, 6.5), cliff, index)
			_last_rotate()
			P.boulder(self, Vector3(x, top, z), Vector3(4.8, 1.4, 4.6), mossy, random.randf() * TAU)
			# Copas de árbol sobre la pared, como en el video B (una de cada tres).
			if index % 3 == 1:
				FOLIAGE.place(self, &"copa", Vector3(x, top + 0.3, z - edge * 0.8), random.randf() * TAU, random.randf_range(0.85, 1.25), CROWN_TINT)
			elif index % 3 == 2:
				# Manto de matas sobre la pared y una que cae hacia el cañón (video B 4:30).
				for k in range(3):
					var spot := Vector3(x + random.randf_range(-2.2, 2.2), top + 0.15, z + random.randf_range(-2.0, 2.0))
					FOLIAGE.place(self, &"redonda", spot, random.randf() * TAU, random.randf_range(1.6, 2.3), CROWN_TINT)
				var facing := 0.0 if edge < 0 else PI
				FOLIAGE.place(self, &"colgante", Vector3(x, top + 0.1, z - edge * 3.6), facing, random.randf_range(1.3, 1.7), CROWN_TINT)
	# Pilares sueltos que suben del cañón entre los carriles, por debajo del vuelo.
	for index in range(18):
		var spot := Vector3(random.randf_range(-28.0, 28.0), 0, random.randf_range(-25.0, 25.0))
		var clear := true
		for point in points:
			if Vector2(spot.x - point.x, spot.z - point.z).length() < 9.0:
				clear = false
		if not clear:
			continue
		var top := random.randf_range(-7.0, -2.5)
		var width := random.randf_range(1.8, 3.4)
		P.rock_pillar(self, spot, top, top - CANYON_FLOOR, width, cliff, index).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_last_rotate()
		P.boulder(self, Vector3(spot.x, top, spot.z), Vector3(width * 1.1, 0.8, width), mossy, random.randf() * TAU)
		if index % 2 == 0:
			FOLIAGE.place(self, &"redonda", Vector3(spot.x, top + 0.2, spot.z), random.randf() * TAU, width * 0.55)


func _plateau(edge: float) -> void:
	var team := Color(0.32, 0.8, 1.0) if edge < 0 else Color(1.0, 0.36, 0.25)
	var center_x := edge * 41.0
	# Meseta de roca que cae al cañón, con empedrado de losas oscuras encima.
	P.rock_pillar(self, Vector3(center_x, 0, 0), PLATEAU_TOP - 0.2, PLATEAU_TOP - CANYON_FLOOR, 13.0, cliff_flat, 1 if edge > 0 else 2)
	var paving := CylinderMesh.new()
	paving.top_radius = 12.6
	paving.bottom_radius = 12.6
	paving.height = 0.3
	paving.radial_segments = 40
	# Losas grises sueltas sobre tierra oscura, como el suelo de la base del video B (3:20).
	P.mount(self, paving, P.shader(COBBLE, {
		"setts": 1.0, "gaps": 0.32, "cells_per_meter": 0.7,
		"stone_a": Color("2c2a25"), "stone_b": Color("4e4a42"), "mortar": Color("1d1a15")}), Vector3(center_x, PLATEAU_TOP - 0.15, 0))
	for index in range(22):
		var angle := index * TAU / 22.0
		var at := Vector3(center_x + cos(angle) * 12.6, PLATEAU_TOP, sin(angle) * 12.6)
		if absf(sin(angle)) < 0.35 and cos(angle) * edge < 0:
			continue  # boca de la meseta hacia el centro del mapa
		P.boulder(self, at, Vector3(1.6, random.randf_range(1.0, 2.2), 1.6), cliff, random.randf() * TAU)
	# Muros con runas en el arco trasero de la meseta (video B, 2:40-3:20): sillares
	# oscuros con un glifo del color del equipo en la cara interior.
	var wall := P.shader(STONE, {"blocks": 1.0, "block_size": 0.45, "base": Color("4a4032")})
	var glyph := P.glow(team, 1.6)
	for index in range(7):
		var angle := (-0.95 + index * 0.317) + (0.0 if edge > 0 else PI)
		var out := Vector3(cos(angle), 0, sin(angle))
		var segment := P.slab(self, Vector3(center_x, PLATEAU_TOP + 0.6, 0) + out * 11.6, Vector3(0.6, 1.4, 3.3), wall)
		segment.rotation.y = -angle
		segment.name = "MuroRunas%d" % index
		var rune := P.mount(self, P.cylinder(0.36, 0.36, 0.04, 6), glyph, Vector3(center_x, PLATEAU_TOP + 0.75, 0) + out * 11.27)
		rune.rotation = Vector3(0, -angle, PI / 2.0)
		var bar := P.slab(self, Vector3(center_x, PLATEAU_TOP + 0.75, 0) + out * 11.27, Vector3(0.03, 0.9, 0.08), glyph)
		bar.rotation.y = -angle
	# Portal dorado al fondo y campos de cristal azul a los lados.
	P.portal(self, Vector3(edge * 49.0, PLATEAU_TOP, 0), -PI / 2.0 * edge, 5.2, true)
	for z in [-8.0, 8.0]:
		P.crystal_field(self, Vector3(edge * 45.0, PLATEAU_TOP, z), z * 0.3 + edge, 0.85)
	# Tesoro de la base, como en el video B (0:05): solo decorado, sin efecto de juego.
	var hoard := P.hoard(self, Vector3(edge * 34.5, 0, -edge * 6.0), PLATEAU_TOP)
	hoard.name = "TesoroBase%d" % (0 if edge < 0 else 1)
	hoard.scale = Vector3.ONE * 0.7
	# Copas doradas por fuera del arco trasero, colgando sobre el cañón.
	for index in range(3):
		var angle := (-0.6 + index * 0.6) + (0.0 if edge > 0 else PI)
		FOLIAGE.place(self, &"copa", Vector3(center_x + cos(angle) * 13.4, PLATEAU_TOP - 0.4, sin(angle) * 13.4), random.randf() * TAU, 0.95, GOLDEN_TINT)
	# Dintel de la Keep Gate: nethergate.gd lo derriba cuando cae el muro.
	# Misma roca gris que los bloques del muro (keep_muro.glb).
	var lintel := P.slab(self, Vector3(edge * 40.0, 3.0, 0), Vector3(1.5, 0.8, 4.6),
		P.rock_material(Color("2a2721"), Color("5a5446"), Color("8c8470"), 0.15, 0.12))
	lintels.append(lintel)
	P.ground_label(self, "Keep Gate", Vector3(edge * 36.5, PLATEAU_TOP + 0.05, 5.5), 1.1)
	var brazier := OmniLight3D.new()
	brazier.light_color = team
	brazier.light_energy = 1.5
	brazier.omni_range = 10.0
	brazier.position = Vector3(edge * 44.0, 2.5, 0)
	add_child(brazier)


func _pedestal(index: int) -> void:
	var center: Vector3 = points[index]
	center.y = 0
	P.rock_pillar(self, center, PEDESTAL_TOP - 0.9, PEDESTAL_TOP - CANYON_FLOOR, 4.6, cliff_flat, index)
	_last_rotate()
	P.boulder(self, center + Vector3.UP * (PEDESTAL_TOP - 1.0), Vector3(5.6, 1.3, 5.6), mossy, index * 1.7)
	# Mata que cubre un costado del pedestal y cae por la cara del pilar (video B, 1:10-2:00).
	var side: float = HANGING_SIDES[index % HANGING_SIDES.size()]
	var out := Vector3(sin(side), 0, cos(side))
	FOLIAGE.place(self, &"colgante", center + out * 4.4 + Vector3.UP * (PEDESTAL_TOP - 0.95), side, 1.35)
	var beside := out.rotated(Vector3.UP, 0.75)
	FOLIAGE.place(self, &"colgante", center + beside * 4.4 + Vector3.UP * (PEDESTAL_TOP - 1.05), side + 0.75, 1.05)
	FOLIAGE.place(self, &"redonda", center - out.rotated(Vector3.UP, 0.9) * 4.4 + Vector3.UP * (PEDESTAL_TOP - 0.9), side, 0.9)
	# Tambor de piedra con borde tallado y cara superior de nudos que brillan.
	P.mount(self, P.cylinder(3.9, 4.2, 1.0, 40), P.shader(STONE, {"blocks": 1.0, "block_size": 0.5, "base": Color("6b6655")}),
		center + Vector3.UP * (PEDESTAL_TOP - 0.5))
	# Aro de tachones alrededor del disco (video B 0:35): modelo de build_aro_pedestal.py.
	var rim: Node3D = STUDDED_RIM.instantiate()
	rim.name = "AroPedestal%d" % index
	rim.position = center + Vector3.UP * (PEDESTAL_TOP + 0.05)
	rim.scale = Vector3(3.95, 1.0, 3.95)
	add_child(rim)
	var rim_stone := P.shader(STONE, {"blocks": 1.0, "block_size": 0.35, "base": Color("5a4c38")})
	for found in rim.find_children("*", "MeshInstance3D", true, false):
		(found as MeshInstance3D).material_override = rim_stone
	var rune := P.shader(RUNE, {"radius": 3.6, "style": 1, "glow": 0.9,
		"stone": Color("3d3d30"), "carve": Color("15160f")}, true)
	rune_materials.append(rune)
	P.mount(self, P.cylinder(3.6, 3.6, 0.06, 64), rune, center + Vector3.UP * (PEDESTAL_TOP + 0.03))
	var sign_node := Label3D.new()
	sign_node.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sign_node.font = P.FONT
	sign_node.outline_size = 12
	sign_node.position = center + Vector3.UP * 3.0
	sign_node.pixel_size = 0.012
	add_child(sign_node)
	signs.append(sign_node)


func show_rune(index: int, owner_id: int, progress: float) -> void:
	var material := rune_materials[index]
	material.set_shader_parameter("rune_color", RUNE_COLORS[owner_id])
	material.set_shader_parameter("lit", 1.0 if owner_id != 0 else absf(progress) * 0.8 + 0.15)
	signs[index].text = "%s · %s %d%%" % [String.chr(65 + index), ["Neutral", "Aliada", "Rival"][owner_id], roundi(absf(progress) * 100)]


## Gira el último pilar añadido para que no se repita el mismo contorno.
func _last_rotate() -> void:
	(get_child(get_child_count() - 1) as Node3D).rotation.y = random.randf() * TAU


func _plane(size: Vector2, at: Vector3, material: Material) -> MeshInstance3D:
	var plane := PlaneMesh.new()
	plane.size = size
	plane.subdivide_width = 8
	plane.subdivide_depth = 8
	var node := MeshInstance3D.new()
	node.mesh = plane
	node.material_override = material
	node.position = at
	add_child(node)
	return node
