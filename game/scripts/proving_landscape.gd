extends Node3D
## Escenario de Proving Grounds según el original (video A, 4:30–11:10):
## plaza aliada de medallones y canales → acantilado sobre un mar de nubes →
## obelisco y rocas flotantes → isla del santuario → meseta de lava con la jaula.
## El dragón vuela a y = 1.5; las superficies quedan por debajo.
## Forma y paleta recreadas con recursos propios (docs/referencia/REFERENCIA_ORIGINAL.md).

const P := preload("res://scripts/pg_props.gd")
const FACADE := preload("res://assets/pg/modelos/fachada.glb")
const DOME_TOWER := preload("res://assets/pg/modelos/torre_cupula.glb")
const CLOUDS := preload("res://assets/pg/clouds.gdshader")
const WATER := preload("res://assets/pg/water.gdshader")
const LAVA := preload("res://assets/pg/lava.gdshader")
const COBBLE := preload("res://assets/pg/cobble.gdshader")
const STONE := preload("res://assets/pg/stone.gdshader")

const PLAZA_TOP := -1.0
const WATER_Y := -1.55
const PLAZA_END := -25.0
const CLOUD_Y := -14.0
## Columnas de humo que suben de las nubes, fuera de la plaza y de la ruta de vuelo.
## Gárgolas con cabeza de dragón en el borde de la plaza (video A 6:40), lejos de la ruta.
const GARGOYLE_SPOTS := [-21.0, -12.5, 12.5, 21.0]
const GARGOYLE := preload("res://assets/pg/modelos/gargola.glb")
## Media anchura del río de lava de la base enemiga; el resto es explanada de losas.
const LAVA_RIVER := 9.0
const SMOKE_SPOTS := [Vector3(-13.0, CLOUD_Y, 7.0), Vector3(-5.0, CLOUD_Y, -11.0), Vector3(9.0, CLOUD_Y, 13.0)]

var random := RandomNumberGenerator.new()


func _ready() -> void:
	random.seed = 7120
	_environment()
	_clouds()
	_smoke_columns()
	_gargoyles()
	_plaza()
	_sky_rocks()
	_shrine_isle()
	_lava_plateau()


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
	_plane(Vector2(260, 160), Vector3(0, CLOUD_Y, 0), P.shader(CLOUDS))
	var wisps := P.shader(CLOUDS, {"wisp": 1.0, "scale": 0.07, "drift": 0.03, "high": Color(0.80, 0.84, 0.90)})
	_plane(Vector2(220, 140), Vector3(0, -7.5, 0), wisps)


## Columnas de humo blanco que suben del mar de nubes junto al borde de la plaza, como en
## el video A del original (6:40). Partículas por CPU, pocas y grandes, sin sombra.
## Cabezas de dragón de piedra que asoman del acantilado de la plaza y echan un chorro de
## bruma blanca que cae al vacío (video A 6:40). Modelo de tools/art/build_gargola.py.
func _gargoyles() -> void:
	var stone := P.rock_material(Color("1e1c1a"), Color("3d3833"), Color("6a6056"), 0.0, 0.0)
	var puff := GradientTexture2D.new()
	puff.fill = GradientTexture2D.FILL_RADIAL
	puff.fill_from = Vector2(0.5, 0.5)
	puff.fill_to = Vector2(1.0, 0.5)
	var fade := Gradient.new()
	fade.set_color(0, Color(1, 1, 1, 0.55))
	fade.set_color(1, Color(1, 1, 1, 0.0))
	puff.gradient = fade
	var material := StandardMaterial3D.new()
	material.albedo_texture = puff
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	material.vertex_color_use_as_albedo = true
	material.albedo_color = Color(0.95, 0.96, 0.98)
	var quad := QuadMesh.new()
	quad.size = Vector2(1.7, 1.7)
	quad.material = material
	var grow := Curve.new()
	grow.add_point(Vector2(0, 0.5))
	grow.add_point(Vector2(1, 3.2))
	var alpha := Gradient.new()
	alpha.set_color(0, Color(1, 1, 1, 0.95))
	alpha.set_color(1, Color(1, 1, 1, 0))
	for index in GARGOYLE_SPOTS.size():
		var head: Node3D = GARGOYLE.instantiate()
		head.name = "GargolaPlaza%d" % index
		head.position = Vector3(PLAZA_END + 0.3, PLAZA_TOP - 1.5, GARGOYLE_SPOTS[index])
		head.scale = Vector3.ONE * 1.3
		add_child(head)
		P.override_materials(head, {"Piedra": stone})
		var stream := CPUParticles3D.new()
		stream.name = "Chorro%d" % index
		stream.mesh = quad
		stream.amount = 70
		stream.lifetime = 3.0
		stream.preprocess = 3.0
		stream.position = head.position + Vector3(2.6, -0.1, 0)
		stream.direction = Vector3(1.0, -0.5, 0.0)
		stream.spread = 9.0
		stream.initial_velocity_min = 2.4
		stream.initial_velocity_max = 3.2
		stream.gravity = Vector3(0, -3.5, 0)
		stream.scale_amount_curve = grow
		stream.color_ramp = alpha
		stream.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(stream)


