extends SubViewportContainer
## Dragones semitransparentes que sobrevuelan el mapa del atlas para darle vida.
## Se dibujan en un SubViewport transparente a resolución completa con suavizado, por encima del mapa y
## por debajo de los marcadores, y no capturan el ratón. Modelos propios del proyecto.

const SHOWCASE := preload("res://scripts/dragon_showcase.gd")
## Dragón, arma de la jinete, centro y radios de su órbita (en el plano del mapa), fase y
## velocidad angular. Las órbitas cruzan el mapa sin quedarse encima del panel.
const FLIGHTS := [
	[&"cobre", &"guitarra", Vector2(-3.0, -1.0), Vector2(14.0, 6.5), 0.0, 0.16],
	[&"jade", &"martillo", Vector2(4.0, 1.5), Vector2(11.0, 7.0), 2.1, -0.13],
	[&"sentinela", &"", Vector2(0.5, 0.5), Vector2(17.0, 8.0), 4.0, 0.1],
	[&"onix", &"ascua", Vector2(-1.5, 2.5), Vector2(15.0, 5.0), 5.3, -0.09],
	[&"tifon", &"martillo", Vector2(2.0, -2.0), Vector2(12.0, 6.0), 3.1, 0.12],
	[&"carpa", &"tridente", Vector2(-4.0, 3.5), Vector2(9.0, 4.5), 0.7, 0.15],
]
const ALPHA := 0.6

var port := SubViewport.new()
var flyers: Array[Node3D] = []
var clock := 0.0


func _ready() -> void:
	name = "Vuelo"
	stretch = true
	# Resolución completa y suavizado: a media resolución los dragones se veían borrosos.
	stretch_shrink = 1
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	modulate = Color(1, 1, 1, ALPHA)
	port.transparent_bg = true
	port.own_world_3d = true
	port.msaa_3d = Viewport.MSAA_4X
	add_child(port)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	# Vista cenital: unos 22 m de alto de mapa; los dragones miden ~5 m de envergadura.
	camera.size = 22.0
	# Inclinada 60°: se ven el lomo, las alas y la jinete, no solo la silueta.
	camera.rotation.x = -PI / 3.0
	camera.position = Vector3(0, 40 * sin(PI / 3.0), 40 * cos(PI / 3.0))
	port.add_child(camera)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-1.0, 0.6, 0)
	sun.light_energy = 1.3
	port.add_child(sun)
	var env := Environment.new()
	env.background_mode = Environment.BG_CLEAR_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.8, 0.82, 0.9)
	env.ambient_light_energy = 0.6
	var world := WorldEnvironment.new()
	world.environment = env
	port.add_child(world)
	for flight in FLIGHTS:
		var model := SHOWCASE.flying(flight[0], flight[1])
		if model == null:
			continue
		model.scale = Vector3.ONE * 1.1
		port.add_child(model)
		flyers.append(model)
	_place(0.0)


func _process(delta: float) -> void:
	clock += delta
	_place(delta)


func _place(_delta: float) -> void:
	for i in flyers.size():
		var flight: Array = FLIGHTS[i]
		var angle: float = flight[4] + clock * flight[5]
		var center: Vector2 = flight[2]
		var radius: Vector2 = flight[3]
		var at := Vector3(center.x + cos(angle) * radius.x, 0.0, center.y + sin(angle) * radius.y)
		# Mira en la dirección de vuelo (tangente de la elipse).
		var heading := Vector2(-sin(angle) * radius.x, cos(angle) * radius.y) * signf(flight[5])
		flyers[i].position = at
		flyers[i].rotation = Vector3(0, atan2(heading.x, heading.y), sin(clock * 1.3 + i) * 0.12)
