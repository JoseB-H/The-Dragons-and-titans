extends SceneTree
## Anuncios de partida en Nethergate (video B 2:00): al tomar un punto de captura aparece
## una banda verde con «Hemos tomado un punto de captura» que se va a los pocos segundos.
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
	change_scene_to_file("res://scenes/nethergate.tscn")
	await scene_changed
	await process_frame
	var arena: Node = current_scene
	var hud: Control = arena._tactical_hud
	expect(not hud.announcement_visible(), "Sin anuncio al empezar")
	var announced := false
	for frame in 600:
		arena.player.position = arena.RUNE_POS[1]
		await physics_frame
		if arena.owners[1] == 1:
			announced = hud.announcement_visible() and hud.announcement == "Hemos tomado un punto de captura" and hud.announcement_ally
			break
	expect(arena.owners[1] == 1, "El jugador toma el punto central")
	expect(announced, "Banda verde «Hemos tomado un punto de captura»")
	# Otros puntos pueden caer mientras tanto; el plazo se comprueba adelantando el reloj.
	arena.elapsed += hud.ANNOUNCE_TIME + 0.1
	expect(not hud.announcement_visible(), "El anuncio se va a los %.1f s" % hud.ANNOUNCE_TIME)
	hud.announce("El enemigo ha tomado un punto de captura", false)
	expect(hud.announcement_visible() and not hud.announcement_ally, "Los anuncios del rival van en rojo")
	print("Anuncios: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