func _smoke_columns() -> void:
	var puff := GradientTexture2D.new()
	puff.fill = GradientTexture2D.FILL_RADIAL
	puff.fill_from = Vector2(0.5, 0.5)
	puff.fill_to = Vector2(1.0, 0.5)
	var fade := Gradient.new()
	fade.set_color(0, Color(1, 1, 1, 0.55))
	fade.set_color(1, Color(1, 1, 1, 0.0))
	puff.gradient = fade
	var material := StandardMaterial3D.new()
	material.albedo_texture = puff
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	material.vertex_color_use_as_albedo = true
	material.albedo_color = Color(0.92, 0.94, 0.97)
	var quad := QuadMesh.new()
	quad.size = Vector2(7, 7)
	quad.material = material
	var grow := Curve.new()
	grow.add_point(Vector2(0, 0.5))
	grow.add_point(Vector2(1, 1.6))
	var alpha := Gradient.new()
	alpha.set_color(0, Color(1, 1, 1, 0))
	alpha.add_point(0.2, Color(1, 1, 1, 0.9))
	alpha.set_color(alpha.get_point_count() - 1, Color(1, 1, 1, 0))
	for index in SMOKE_SPOTS.size():
		var at: Vector3 = SMOKE_SPOTS[index]
		var smoke := CPUParticles3D.new()
		smoke.name = "Humo%d" % index
		smoke.mesh = quad
		smoke.amount = 18
		smoke.lifetime = 9.0
		smoke.preprocess = 9.0
		smoke.direction = Vector3.UP
		smoke.spread = 8.0
		smoke.gravity = Vector3(0.25, 0.0, 0.0)
		# Sube como mucho 13,5 m: se queda por debajo del plano de vuelo y no tapa la partida.
		smoke.initial_velocity_min = 1.1
		smoke.initial_velocity_max = 1.5
		smoke.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
		smoke.emission_sphere_radius = 1.5
		smoke.scale_amount_curve = grow
		smoke.color_ramp = alpha
		smoke.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		smoke.position = at
		add_child(smoke)


