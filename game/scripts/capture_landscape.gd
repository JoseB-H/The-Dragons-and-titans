extends Node3D
## Escenario de Capture Points (Cinco bastiones). Reglas verificadas en la wiki: 5 puntos
## neutrales, 4 torretas por punto capturado, 5 teletransportadores por base y tesoro.
## No hay imágenes del mapa original: la escenografía (islas-bastión sobre nubes, murallas
## almenadas, runas) es del proyecto y reutiliza las piezas del tutorial (provisional).
## Mantiene la interfaz de nether_landscape: `points`, `signs` y `show_rune()`.

const P := preload("res://scripts/pg_props.gd")
const BASE_FACADE := preload("res://assets/pg/modelos/fachada.glb")
const RIVAL_FACADE := preload("res://assets/pg/modelos/fachada_basalto.glb")
const DOME_TOWER := preload("res://assets/pg/modelos/torre_cupula.glb")
const SPIKE_TOWER := preload("res://assets/pg/modelos/torre_puas.glb")
const CLOUDS := preload("res://assets/pg/clouds.gdshader")
const WATER := preload("res://assets/pg/water.gdshader")
const STONE := preload("res://assets/pg/stone.gdshader")
const RUNE := preload("res://assets/pg/rune_disc.gdshader")
const RUNE_COLORS := [Color("5f9c45"), Color("49cff1"), Color("f56749")]

const TOP := -1.0
const CLOUD_Y := -14.0

var points: Array = []
var signs: Array[Label3D] = []
var rune_materials: Array[ShaderMaterial] = []
var random := RandomNumberGenerator.new()


func _ready() -> void:
	random.seed = 5150
	_environment()
	_clouds()
	for index in points.size():
		_bastion(index)
	for side in 2:
		_base(side)
	_sky_rocks()


func _environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("2f3440")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.66, 0.76)
	env.ambient_light_energy = 0.24
	env.tonemap_exposure = 0.8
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
	_plane(Vector2(260, 180), Vector3(0, CLOUD_Y, 0), P.shader(CLOUDS))
	var wisps := P.shader(CLOUDS, {"wisp": 1.0, "scale": 0.07, "drift": 0.03, "high": Color(0.80, 0.84, 0.90)})
	_plane(Vector2(220, 160), Vector3(0, -7.5, 0), wisps)


## Isla-bastión: peñasco flotante, plaza de adoquín, muralla almenada y runa central.
func _bastion(index: int) -> void:
	var center: Vector3 = points[index]
	center.y = 0
	# Peñasco oscuro, facetado y cuarteado, como los del resto del cielo (PR #60 y #62); su
	# punta cuelga bajo la isla. Bajo lo bastante para que la cara abombada no tape la plaza.
	var rock := P.rock_material(Color("151512"), Color("2e2c26"), Color("55503f"), 0.25, 0.0, 1.0)
	P.floating_rock(self, center + Vector3.UP * (TOP - 3.0), Vector3(12.0, 4.2, 12.0), rock, index * 1.3, index)
	P.medallion(self, center, 5.4, TOP, 1.4)
	# Muralla baja con almenas, abierta en cuatro accesos.
	var wall := P.shader(STONE, {"blocks": 1.0, "block_size": 0.5, "base": Color("a89c7d")})
	for step in 24:
		var angle := TAU * step / 24.0
		if step % 6 == 0:
			continue
		var out := Vector3(cos(angle), 0, sin(angle))
		var block := P.slab(self, center + out * 5.9 + Vector3.UP * (TOP + 0.35), Vector3(1.55, 0.7, 0.7), wall)
		block.basis = Basis(Vector3.UP, -angle + PI * 0.5)
		if step % 2 == 0:
			var merlon := P.slab(self, center + out * 5.9 + Vector3.UP * (TOP + 0.95), Vector3(0.6, 0.5, 0.7), wall)
			merlon.basis = block.basis
	# Runa de captura: verde neutral, azul o roja según el dueño.
	P.mount(self, P.cylinder(2.9, 3.1, 0.3, 40), P.shader(STONE, {"blocks": 1.0, "block_size": 0.4, "base": Color("6b6655")}),
		center + Vector3.UP * (TOP + 0.12))
	var rune := P.shader(RUNE, {"radius": 2.7}, true)
	rune_materials.append(rune)
	P.mount(self, P.cylinder(2.7, 2.7, 0.05, 64), rune, center + Vector3.UP * (TOP + 0.3))
	var sign_node := Label3D.new()
	sign_node.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sign_node.font = P.FONT
	sign_node.outline_size = 12
	sign_node.position = center + Vector3.UP * 3.4
	sign_node.pixel_size = 0.012
	add_child(sign_node)
	signs.append(sign_node)
	show_rune(index, 0, 0.0)


