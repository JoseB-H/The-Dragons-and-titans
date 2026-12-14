extends Control
## Pantalla de carga: al abrir el juego y al entrar en una modalidad. Carga la escena de
## destino en segundo plano (ResourceLoader por hilos) mientras muestra el título, el
## nombre del destino, una barra de progreso, un consejo y un dragón que vuela.
## Arte y textos propios del proyecto.

const KIT := preload("res://scripts/hud_kit.gd")
const SHOWCASE := preload("res://scripts/dragon_showcase.gd")
const MENU := "res://scenes/world_menu.tscn"
## Tiempo mínimo en pantalla: evita un parpadeo cuando la escena ya estaba en caché.
const MIN_TIME := 0.6
const TIPS := [
	"Q o clic izquierdo: ataque principal. W: ataque secundario. E y R: las dos habilidades del arma.",
	"Clic derecho o Shift vuela hacia el cursor; Espacio retrocede.",
	"D cura (Rejuvenate) y F abre un portal a tu base (Recall). Puedes cambiarlos en «Dragones y equipo».",
	"Cuando subes de nivel, gasta el punto con los botones + o con las teclas 1 a 5.",
	"En el MOBA, cada obelisco destruido arranca un trozo del escudo de la jaula rival.",
	"Deposita el oro en el tesoro: te sube de nivel y acerca al Titán del Caos.",
	"En Capture Points, cada bastión tuyo enciende un portal en tu base.",
	"En Halvalas, el tesoro limpia los efectos de control: vuelve a él si te aturden.",
	"Llevas un tope de oro encima: deposítalo en el tesoro antes de que se llene la bolsa.",
]

static var target := MENU
static var caption := ""

var bar := ProgressBar.new()
var status := Label.new()
var elapsed := 0.0
var requested := false
var flyer: Node3D


## Cambia a la pantalla de carga y desde ahí a `path`.
static func go(tree: SceneTree, path: String, title: String = "") -> void:
	target = path
	caption = title
	tree.change_scene_to_file("res://scenes/loading.tscn")


func _ready() -> void:
	var background := TextureRect.new()
	background.texture = preload("res://assets/menu/atlas.jpg")
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	background.modulate = Color(0.32, 0.32, 0.36)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	var veil := ColorRect.new()
	veil.color = Color(0.03, 0.03, 0.05, 0.55)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(veil)
	_add_flyer()
	var column := VBoxContainer.new()
	column.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	column.custom_minimum_size = Vector2(620, 0)
	column.position -= Vector2(310, 40)
	column.add_theme_constant_override("separation", 12)
	add_child(column)
	var title := Label.new()
	title.text = "Dragons and Titans"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", KIT.FONT)
	title.add_theme_font_size_override("font_size", 46)
	title.add_theme_color_override("font_color", KIT.GOLD_TEXT)
	title.add_theme_constant_override("outline_size", 10)
	title.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	column.add_child(title)
	status.text = ("Entrando en %s" % caption) if caption != "" else "Preparando el atlas de los reinos"
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.add_theme_font_override("font", KIT.FONT)
	status.add_theme_font_size_override("font_size", 20)
	status.add_theme_color_override("font_color", KIT.BRONZE_LIGHT)
	column.add_child(status)
	bar.custom_minimum_size = Vector2(620, 14)
	bar.show_percentage = false
	bar.max_value = 1.0
	var back := StyleBoxFlat.new()
	back.bg_color = Color(0.05, 0.05, 0.06, 0.9)
	back.border_color = KIT.BRONZE_DARK
	back.set_border_width_all(1)
	back.set_corner_radius_all(3)
	var fill := StyleBoxFlat.new()
	fill.bg_color = KIT.BRONZE
	fill.set_corner_radius_all(3)
	bar.add_theme_stylebox_override("background", back)
	bar.add_theme_stylebox_override("fill", fill)
	column.add_child(bar)
	var tip := Label.new()
	tip.name = "Consejo"
	tip.text = TIPS[randi() % TIPS.size()]
	tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tip.add_theme_color_override("font_color", Color(0.9, 0.88, 0.82, 0.85))
	column.add_child(tip)


func _add_flyer() -> void:
	# Un dragón semitransparente cruza la pantalla mientras carga.
	var view := SubViewportContainer.new()
	view.stretch = true
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	view.modulate = Color(1, 1, 1, 0.5)
	add_child(view)
	var port := SubViewport.new()
	port.transparent_bg = true
	port.own_world_3d = true
	view.add_child(port)
	var camera := Camera3D.new()
	camera.position = Vector3(0, 1.0, 9.0)
	camera.fov = 45
	port.add_child(camera)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.8, 0.5, 0)
	sun.light_energy = 1.2
	port.add_child(sun)
	flyer = SHOWCASE.flying(&"cobre", &"guitarra")
	if flyer != null:
		port.add_child(flyer)
		flyer.position = Vector3(-14, 2.6, -6)
		flyer.rotation.y = -PI * 0.5
		flyer.scale = Vector3.ONE * 0.7


func _process(delta: float) -> void:
	elapsed += delta
	if flyer != null:
		flyer.position.x = wrapf(-14.0 + elapsed * 5.0, -14.0, 14.0)
		flyer.position.y = 2.6 + sin(elapsed * 1.7) * 0.3
	if not requested:
		requested = ResourceLoader.load_threaded_request(target) == OK
		if not requested:
			get_tree().change_scene_to_file(target)
			return
	var progress := []
	var state := ResourceLoader.load_threaded_get_status(target, progress)
	if not progress.is_empty():
		bar.value = maxf(bar.value, float(progress[0]))
	if state == ResourceLoader.THREAD_LOAD_LOADED and elapsed >= MIN_TIME:
		bar.value = 1.0
		var scene := ResourceLoader.load_threaded_get(target) as PackedScene
		caption = ""
		get_tree().change_scene_to_packed(scene)
	elif state == ResourceLoader.THREAD_LOAD_FAILED or state == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
		status.text = "No se pudo cargar %s" % target
		set_process(false)