func _plaza() -> void:
	# Agua de los canales bajo toda la plaza.
	var water := _plane(Vector2(34, 60), Vector3(-42.0, WATER_Y, 0), P.shader(WATER))
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Cuerpo de la plaza que cae hacia las nubes (acantilado frontal y laterales).
	var cliff := P.rock_material(Color("2a2620"), Color("5d5242"), Color("8f8366"), 0.0, 0.35)
	P.slab(self, Vector3(-42.0, -9.0, 0), Vector3(34, 14.8, 60), P.shader(STONE, {"blocks": 1.0, "block_size": 1.4, "base": Color("a0957a")}))
	for z in range(-28, 30, 4):
		P.boulder(self, Vector3(PLAZA_END + random.randf_range(-0.4, 0.6), -7.0 + random.randf_range(-1.5, 1.5), z), Vector3(2.6, 6.0, 2.8), cliff, random.randf() * TAU)
	# Pasarelas de piedra clara entre medallones (eje principal y diagonales).
	var walk := P.shader(STONE, {"blocks": 1.0, "block_size": 0.55, "base": Color("b2ad99")})
	P.slab(self, Vector3(-37.0, PLAZA_TOP - 0.45, 0), Vector3(24, 0.9, 2.2), walk)
	for z in [-8.5, 8.5]:
		P.slab(self, Vector3(-36.0, PLAZA_TOP - 0.45, z), Vector3(20, 0.9, 1.6), walk)
	for x in [-44.0, -36.0, -29.0]:
		P.slab(self, Vector3(x, PLAZA_TOP - 0.45, 0), Vector3(1.6, 0.9, 19), walk)
	# Medallones de adoquín en anillos; el del tesoro y el de la jaula, más grandes.
	var spots := [
		Vector3(-42, 0, 0), Vector3(-34, 0, 0), Vector3(-28.5, 0, 0),
		Vector3(-44, 0, -8.5), Vector3(-36, 0, -8.5), Vector3(-29, 0, -8.5),
		Vector3(-44, 0, 8.5), Vector3(-36, 0, 8.5), Vector3(-29, 0, 8.5),
		Vector3(-32, 0, -4.5), Vector3(-32, 0, 4.5), Vector3(-39.5, 0, -4.5), Vector3(-39.5, 0, 4.5),
	]
	for index in range(spots.size()):
		var radius := 3.4 if index < 2 else (2.6 if index < 9 else 1.6)
		P.medallion(self, spots[index], radius, PLAZA_TOP)
	# Fachadas de arenisca y torres con cúpula al norte y al sur, como en la base original.
	# Modelos de Blender (tools/art/build_base_pg.py): fachada con ventanas de arco, almenas y
	# contrafuertes; torre con tambor de pilastras y cúpula verde de 12 nervios.
	for side in [-1.0, 1.0]:
		var facade: Node3D = FACADE.instantiate()
		facade.position = Vector3(-40.0, PLAZA_TOP - 0.5, side * 17.0)
		add_child(facade)
		for spot in [[Vector3(-46.5, 0, side * 12.0), 3.6], [Vector3(-31.0, 0, side * 14.5), 2.4]]:
			var tower: Node3D = DOME_TOWER.instantiate()
			tower.position = Vector3(spot[0].x, PLAZA_TOP, spot[0].z)
			tower.scale = Vector3.ONE * (spot[1] / 3.0)
			tower.rotation.y = side * 0.4 + spot[1]  # giro fijo: las ventanas no se alinean entre torres
			add_child(tower)
	# Tesoro y torretas aliadas.
	P.hoard(self, Vector3(-34.0, 0, 0), PLAZA_TOP)
	P.ground_label(self, "Hoard", Vector3(-34.0, PLAZA_TOP + 0.08, 4.2), 1.1)
	P.ground_label(self, "Titan Cage", Vector3(-42.0, PLAZA_TOP + 0.08, 4.4), 1.1)
	for z in [-5.5, 5.5]:
		P.turret_drum(self, Vector3(-27.5, 0, z), PLAZA_TOP)


func _sky_rocks() -> void:
	# Roca oscura y facetada, como los peñascos del video A (8:30); sin relieve en el
	# sombreador porque las caras son planas.
	var rock := P.rock_material(Color("121214"), Color("29272a"), Color("4d4846"), 0.0, 0.0, 1.0)
	var mossy := P.rock_material(Color("151512"), Color("2e2c26"), Color("55503f"), 0.25, 0.0, 1.0)
	# Peñascos flotantes a distintas alturas; los que quedan bajo la ruta, por debajo del vuelo.
	for index in range(34):
		var x := random.randf_range(-23.0, 15.0)
		var z := random.randf_range(-24.0, 24.0)
		var near_route: bool = abs(z) < 9.0
		var y := random.randf_range(-6.5, -2.2) if near_route else random.randf_range(-4.5, 0.5)
		var r := random.randf_range(1.0, 3.2)
		P.floating_rock(self, Vector3(x, y, z), Vector3(r, r * random.randf_range(0.7, 1.0), r * random.randf_range(0.8, 1.1)), rock if index % 3 else mossy, random.randf() * TAU, index)
	P.ground_label(self, "Obelisk", Vector3(-12.0, -0.95, 3.4), 1.0)


