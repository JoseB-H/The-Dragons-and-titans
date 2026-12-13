extends SceneTree
## Capture Points: los 5 teletransportadores de cada base tienen runa, haz y número,
## y solo se encienden cuando el equipo controla su punto.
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
	change_scene_to_file("res://scenes/capture_points.tscn")
	await scene_changed
	var a = current_scene
	await process_frame
	expect(a.pads.size() == 10, "Cinco portales por base")
	var complete: bool = a.pads.all(func(p): return p.has_node("Runa") and p.has_node("Haz") and p.has_node("Numero"))
	expect(complete, "Cada portal tiene runa, haz y número")
	var dark: bool = a.pads.all(func(p): return not p.get_node("Haz").visible)
	expect(dark, "Al empezar, con los puntos neutrales, ningún portal está encendido")
	var numbers: Array = a.pads.slice(0, 5).map(func(p): return p.get_node("Numero").text)
	expect(numbers == ["1", "2", "3", "4", "5"], "Los portales van numerados del 1 al 5")
	a.owners[2] = 1
	a._set_pad(0, 2)
	a._set_pad(1, 2)
	expect(a.pads[2].get_node("Haz").visible, "El portal aliado del punto 3 se enciende")
	expect(not a.pads[7].get_node("Haz").visible, "El portal rival del mismo punto sigue apagado")
	var rune: ShaderMaterial = a.pads[2].get_meta("rune")
	expect(rune.get_shader_parameter("lit") > 0.5 and rune != a.pads[3].get_meta("rune"), "La runa se ilumina y cada portal tiene la suya")
	a.owners[2] = 2
	a._set_pad(0, 2)
	expect(not a.pads[2].get_node("Haz").visible, "Si el punto cambia de dueño, el portal se apaga")
	print("Portales: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
