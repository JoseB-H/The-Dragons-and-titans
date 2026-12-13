extends Node3D
## Escenario de Mire Bog: claro de barro y musgo en medio de un pantano, con árboles
## retorcidos, juncos, charcas y la choza de la aldea. Misión del prototipo (no existe en el
## original): diseño propio. Modelos de tools/art/build_pantano.py. Pensado para ser barato:
## texturas horneadas, sin shaders procedurales ni resplandor. Solo decoración, sin colisiones.

const P := preload("res://scripts/pg_props.gd")
const TREES := [preload("res://assets/pantano/arbol_pantano_a.glb"), preload("res://assets/pantano/arbol_pantano_b.glb")]
const REEDS := preload("res://assets/pantano/juncos.glb")
const HUT := preload("res://assets/pantano/choza.glb")
const HALF := 12.0
## Choza de la aldea, en la esquina junto al punto de regreso (VILLAGE = -8, 8).
const HUT_AT := Vector3(-10.6, 0, 10.6)
## Charcas dentro del claro: lejos de la aldea, la arboleda y el centro.
const POOLS := [Vector3(5.5, 0, 6.0), Vector3(-6.5, 0, -4.5), Vector3(8.0, 0, 1.5), Vector3(-2.0, 0, -8.5)]

var random := RandomNumberGenerator.new()


func _ready() -> void:
	random.seed = 4242
	var ground := get_parent().get_node_or_null("Ground") as Node3D
	if ground != null:
		ground.hide()
	_environment()
	_ground()
	_pools()
	_trees()
	_village()


func _environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("2e3a33")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.7, 0.78, 0.7)
	env.ambient_light_energy = 0.35
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 0.9
	env.fog_enabled = true
	env.fog_light_color = Color(0.42, 0.5, 0.44)
	env.fog_density = 0.012
	P.apply_environment(self, env)


func _ground() -> void:
	var mud := StandardMaterial3D.new()
	mud.albedo_texture = preload("res://assets/pantano/lodo_albedo.png")
	mud.uv1_scale = Vector3(3, 3, 1)
	mud.roughness = 0.95
	var plane := PlaneMesh.new()
	plane.size = Vector2(HALF * 2.0, HALF * 2.0)
	P.mount(self, plane, mud, Vector3.ZERO).name = "Claro"
	# Agua quieta alrededor del claro.
	var water := StandardMaterial3D.new()
	water.albedo_color = Color("1d2c27")
	water.roughness = 0.25
	var lake := PlaneMesh.new()
	lake.size = Vector2(120, 120)
	var surface := P.mount(self, lake, water, Vector3(0, -0.25, 0))
	surface.name = "Agua"
	surface.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Orilla: talud de barro bajo el borde del claro.
	P.slab(self, Vector3(0, -0.2, 0), Vector3(HALF * 2.0 + 0.8, 0.38, HALF * 2.0 + 0.8), P.solid(Color("3a3226")))
	# Islotes de barro bajo los árboles del corro.
	for index in 9:
		var angle := TAU * index / 9.0
		if (Vector3(cos(angle), 0, sin(angle)) * 16.2).distance_to(HUT_AT) < 7.0:
			continue
		P.mount(self, P.cylinder(3.2, 3.6, 0.4, 14), P.solid(Color("3d3527")), Vector3(cos(angle), 0, sin(angle)) * 16.2 + Vector3.DOWN * 0.18)


func _pools() -> void:
	var water := StandardMaterial3D.new()
	water.albedo_color = Color("22342e")
	water.roughness = 0.2
	for at in POOLS:
		var radius := random.randf_range(1.2, 1.8)
		var pool := P.mount(self, P.cylinder(radius, radius, 0.02, 24), water, at + Vector3.UP * 0.012)
		pool.scale = Vector3(1.0, 1.0, random.randf_range(0.6, 0.9))
		pool.rotation.y = random.randf() * TAU
		pool.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for k in 2:
			var angle := random.randf() * TAU
			_place(REEDS, at + Vector3(cos(angle), 0, sin(angle)) * (radius + 0.2), random.randf_range(0.8, 1.1))


func _trees() -> void:
	# Corro de árboles retorcidos en el agua, lejos del límite jugable (±10): con la cámara
	# isométrica, las copas de un árbol a 12-13 m tapaban al jugador en la aldea.
	for index in 18:
		var angle := TAU * index / 18.0 + random.randf_range(-0.08, 0.08)
		var reach := random.randf_range(15.5, 17.0)
		var at := Vector3(cos(angle) * reach, 0, sin(angle) * reach)
		if at.distance_to(HUT_AT) < 7.0:
			continue  # la choza de la aldea debe verse
		_place(TREES[index % 2], at, random.randf_range(0.9, 1.2))
	for index in 10:
		var angle := random.randf() * TAU
		_place(REEDS, Vector3(cos(angle), 0, sin(angle)) * random.randf_range(10.6, 11.6), random.randf_range(0.9, 1.3))


func _village() -> void:
	# Choza de la aldea en la esquina, junto al punto de regreso (VILLAGE = -8, 8).
	var hut := _place(HUT, HUT_AT, 1.0)
	hut.rotation.y = -PI * 0.25


func _place(scene: PackedScene, at: Vector3, size: float) -> Node3D:
	var piece: Node3D = scene.instantiate()
	piece.position = at
	piece.rotation.y = random.randf() * TAU
	piece.scale = Vector3.ONE * size
	add_child(piece)
	return piece