func _shrine_isle() -> void:
	var dark := P.rock_material(Color("120d0a"), Color("2c1a1d"), Color("4a3a36"), 0.0, 0.3)
	P.boulder(self, Vector3(22.0, -2.4, 0), Vector3(9.5, 1.8, 9.0), dark)
	P.pillar(self, Vector3(22.0, 0, 0), -2.0, 12.0, 7.0, dark)
	for z in [-4.0, 4.0]:
		P.boulder(self, Vector3(20.0, -1.6, z), Vector3(1.8, 0.9, 1.8), dark)
	P.ground_label(self, "Shrine", Vector3(25.0, -0.85, 3.6), 1.0)


func _lava_plateau() -> void:
	var basalt := P.rock_material(Color("160d0f"), Color("2c1a1d"), Color("3d2b2a"), 0.0, 0.4)
	P.slab(self, Vector3(41.0, -8.0, 0), Vector3(20, 14.0, 52), P.rock_material(Color("120a0b"), Color("24161a"), Color("38262a"), 0.0, 0.0))
	# Río de lava con placas de costra por el centro y, a los lados, una explanada de losas
	# oscuras sueltas, como la base enemiga del video A (10:25).
	var lava := _plane(Vector2(17, LAVA_RIVER * 2.0), Vector3(41.0, -0.95, 0), P.shader(LAVA, {"plates": 1.0, "crust": Color("1f1413"), "scale": 0.7, "glow": 2.2}))
	lava.name = "RioLava"
	lava.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var paving := P.shader(COBBLE, {"setts": 1.0, "gaps": 0.18, "cells_per_meter": 0.75,
		"stone_a": Color("181212"), "stone_b": Color("2e2220"), "mortar": Color("0d0909")})
	for side in [-1.0, 1.0]:
		var width := 20.0 - LAVA_RIVER
		var flagstones := _plane(Vector2(17, width), Vector3(41.0, -0.93, side * (LAVA_RIVER + width * 0.5)), paving)
		flagstones.name = "ExplanadaBasalto%d" % (0 if side < 0 else 1)
		# Orilla de piedras de basalto entre el río y la explanada.
		for index in range(9):
			var x := 33.0 + index * 2.0 + random.randf_range(-0.5, 0.5)
			P.boulder(self, Vector3(x, -0.9, side * (LAVA_RIVER + random.randf_range(-0.2, 0.4))), Vector3(random.randf_range(0.8, 1.3), 0.35, random.randf_range(0.6, 1.0)), basalt, random.randf() * TAU)
	# Bordes de roca negra alrededor del río de lava y losas sueltas.
	for index in range(26):
		var side := -1.0 if index % 2 else 1.0
		var x := random.randf_range(31.0, 50.0)
		var z: float = side * random.randf_range(19.5, 25.0)
		P.boulder(self, Vector3(x, -1.0, z), Vector3(random.randf_range(1.6, 3.0), random.randf_range(0.8, 2.4), random.randf_range(1.6, 3.0)), basalt, random.randf() * TAU)
	for index in range(10):
		P.boulder(self, Vector3(random.randf_range(32.0, 49.0), -0.95, random.randf_range(-LAVA_RIVER + 1.0, LAVA_RIVER - 1.0)), Vector3(random.randf_range(0.8, 1.6), 0.25, random.randf_range(0.8, 1.6)), basalt, random.randf() * TAU)
	for x in [31.0, 50.5]:
		P.slab(self, Vector3(x, -1.3, 0), Vector3(1.4, 1.2, 44), basalt)
	var heat := OmniLight3D.new()
	heat.light_color = Color(1.0, 0.3, 0.1)
	heat.light_energy = 1.6
	heat.omni_range = 18.0
	heat.position = Vector3(41.0, 2.0, 0)
	add_child(heat)
	P.ground_label(self, "Titan Cage", Vector3(39.0, -0.85, 4.4), 1.2)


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
