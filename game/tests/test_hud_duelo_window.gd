extends SceneTree
## Necesita ventana (espera al dibujo de la barra).
## HUD del original en los modos de uno contra uno (Santuario de balizas y Mire Bog): el
## panel de texto del prototipo se oculta y aparecen estandartes, barra de acciones,
## panel de objetivo y minimapa. La Arena de vuelo conserva su panel de texto.
var failures := 0
var checks := 0


func _initialize() -> void:
	run.call_deferred()


func expect(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr(label)


func open(path: String) -> Node3D:
	change_scene_to_file(path)
	await scene_changed
	for i in 4:
		await process_frame
	return current_scene


func run() -> void:
	for case in [["res://scenes/beacon_arena.tscn", "SANTUARIO", "Sentinela", 2], ["res://scenes/mire_bog.tscn", "MIRE BOG", "Guardián", 2]]:
		var a := await open(case[0])
		var hud: Control = a.hud.get_node_or_null("DuelHud")
		expect(hud != null, "%s: HUD del original" % case[1])
		if hud == null:
			continue
		expect(not a.hud.get_node("Panel").visible, "%s: el panel de texto se oculta" % case[1])
		expect(hud.get_index() == 0, "%s: el resultado queda por encima del HUD" % case[1])
		expect(hud._mode_title().begins_with(case[1]) and hud._banner_title(1) == case[2], "%s: título y rival" % case[1])
		expect(hud._banner_actor(0) == a.player and hud._banner_actor(1) == a.enemy, "%s: estandartes del jugador y del rival" % case[1])
		expect(a._map_marks().size() == case[3], "%s: puntos de interés en el minimapa" % case[1])
		await RenderingServer.frame_post_draw
		expect(hud.slot_rects.size() >= 5, "%s: barra de acciones dibujada" % case[1])
		var before: float = hud._elapsed()
		for i in 30:
			await process_frame
		expect(hud._elapsed() > before, "%s: el reloj avanza" % case[1])
	var arena := await open("res://scenes/arena.tscn")
	expect(arena.hud.get_node_or_null("DuelHud") == null and arena.hud.get_node("Panel").visible, "La Arena de vuelo conserva su panel de texto")
	print("HUD de duelo: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
