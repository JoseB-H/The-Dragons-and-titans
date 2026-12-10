extends Node3D
## Escenario de la Arena de vuelo y del Santuario: plaza de adoquín sobre una isla de roca
## flotante, con pretil almenado, medallón central, pilares rotos en las esquinas y mar de
## nubes debajo. Reutiliza el kit de Proving Grounds (diseño del proyecto; estos dos modos
## son del prototipo y no existen en el original). Solo es decoración: no crea cuerpos ni
## áreas de colisión. El borde jugable (±10) se marca con una franja dorada a ras del suelo.

const P := preload("res://scripts/pg_props.gd")
const STONE := preload("res://assets/pg/stone.gdshader")

## Medio ancho (x) y medio fondo (z) de la plaza y del área jugable. La Arena y el
## Santuario usan 12 × 12 y ±10; el duelo LAN los amplía antes de añadir el nodo.
var half := Vector2(12.0, 12.0)
var play_half := Vector2(10.0, 10.0)

var random := RandomNumberGenerator.new()


func _ready() -> void:
	random.seed = 7331
	var ground := get_parent().get_node_or_null("Ground") as Node3D
	if ground != null:
		ground.hide()
	_environment()
	_island()
	_rim()
	_corners()
	_sky()


func _environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("3b4556")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.72, 0.74, 0.8)
	env.ambient_light_energy = 0.3
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 0.85
	# Sin resplandor: en esta plaza casi nada brilla y el desenfoque es lo más caro del
	# fotograma con renderizado por software (las pruebas de ventana recorren esta escena).
	env.glow_enabled = false
	env.fog_enabled = true
	env.fog_light_color = Color(0.45, 0.5, 0.58)
	env.fog_density = 0.002
	P.apply_environment(self, env)


func _island() -> void:
	# Adoquín horneado en un plano con UV propias (sin triplanar): el suelo llena la pantalla
	# y el shader procedural costaba varias veces más por fotograma.
	var plaza_mesh := PlaneMesh.new()
	plaza_mesh.size = half * 2.0
	# Teselas de 4 m en cada eje.
	P.mount(self, plaza_mesh, P.cobble_baked(half * 2.0 / 4.0), Vector3.ZERO).name = "Plaza"
	P.slab(self, Vector3(0, -0.15, 0), Vector3(half.x * 2.0, 0.3, half.y * 2.0), P.solid(Color("5f574a")))
	var body := P.shader(STONE, {"blocks": 1.0, "block_size": 0.9, "base": Color("857a62")})
	P.slab(self, Vector3(0, -2.2, 0), Vector3(half.x * 2.0 + 0.6, 4.0, half.y * 2.0 + 0.6), body)
	# Raíz de roca que cuelga bajo la isla.
	var rock := P.rock_material(Color("2a2620"), Color("5d5242"), Color("8f8366"))
	for index in 9:
		var angle := TAU * index / 9.0 + random.randf_range(-0.2, 0.2)
		var reach := random.randf_range(3.0, 9.0)
		P.boulder(self, Vector3(cos(angle) * reach, -5.5 - random.randf_range(0.0, 2.5), sin(angle) * reach),
			Vector3(5.5, 6.0, 5.0) * random.randf_range(0.7, 1.1), rock, random.randf() * TAU).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	P.boulder(self, Vector3(0, -9.0, 0), Vector3(7.0, 8.0, 7.0), rock, 0.4).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Medallón central: anillo de sillares a ras del suelo (el centro queda libre).
	var ashlar := P.solid(Color("b3a585"), 0.0, 0.85)
	var block := BoxMesh.new()
	block.size = Vector3(0.42, 0.05, 0.9)
	for index in 24:
		var angle := TAU * index / 24.0
		var stone := P.mount(self, block, ashlar, Vector3(sin(angle) * 3.4, 0.02, cos(angle) * 3.4))
		stone.rotation.y = angle
	# Franja dorada: límite de centros jugable.
	var gold := P.solid(Color("b58a3a"), 0.6, 0.35)
	for side in [-1.0, 1.0]:
		P.slab(self, Vector3(side * play_half.x, 0.01, 0), Vector3(0.12, 0.03, play_half.y * 2.0 + 0.12), gold)
		P.slab(self, Vector3(0, 0.01, side * play_half.y), Vector3(play_half.x * 2.0 + 0.12, 0.03, 0.12), gold)


func _rim() -> void:
	# Pretil bajo con almenas; deja una abertura en el centro de cada lado.
	var wall := P.shader(STONE, {"blocks": 1.0, "block_size": 0.5, "base": Color("b0a283")})
	for side in [-1.0, 1.0]:
		for along in [-1.0, 1.0]:
			# Muros a lo largo de z (lados ±x) y de x (lados ±z); cada lado, dos tramos.
			var mid_z: float = along * half.y * 0.55
			var len_z: float = half.y * 0.75
			var mid_x: float = along * half.x * 0.55
			var len_x: float = half.x * 0.75
			P.slab(self, Vector3(side * (half.x - 0.3), 0.25, mid_z), Vector3(0.6, 0.5, len_z), wall)
			P.slab(self, Vector3(mid_x, 0.25, side * (half.y - 0.3)), Vector3(len_x, 0.5, 0.6), wall)
			for step in 4:
				var t: float = (step + 0.5) / 4.0 - 0.5
				P.slab(self, Vector3(side * (half.x - 0.3), 0.7, mid_z + t * len_z), Vector3(0.66, 0.4, 0.9), wall)
				P.slab(self, Vector3(mid_x + t * len_x, 0.7, side * (half.y - 0.3)), Vector3(0.9, 0.4, 0.66), wall)


func _corners() -> void:
	# Pilares rotos en las esquinas, fuera de los centros y de la envergadura del jugador.
	var column := P.shader(STONE, {"blocks": 1.0, "block_size": 0.45, "base": Color("a89a7c")})
	var cap := P.shader(STONE, {"blocks": 1.0, "block_size": 0.35, "base": Color("c2b593")})
	for x in [-half.x, half.x]:
		for z in [-half.y, half.y]:
			var root := Node3D.new()
			root.position = Vector3(x, 0, z)
			add_child(root)
			P.mount(root, P.cylinder(1.25, 1.4, 0.5, 16), cap, Vector3.UP * 0.25)
			var height := random.randf_range(2.2, 3.6)
			P.mount(root, P.cylinder(0.75, 0.85, height, 16), column, Vector3.UP * (0.5 + height * 0.5))
			var top := P.mount(root, P.cylinder(0.95, 0.8, 0.35, 16), cap, Vector3.UP * (0.6 + height))
			top.rotation = Vector3(random.randf_range(-0.2, 0.2), 0, random.randf_range(-0.2, 0.2))


func _sky() -> void:
	# Sin mar de nubes procedural (costaba ~20 % del fotograma con renderizado por software):
	# el fondo azul gris del entorno hace de cielo.
	# Islotes que flotan alrededor, siempre fuera de la plaza.
	var rock := P.rock_material(Color("302b21"), Color("6e5f42"), Color("a39474"), 0.35)
	for index in 14:
		var angle := TAU * index / 14.0 + random.randf_range(-0.15, 0.15)
		var radius := random.randf_range(17.0, 26.0)
		var size := random.randf_range(1.2, 3.2)
		P.boulder(self, Vector3(cos(angle) * radius, random.randf_range(-6.0, -1.0), sin(angle) * radius),
			Vector3(size * 1.3, size, size * 1.2), rock, random.randf() * TAU).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
