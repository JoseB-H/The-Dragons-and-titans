extends SceneTree
## Marcadores del atlas (video A 0:30): cinta con el nombre y alfiler con gema que señala el
## lugar; la gema del marcador elegido brilla.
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
	change_scene_to_file("res://scenes/world_menu.tscn")
	await scene_changed
	await process_frame
	await process_frame
	var menu: Node = current_scene
	expect(menu.markers.size() == menu.MODES.size(), "Un marcador por destino")
	var needles := 0
	var aligned := true
	for i in menu.markers.size():
		var pin: Button = menu.markers[i]
		if pin.get_node_or_null("Alfiler") != null:
			needles += 1
		var tip: Vector2 = pin.position + Vector2(pin.size.x / 2, pin.size.y + menu.PIN_LENGTH)
		var target: Vector2 = menu.map_area.size * Vector2(menu.MODES[i][4])
		if tip.distance_to(target) > 2.0 and target.y > pin.size.y + menu.PIN_LENGTH:
			aligned = false
	expect(needles == menu.markers.size(), "Cada marcador lleva su alfiler")
	expect(aligned, "La gema del alfiler cae sobre el lugar del mapa")
	expect(menu.markers[0].get_theme_font("font") == menu.KIT.FONT, "Letras del kit del juego")
	menu.select_mode(1)
	expect(menu.markers[1].button_pressed and not menu.markers[0].button_pressed, "Al elegir otro destino cambia el marcador encendido")
	print("Marcadores del atlas: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
