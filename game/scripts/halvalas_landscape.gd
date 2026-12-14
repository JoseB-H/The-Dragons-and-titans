extends Node3D
## Halvalas, mapa de ARAM. Regla verificada en la wiki: un solo carril por las calles de
## la ciudad, con ballestas gigantes. No hay imágenes del mapa original: la ciudad (calle
## empedrada, fachadas de arenisca con cúpulas, arcos, faroles y estandartes) es del
## proyecto y reutiliza las piezas del tutorial (provisional).
## La cámara mira desde +Z: del lado +Z solo hay construcciones bajas para no tapar la calle.

const P := preload("res://scripts/pg_props.gd")
const BALLISTA_MODEL := preload("res://assets/pg/modelos/balista.glb")
const HOUSES := [
	preload("res://assets/halvalas/casa_a.glb"),
	preload("res://assets/halvalas/casa_b.glb"),
	preload("res://assets/halvalas/casa_c.glb"),
]
const DOME_TOWER := preload("res://assets/pg/modelos/torre_cupula.glb")
const LOW_HOUSES := [preload("res://assets/halvalas/tejado_a.glb"), preload("res://assets/halvalas/tejado_b.glb")]
const COBBLE := preload("res://assets/pg/cobble.gdshader")
const STONE := preload("res://assets/pg/stone.gdshader")
const CLOUDS := preload("res://assets/pg/clouds.gdshader")

const TOP := -1.0
const HALF_LENGTH := 54.0
const STREET_HALF := 6.4

var random := RandomNumberGenerator.new()
## Ballestas de cada lado; ARAM llama a fire_ballista() al disparar.
var ballistas: Array[Node3D] = []


func _ready() -> void:
	random.seed = 4242
	_environment()
	_ground()
	_street()
	_far_side()
	_near_side()
	for side in 2:
		_gate(side)
		_ballista(side)


func _environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("39404c")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.7, 0.68, 0.66)
	env.ambient_light_energy = 0.26
	env.tonemap_exposure = 0.82
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = true
	env.glow_intensity = 0.45
	env.glow_bloom = 0.08
	env.glow_hdr_threshold = 1.0
	env.fog_enabled = true
	env.fog_light_color = Color(0.42, 0.44, 0.50)
	env.fog_density = 0.0018
	P.apply_environment(self, env)


func _ground() -> void:
	# La ciudad se asienta sobre una meseta; alrededor, nubes bajas.
	var clouds := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(320, 0.05, 220)
	clouds.mesh = mesh
	clouds.material_override = P.shader(CLOUDS)
	clouds.position = Vector3(0, -16.0, 0)
	add_child(clouds)
	P.slab(self, Vector3(0, -8.5, 0), Vector3(HALF_LENGTH * 2.0 + 8.0, 15.0, 52.0),
		P.shader(STONE, {"blocks": 1.0, "block_size": 1.6, "base": Color("8a7f66")}))


func _street() -> void:
	var cobble := P.shader(COBBLE, {"stone_a": Color("8d8268"), "stone_b": Color("6f6552"), "mortar": Color("3a3328"), "cells_per_meter": 2.2})
	P.slab(self, Vector3(0, TOP - 0.1, 0), Vector3(HALF_LENGTH * 2.0, 0.2, STREET_HALF * 2.0), cobble)
	var curb := P.shader(STONE, {"blocks": 1.0, "block_size": 0.6, "base": Color("b2a684")})
	for edge in [-1.0, 1.0]:
		P.slab(self, Vector3(0, TOP + 0.15, edge * (STREET_HALF + 0.35)), Vector3(HALF_LENGTH * 2.0, 0.5, 0.7), curb)
		# Faroles a lo largo de la calle.
		var x := -HALF_LENGTH + 6.0
		while x < HALF_LENGTH - 4.0:
			_lamp(Vector3(x, 0, edge * (STREET_HALF + 0.35)))
			x += 9.0
	# Plazoletas circulares a lo largo del carril.
	for x in [-26.0, 0.0, 26.0]:
		P.medallion(self, Vector3(x, 0, 0), 3.6, TOP + 0.02, 0.4)


