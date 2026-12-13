extends Node3D
## Escenario del MOBA (El Pacto) con las piezas del original que muestra Proving Grounds,
## el tutorial del modo: plazas de base con canales, tesoro, jaula del titán, santuarios
## y obeliscos sobre un mar de nubes. La disposición de estructuras sigue la wiki
## (verificado); la escenografía concreta (islas, fachadas, colores) es del proyecto
## (provisional). La base aliada es de arenisca con agua; la rival, de basalto con lava.

const P := preload("res://scripts/pg_props.gd")
const CLOUDS := preload("res://assets/pg/clouds.gdshader")
const WATER := preload("res://assets/pg/water.gdshader")
const BASE_FACADE := preload("res://assets/pg/modelos/fachada.glb")
const RIVAL_FACADE := preload("res://assets/pg/modelos/fachada_basalto.glb")
const DOME_TOWER := preload("res://assets/pg/modelos/torre_cupula.glb")
const SPIKE_TOWER := preload("res://assets/pg/modelos/torre_puas.glb")
const LAVA := preload("res://assets/pg/lava.gdshader")
const STONE := preload("res://assets/pg/stone.gdshader")

const TOP := -1.0
const CHANNEL_Y := -1.55
const CLOUD_Y := -14.0
const BASE_FRONT := 24.0
const BASE_BACK := 50.0
const BASE_HALF_DEPTH := 24.0

## Datos de la partida: carriles (z), x de estructuras, tesoros y jaula.
var lanes: Array = [-15.0, 0.0, 15.0]
var structure_x: Array = [27.0, 32.0]
var hoard_x := 36.0
var cage_x := 45.0
var random := RandomNumberGenerator.new()


func _ready() -> void:
	random.seed = 9311
	_environment()
	_clouds()
	for side in 2:
		_base(side)
	_lane_islands()
	_sky_rocks()


func _environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("2f3440")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.66, 0.76)
	env.ambient_light_energy = 0.22
	env.tonemap_exposure = 0.78
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = true
	env.glow_intensity = 0.45
	env.glow_bloom = 0.08
	env.glow_hdr_threshold = 1.0
	env.fog_enabled = true
	env.fog_light_color = Color(0.36, 0.40, 0.50)
	env.fog_density = 0.0015
	env.fog_height = -7.5
	env.fog_height_density = 0.09
	P.apply_environment(self, env)


func _clouds() -> void:
	_plane(Vector2(300, 200), Vector3(0, CLOUD_Y, 0), P.shader(CLOUDS))
	var wisps := P.shader(CLOUDS, {"wisp": 1.0, "scale": 0.07, "drift": 0.03, "high": Color(0.80, 0.84, 0.90)})
	_plane(Vector2(260, 180), Vector3(0, -7.5, 0), wisps)


