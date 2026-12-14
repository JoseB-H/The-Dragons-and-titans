extends RefCounted
## Retratos del HUD hechos con el modelo 3D de cada dragón: cabeza de tres cuartos sobre
## fondo transparente, como el «pequeño logotipo» del dragón en la barra del original.
## Se renderizan una vez en un SubViewport propio, se copian a una textura y el viewport
## se libera. Sin GPU (pruebas sin ventana) no hay imagen y el HUD usa el dibujo vectorial.

const PRESENTATION := preload("res://scripts/dragon_presentation.gd")
const SIZE := 128
## Centro de la cara en reposo (común a los cuatro modelos): el dragón mira hacia −Z y la
## punta del hocico llega a z = −1,85.
const FACE := Vector3(0.0, 0.3, -1.5)
## Tifón (serpiente) tiene la cabeza más adelantada y alta que los dragones alados.
const FACES := {&"tifon": Vector3(0.0, 0.4, -1.78), &"carpa": Vector3(0.0, 0.32, -1.62)}

static var _textures := {}
static var _pending := {}


## Textura del retrato o null mientras se renderiza (o si no hay GPU).
static func texture(kind: StringName, host: Node) -> Texture2D:
	if _textures.has(kind):
		return _textures[kind]
	if not _pending.has(kind) and host != null and host.is_inside_tree() and PRESENTATION.MODELS.has(kind):
		_pending[kind] = true
		_render(kind, host.get_tree())
	return null


static func _render(kind: StringName, tree: SceneTree) -> void:
	if DisplayServer.get_name() == "headless":
		_textures[kind] = null
		return
	var viewport := SubViewport.new()
	viewport.name = "Retrato_%s" % kind
	viewport.size = Vector2i(SIZE, SIZE)
	viewport.transparent_bg = true
	viewport.own_world_3d = true
	viewport.msaa_3d = Viewport.MSAA_4X
	# No se dibuja hasta que el esqueleto haya subido su pose: si el HUD lo pide desde
	# _draw(), el render del mismo fotograma vería los huesos sin actualizar.
	viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	tree.root.add_child(viewport)
	PRESENTATION.polish(kind)
	var model: Node3D = PRESENTATION.MODELS[kind].instantiate()
	viewport.add_child(model)
	var key := DirectionalLight3D.new()
	key.light_energy = 1.4
	key.rotation_degrees = Vector3(-35, 40, 0)
	viewport.add_child(key)
	var fill := DirectionalLight3D.new()
	fill.light_energy = 0.55
	fill.light_color = Color(0.7, 0.8, 1.0)
	fill.rotation_degrees = Vector3(-10, -140, 0)
	viewport.add_child(fill)
	var environment := WorldEnvironment.new()
	environment.environment = Environment.new()
	environment.environment.background_mode = Environment.BG_CLEAR_COLOR
	environment.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.environment.ambient_light_color = Color(0.55, 0.5, 0.45)
	environment.environment.ambient_light_energy = 0.7
	viewport.add_child(environment)
	var camera := Camera3D.new()
	camera.fov = 30.0
	viewport.add_child(camera)
	var face: Vector3 = FACES.get(kind, FACE)
	camera.look_at_from_position(face + Vector3(1.25, 0.5, -1.05), face)
	camera.current = true
	await tree.process_frame
	await tree.process_frame
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var image := viewport.get_texture().get_image()
	if image != null and not image.is_empty():
		_textures[kind] = ImageTexture.create_from_image(image)
	else:
		_textures[kind] = null
	viewport.queue_free()
