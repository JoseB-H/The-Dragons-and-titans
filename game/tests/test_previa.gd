extends SceneTree
## Pantalla de carga al abrir, dragones semitransparentes en el atlas y previa con
## dragón y arma antes de cada modalidad.
var failures := 0
var checks := 0

func _initialize() -> void:
	run.call_deferred()

func expect(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr(label)

func arrive(ending: String) -> bool:
	var deadline := Time.get_ticks_msec() + 60000
	while Time.get_ticks_msec() < deadline:
		if current_scene != null and current_scene.scene_file_path.ends_with(ending):
			return true
		await process_frame
	return false

func run() -> void:
	var roster = root.get_node("DragonRoster")
	expect(ProjectSettings.get_setting("application/run/main_scene") == "res://scenes/loading.tscn", "El juego abre con la pantalla de carga")
	expect(ProjectSettings.get_setting("application/boot_splash/image") == "res://assets/menu/arranque.png", "Imagen de arranque propia")
	change_scene_to_file("res://scenes/loading.tscn")
	await process_frame
	await process_frame
	var loading = current_scene
	expect(loading.status.text.contains("atlas") and not loading.find_child("Consejo", true, false).text.is_empty(), "La carga explica qué prepara y da un consejo")
	expect(await arrive("world_menu.tscn"), "La carga termina en el atlas")
	var atlas = current_scene
	await process_frame
	var flight: SubViewportContainer = atlas.find_children("Vuelo", "", true, false)[0]
	expect(flight.flyers.size() == 5 and flight.port.transparent_bg, "Cinco dragones sobrevuelan el atlas")
	expect(flight.stretch_shrink == 1 and flight.port.msaa_3d == Viewport.MSAA_4X, "Los dragones del atlas se dibujan nítidos")
	expect(flight.modulate.a < 0.8 and flight.mouse_filter == Control.MOUSE_FILTER_IGNORE, "Son semitransparentes y no tapan los clics")
	expect(flight.get_index() < atlas.markers[0].get_index(), "Vuelan por debajo de los marcadores")
	var before: Vector3 = flight.flyers[0].position
	for i in 30:
		await process_frame
	expect(flight.flyers[0].position.distance_to(before) > 0.01, "Los dragones se mueven")
	atlas.select_mode(5)
	expect(atlas.enter.text == "Abrir sala LAN", "La sala LAN no pasa por la previa")
	atlas.select_mode(atlas.MODES.find_custom(func(m): return m[3] == "classic_moba"))
	expect(atlas.enter.text == "Elegir dragón y arma", "Las modalidades abren la previa")
	atlas.enter.pressed.emit()
	expect(await arrive("prematch.tscn"), "Se abre la previa")
	var setup = current_scene
	expect(setup.dragon_buttons.size() == roster.get_profiles().size() and setup.weapon_buttons.size() == roster.get_weapons().size(), "Botones para cada dragón y cada arma")
	setup.dragon_buttons.filter(func(b): return b.get_meta("id") == &"jade")[0].pressed.emit()
	setup.weapon_buttons.filter(func(b): return b.get_meta("id") == &"martillo")[0].pressed.emit()
	expect(roster.selected_id == &"jade" and roster.selected_weapon_id == &"martillo", "La previa guarda dragón y arma")
	expect(setup.model != null and setup.model.find_children("Weapon", "", true, false).size() == 1, "La vista 3D muestra a Jade con el martillo a la espalda")
	expect(setup.play_button.text == "Jugar con Jade" and setup.stats.text.contains("Martillo"), "El resumen sigue la elección")
	setup.back_button.pressed.emit()
	expect(await arrive("world_menu.tscn"), "Volver lleva al atlas")
	current_scene.select_mode(current_scene.MODES.find_custom(func(m): return m[3] == "beacon_arena"))
	current_scene.enter.pressed.emit()
	await arrive("prematch.tscn")
	current_scene.play()
	await process_frame
	expect(current_scene.scene_file_path.ends_with("loading.tscn") and current_scene.status.text.contains("Santuario"), "Jugar pasa por la pantalla de carga del modo")
	expect(await arrive("beacon_arena.tscn"), "La carga abre la modalidad")
	expect(current_scene.player.profile_id == &"jade", "La partida usa el dragón elegido")
	print("Previa y carga: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
