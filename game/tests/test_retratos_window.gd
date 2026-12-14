extends SceneTree
## Retratos del HUD renderizados con el modelo 3D de cada dragón (necesita ventana).
const PORTRAITS := preload("res://scripts/dragon_portraits.gd")
var failures := 0
var checks := 0


func _initialize() -> void:
	run.call_deferred()


func expect(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr(label)


func run() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("Los retratos necesitan ventana.")
		quit(1)
		return
	change_scene_to_file("res://scenes/classic_moba.tscn")
	await scene_changed
	for i in 12:
		await process_frame
	# Pide los retratos que el HUD aún no usó (Ónix puede no estar en el equipo) y espera.
	for kind in [&"cobre", &"jade", &"sentinela", &"onix", &"tifon", &"carpa"]:
		PORTRAITS.texture(kind, root)
	for i in 8:
		await process_frame
	for kind in [&"cobre", &"jade", &"sentinela", &"onix", &"tifon", &"carpa"]:
		var picture: Texture2D = PORTRAITS.texture(kind, root)
		expect(picture != null and picture.get_width() == PORTRAITS.SIZE, "Retrato de %s renderizado" % kind)
		if picture == null:
			continue
		var image := picture.get_image()
		var solid := 0
		var transparent := 0
		for y in range(0, image.get_height(), 4):
			for x in range(0, image.get_width(), 4):
				var alpha := image.get_pixel(x, y).a
				if alpha > 0.9:
					solid += 1
				elif alpha < 0.05:
					transparent += 1
		expect(solid > 200 and transparent > 50, "%s: la cabeza llena el retrato sobre fondo transparente (%d opacos, %d vacíos)" % [kind, solid, transparent])
	expect(root.find_children("Retrato_*", "SubViewport", false, false).is_empty(), "Los viewports del retrato se liberan")
	var hud: Control = current_scene._tactical_hud
	hud.queue_redraw()
	await process_frame
	expect(hud.slot_rects.size() >= 5, "El HUD sigue dibujando la barra con el retrato")
	print("Retratos: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
