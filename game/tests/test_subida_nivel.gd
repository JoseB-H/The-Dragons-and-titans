extends SceneTree
## Subida de nivel: anillo dorado bajo el dragón y aviso en el HUD si es el jugador.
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
	change_scene_to_file("res://scenes/classic_moba.tscn")
	await scene_changed
	await process_frame
	var a = current_scene
	var p = a.player
	var hud: Control = a._tactical_hud
	a.wallets[p] = 65
	p.position = a.hoards[0][1]
	a._physics_process(0.016)
	expect(a.level_of(p) == 3, "El depósito sube a nivel 3")
	expect(p.get_node_or_null("SubidaNivel") != null, "Anillo dorado bajo el dragón")
	expect(hud.announcement_visible() and hud.announcement.contains("nivel 3"), "El HUD anuncia el nivel")
	await create_timer(1.3).timeout
	expect(get_nodes_in_group("level_up_fx").is_empty(), "El efecto se desvanece")
	# En Halvalas, un bot también lo muestra, sin anuncio para el jugador.
	change_scene_to_file("res://scenes/aram.tscn")
	await scene_changed
	for i in 3:
		await physics_frame
	var h = current_scene
	var bot: Node3D = h.teams[0][1]
	bot.position = h.player.position + Vector3(0, 0, 30)
	h._grant(bot.position, 0, 35)
	expect(bot.get_node_or_null("SubidaNivel") != null and not h._tactical_hud.announcement_visible(), "Un bot muestra el anillo sin anuncio")
	print("Subida de nivel: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