## Plaza de base con canal de agua, jaula al fondo y espacio para los cinco portales.
func _base(side: int) -> void:
	var s := -1.0 if side == 0 else 1.0
	var ally := side == 0
	var body := P.shader(STONE, {"blocks": 1.0, "block_size": 1.4, "base": Color("a0957a") if ally else Color("3b2c2a")})
	P.slab(self, Vector3(s * 39.0, -9.0, 0), Vector3(18, 14.8, 26), body)
	var water := _plane(Vector2(18, 26), Vector3(s * 39.0, -1.55, 0),
		P.shader(WATER) if ally else P.shader(WATER, {"deep": Color("16181c"), "shallow": Color("2b2326"), "crest": Color("6a4a3e")}))
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var walk := P.shader(STONE, {"blocks": 1.0, "block_size": 0.55, "base": Color("b2ad99") if ally else Color("5a4a44")})
	P.slab(self, Vector3(s * 37.0, TOP - 0.45, 0), Vector3(3.2, 0.9, 13.0), walk)
	P.slab(self, Vector3(s * 40.0, TOP - 0.45, 0), Vector3(8.0, 0.9, 2.4), walk)
	P.medallion(self, Vector3(s * 40.0, 0, 0), 3.4, TOP)
	# Modelos de tools/art/build_base_pg.py (arenisca y cúpula / basalto y púas).
	for edge in [-1.0, 1.0]:
		var facade: Node3D = (BASE_FACADE if ally else RIVAL_FACADE).instantiate()
		facade.position = Vector3(s * 41.0, TOP - 0.5, edge * 14.5)
		facade.scale = Vector3(12.0 / 22.0, 1.0, 3.0 / 5.0)
		add_child(facade)
		var tower: Node3D = (DOME_TOWER if ally else SPIKE_TOWER).instantiate()
		tower.position = Vector3(s * 46.0, TOP, edge * 10.0)
		tower.scale = Vector3.ONE * (2.4 / 3.0)
		tower.rotation.y = edge * 0.5
		add_child(tower)
	P.ground_label(self, "Titan Cage", Vector3(s * 41.8, TOP + 0.08, 4.3), 1.0)
	# Al pie de la fila de portales, legible desde la cámara (antes cruzaba la fila).
	P.ground_label(self, "Teleporters", Vector3(s * 37.0, TOP + 0.08, 6.6), 0.8)
	for edge in [-1.0, 1.0]:
		var cliff := P.rock_material(Color("2a2620"), Color("5d5242"), Color("8f8366"))
		for z in range(-12, 13, 4):
			P.boulder(self, Vector3(s * 30.0, -7.0 + random.randf_range(-1.0, 1.0), z), Vector3(2.4, 5.5, 2.6), cliff, random.randf() * TAU)


func _sky_rocks() -> void:
	# Peñascos oscuros y facetados, como en Proving Grounds (video A 8:30).
	var sky_rock := P.rock_material(Color("121214"), Color("29272a"), Color("4d4846"), 0.0, 0.0, 1.0)
	for index in range(36):
		var at := Vector3(random.randf_range(-28.0, 28.0), 0, random.randf_range(-26.0, 26.0))
		var near := false
		for point in points:
			near = near or Vector2(at.x - point.x, at.z - point.z).length() < 8.0
		if near:
			continue
		at.y = random.randf_range(-6.0, -1.5)
		var r := random.randf_range(0.8, 2.4)
		P.floating_rock(self, at, Vector3(r, r * 0.8, r), sky_rock, random.randf() * TAU, index)


func show_rune(index: int, owner_id: int, progress: float) -> void:
	var material := rune_materials[index]
	material.set_shader_parameter("rune_color", RUNE_COLORS[owner_id])
	material.set_shader_parameter("lit", 1.0 if owner_id != 0 else absf(progress) * 0.8 + 0.15)
	signs[index].text = "%s · %s %d%%" % [String.chr(65 + index), ["Neutral", "Aliada", "Rival"][owner_id], roundi(absf(progress) * 100)]


func _plane(size: Vector2, at: Vector3, material: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = Vector3(size.x, 0.05, size.y)
	return P.mount(self, mesh, material, at)