func _lamp(at: Vector3) -> void:
	var iron := P.solid(Color("26221e"), 0.6, 0.4)
	P.mount(self, P.cylinder(0.07, 0.1, 2.6, 8), iron, Vector3(at.x, TOP + 1.6, at.z))
	P.mount(self, SphereMesh.new(), P.glow(Color(1.0, 0.75, 0.4), 2.2), Vector3(at.x, TOP + 3.05, at.z)).scale = Vector3.ONE * 0.36


## Lado lejano (−Z): fachadas altas de arenisca con ventanas, cúpulas y estandartes.
func _far_side() -> void:
	var x := -HALF_LENGTH
	var index := 0
	while x < HALF_LENGTH:
		var width := random.randf_range(5.0, 8.0)
		var height := random.randf_range(4.5, 8.5)
		var depth := random.randf_range(6.0, 9.0)
		var center := Vector3(x + width * 0.5, TOP + height * 0.5, -(STREET_HALF + 0.7 + depth * 0.5))
		# Casas modeladas (tools/art/build_halvalas.py): 6 × 7 m, fachada hacia la calle.
		var house: Node3D = HOUSES[index % HOUSES.size()].instantiate()
		house.position = Vector3(center.x, TOP, center.z)
		house.scale = Vector3((width - 0.3) / 6.0, random.randf_range(0.85, 1.15), depth / 7.0)
		add_child(house)
		var front := -(STREET_HALF + 0.1)
		if index % 4 == 3:
			var dome: Node3D = DOME_TOWER.instantiate()
			dome.position = Vector3(center.x, TOP, center.z - 2.0)
			dome.scale = Vector3.ONE * (minf(width, depth) * 0.3 / 3.0)
			add_child(dome)
		if index % 2 == 0:
			_banner(Vector3(x + width * 0.5 + 1.6, TOP + 3.0, front), Color("2a5fb0") if x < 0 else Color("a8282a"))
		x += width
		index += 1


func _banner(at: Vector3, color: Color) -> void:
	var cloth := P.slab(self, at, Vector3(1.0, 2.2, 0.05), P.solid(color, 0.0, 0.85))
	cloth.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	P.slab(self, at + Vector3(0, -0.5, 0.03), Vector3(0.5, 0.5, 0.02), P.glow(Color(0.95, 0.8, 0.35), 0.6))


## Lado cercano (+Z): muros bajos, tejados escalonados y patios, por debajo de la línea de vista.
func _near_side() -> void:
	var wall := P.shader(STONE, {"blocks": 1.0, "block_size": 0.6, "base": Color("b8ab84")})
	P.slab(self, Vector3(0, TOP + 0.7, STREET_HALF + 1.1), Vector3(HALF_LENGTH * 2.0, 1.4, 0.8), wall)
	var x := -HALF_LENGTH
	while x < HALF_LENGTH:
		var width := random.randf_range(6.0, 10.0)
		var depth := random.randf_range(5.0, 8.0)
		# Casas bajas modeladas (tools/art/build_halvalas.py): la cámara las ve desde arriba,
		# así que el detalle está en el tejado. Miran hacia la calle (giradas 180°).
		var low: Node3D = LOW_HOUSES[int(x) % 2 if int(x) >= 0 else (-int(x)) % 2].instantiate()
		low.position = Vector3(x + width * 0.5, TOP, STREET_HALF + 2.0 + depth * 0.5)
		low.scale = Vector3((width - 0.3) / 6.0, random.randf_range(0.8, 1.15), depth / 6.0)
		low.rotation.y = PI
		add_child(low)
		x += width