func _base(side: int) -> void:
	var s := -1.0 if side == 0 else 1.0
	var ally := side == 0
	var center := s * (BASE_FRONT + BASE_BACK) * 0.5
	var width := BASE_BACK - BASE_FRONT
	# Cuerpo de la plaza y canal: agua en la aliada, lava en la rival.
	var body := P.shader(STONE, {"blocks": 1.0, "block_size": 1.4, "base": Color("a0957a") if ally else Color("3b2c2a")})
	P.slab(self, Vector3(center, -9.0, 0), Vector3(width, 14.8, BASE_HALF_DEPTH * 2.0), body)
	var channel := _plane(Vector2(width, BASE_HALF_DEPTH * 2.0), Vector3(center, CHANNEL_Y, 0),
		P.shader(WATER) if ally else P.shader(WATER, {"deep": Color("16181c"), "shallow": Color("2b2326"), "crest": Color("6a4a3e")}))
	channel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if not ally:
		# Franja de lava detrás de la jaula rival.
		var lava := _plane(Vector2(3.6, BASE_HALF_DEPTH * 1.6), Vector3(s * (BASE_BACK - 2.2), CHANNEL_Y + 0.03, 0), P.shader(LAVA))
		lava.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Acantilado del frente, hacia los carriles.
	var cliff := P.rock_material(Color("2a2620"), Color("5d5242"), Color("8f8366")) if ally \
		else P.rock_material(Color("120a0b"), Color("2c1a1d"), Color("3d2b2a"), 0.0, 0.4)
	for z in range(-22, 24, 4):
		P.boulder(self, Vector3(s * (BASE_FRONT + random.randf_range(-0.6, 0.4)), -7.0 + random.randf_range(-1.5, 1.5), z),
			Vector3(2.6, 6.0, 2.8), cliff, random.randf() * TAU)
	# Pasarelas: una por carril hasta la jaula y una transversal por los tesoros.
	var walk := P.shader(STONE, {"blocks": 1.0, "block_size": 0.55, "base": Color("b2ad99") if ally else Color("5a4a44")})
	for z in lanes:
		P.slab(self, Vector3(s * (BASE_FRONT + 12.5), TOP - 0.45, z), Vector3(25, 0.9, 2.2), walk)
	P.slab(self, Vector3(s * hoard_x, TOP - 0.45, 0), Vector3(2.0, 0.9, 32), walk)
	P.slab(self, Vector3(s * (structure_x[0] + structure_x[1]) * 0.5, TOP - 0.45, 0), Vector3(1.6, 0.9, 32), walk)
	# Medallones bajo santuarios, obeliscos, tesoros y jaula.
	for z in lanes:
		for x in structure_x:
			P.medallion(self, Vector3(s * x, 0, z), 2.1, TOP)
		P.medallion(self, Vector3(s * hoard_x, 0, z), 3.3, TOP)
	P.medallion(self, Vector3(s * cage_x, 0, 0), 3.6, TOP)
	# Fachadas y torres con cúpula a los lados, como la base del tutorial.
	# Modelos de tools/art/build_base_pg.py: arenisca y cúpulas verdes en la base aliada;
	# basalto con ventanas al rojo y torres de púas en la rival.
	for edge in [-1.0, 1.0]:
		var facade: Node3D = (BASE_FACADE if ally else RIVAL_FACADE).instantiate()
		facade.position = Vector3(s * 41.0, TOP - 0.5, edge * (BASE_HALF_DEPTH + 1.5))
		facade.scale = Vector3(16.0 / 22.0, 1.0, 4.0 / 5.0)
		add_child(facade)
		for spot in [[s * 48.0, edge * 21.0, 3.0], [s * 30.0, edge * 22.5, 2.0]]:
			var tower: Node3D = (DOME_TOWER if ally else SPIKE_TOWER).instantiate()
			tower.position = Vector3(spot[0], TOP, spot[1])
			tower.scale = Vector3.ONE * (spot[2] / 3.0)
			tower.rotation.y = edge * 0.4 + spot[2]
			add_child(tower)
	# Tesoros de cada carril y etiquetas en el suelo.
	for z in lanes:
		P.hoard(self, Vector3(s * hoard_x, 0, z), TOP)
	P.ground_label(self, "Hoard", Vector3(s * hoard_x, TOP + 0.08, 4.3), 1.0)
	P.ground_label(self, "Titan Cage", Vector3(s * cage_x, TOP + 0.08, 4.6), 1.1)
	P.ground_label(self, "Shrine", Vector3(s * structure_x[0], TOP + 0.08, 3.0), 0.9)
	for z in [lanes[0], lanes[2]]:
		P.ground_label(self, "Obelisk", Vector3(s * structure_x[0], TOP + 0.08, z + 3.0), 0.9)
	if not ally:
		var heat := OmniLight3D.new()
		heat.light_color = Color(1.0, 0.3, 0.1)
		heat.light_energy = 1.4
		heat.omni_range = 22.0
		heat.position = Vector3(s * 38.0, 2.0, 0)
		add_child(heat)


## Islas flotantes bajo cada carril, por debajo de la altura de vuelo.
func _lane_islands() -> void:
	# Peñascos oscuros, facetados y cuarteados, como los del resto del cielo (PR #60 y #62).
	var rock := P.rock_material(Color("121214"), Color("29272a"), Color("4d4846"), 0.0, 0.0, 1.0)
	var mossy := P.rock_material(Color("151512"), Color("2e2c26"), Color("55503f"), 0.25, 0.0, 1.0)
	var variant := 0
	for z in lanes:
		var x := -BASE_FRONT + 2.5
		while x < BASE_FRONT - 2.0:
			var r := random.randf_range(2.2, 3.4)
			P.floating_rock(self, Vector3(x, random.randf_range(-3.2, -2.2), z + random.randf_range(-1.2, 1.2)),
				Vector3(r, r * 0.6, r * random.randf_range(0.8, 1.1)), mossy if random.randf() < 0.4 else rock, random.randf() * TAU, variant)
			variant += 1
			x += random.randf_range(4.0, 6.0)
	# Isla central más grande en el cruce de cada carril.
	for z in lanes:
		# Más baja que la esfera anterior: la cara de arriba, algo abombada, queda bajo el medallón.
		P.floating_rock(self, Vector3(0, -3.9, z), Vector3(6.5, 2.2, 5.5), mossy, 0.0, variant)
		variant += 1
		P.medallion(self, Vector3(0, 0, z), 2.0, -2.4, 0.8)


func _sky_rocks() -> void:
	# Peñascos oscuros y facetados, como en Proving Grounds (video A 8:30).
	var rock := P.rock_material(Color("121214"), Color("29272a"), Color("4d4846"), 0.0, 0.0, 1.0)
	for index in range(40):
		var x := random.randf_range(-22.0, 22.0)
		var z := random.randf_range(-30.0, 30.0)
		var near_lane := false
		for lane in lanes:
			near_lane = near_lane or absf(z - lane) < 4.0
		var y := random.randf_range(-7.0, -3.5) if near_lane else random.randf_range(-5.0, 0.2)
		var r := random.randf_range(0.8, 2.6)
		P.floating_rock(self, Vector3(x, y, z), Vector3(r, r * random.randf_range(0.7, 1.0), r), rock, random.randf() * TAU, index)


func _plane(size: Vector2, at: Vector3, material: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = Vector3(size.x, 0.05, size.y)
	return P.mount(self, mesh, material, at)