## Puerta de la ciudad con arco al fondo de cada base.
func _gate(side: int) -> void:
	var s := -1.0 if side == 0 else 1.0
	var stone := P.shader(STONE, {"blocks": 1.0, "block_size": 0.7, "base": Color("b8ab84") if side == 0 else Color("6a5248")})
	var x := s * (HALF_LENGTH - 1.5)
	for edge in [-1.0, 1.0]:
		P.slab(self, Vector3(x, TOP + 4.0, edge * (STREET_HALF + 0.8)), Vector3(2.4, 8.0, 2.4), stone)
		P.mount(self, P.cylinder(0.02, 1.2, 2.0, 8), P.solid(Color("2f5a46") if side == 0 else Color("4a1c1c"), 0.3, 0.5),
			Vector3(x, TOP + 9.0, edge * (STREET_HALF + 0.8)))
	P.slab(self, Vector3(x, TOP + 7.4, 0), Vector3(2.4, 1.2, STREET_HALF * 2.0 + 4.0), stone)
	P.ground_label(self, "Titan Cage", Vector3(s * 40.0, TOP + 0.1, 3.6), 1.0)
	P.ground_label(self, "Shrines", Vector3(s * 31.0, TOP + 0.1, 0), 0.8)
	# Tesoro de la base (limpia estados negativos en ARAM).
	# Reducido al 60 %: entre la jaula (x = 40) y los santuarios (x = 31) no cabe el de tamaño completo.
	P.hoard(self, Vector3(s * 35.0, 0, 0), TOP + 0.1).scale = Vector3.ONE * 0.6
	P.ground_label(self, "Hoard", Vector3(s * 35.0, TOP + 0.12, 2.6), 0.7)


## Ballesta gigante tras la jaula, en el eje de la calle (la de ARAM dispara desde x = ±42).
func _ballista(side: int) -> void:
	var s := -1.0 if side == 0 else 1.0
	var root := Node3D.new()
	root.position = Vector3(s * 45.0, 1.5, 0)
	root.rotation.y = 0.0 if side == 1 else PI
	add_child(root)
	var wood := P.solid(Color("5a3d24"), 0.0, 0.8)
	var iron := P.solid(Color("2e2b28"), 0.6, 0.4)
	# Ballesta modelada (tools/art/build_balista.py): zócalo octogonal, plataforma giratoria,
	# montantes en A, culata con canal, arco recurvado, cuerda tensa y torno de dos ruedas.
	var model: Node3D = BALLISTA_MODEL.instantiate()
	model.name = "BalistaModelo"
	root.add_child(model)
	P.override_materials(model, {
		"Piedra": P.shader(STONE, {"blocks": 1.0, "block_size": 0.5, "base": Color("8f8770")}),
		"Madera": wood, "Hierro": iron, "Cuerda": P.solid(Color("c4b48a"), 0.0, 0.9)})
	ballistas.append(root)
	# Saeta cargada en el canal, con plumas del color del equipo (se oculta al disparar).
	var bolt: Node3D = P.ballista_bolt([Color("41bdd4"), Color("eb6446")][side], false)
	bolt.name = "Cargada"
	bolt.position = Vector3(-0.9, 0.72, 0)
	bolt.rotation.y = PI
	bolt.scale = Vector3.ONE * 0.85
	root.add_child(bolt)
	P.ground_label(self, "Ballista", Vector3(s * 45.0, TOP + 0.1, -3.6), 0.8)


## Retroceso al disparar: la culata salta hacia atrás, la saeta cargada desaparece y se
## recarga en 1,2 s.
func fire_ballista(side: int) -> void:
	var root := ballistas[side]
	var loaded := root.get_node("Cargada") as Node3D
	loaded.visible = false
	var tween := root.create_tween()
	var rest := root.position
	var back := rest + Vector3(0.6 if side == 1 else -0.6, 0, 0)
	tween.tween_property(root, "position", back, 0.06)
	tween.tween_property(root, "position", rest, 0.5).set_trans(Tween.TRANS_SINE)
	tween.tween_interval(0.64)
	tween.tween_callback(loaded.show)
