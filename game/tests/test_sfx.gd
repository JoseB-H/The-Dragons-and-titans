extends SceneTree
## Sonido propio: efectos cargados, aura que sigue al dragón, viento en bucle y limpieza.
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
	var SFX := load("res://scripts/sfx.gd")
	for sound in SFX.STREAMS:
		var stream: AudioStreamWAV = SFX.STREAMS[sound]
		expect(stream != null and stream.get_length() > 0.05, "Efecto %s cargado" % sound)
	change_scene_to_file("res://scenes/proving_grounds.tscn")
	await scene_changed
	var game = current_scene
	await process_frame
	var wind: AudioStreamPlayer = game.find_child("Viento", true, false)
	expect(wind != null and wind.playing and (wind.stream as AudioStreamWAV).loop_mode == AudioStreamWAV.LOOP_FORWARD, "Viento ambiente en bucle")
	var battle: AudioStreamPlayer = game.get_node_or_null("Musica")
	expect(battle != null and battle.playing and battle.stream.loop, "Música de batalla en bucle")
	game._physics_process(1.7)
	var player = game.player
	var before: int = player.find_children("*", "AudioStreamPlayer3D", false, false).size()
	expect(player.e_ability().try_activate(), "Aura activada")
	var riffs: Array = player.find_children("*", "AudioStreamPlayer3D", false, false)
	expect(riffs.size() == before + 1 and riffs.back().stream == SFX.STREAMS[&"aura_guitarra"], "El riff de guitarra sigue al dragón")
	var loose = SFX.play_at(player, &"impacto")
	expect(loose != null and loose.get_parent() == game, "Los efectos sueltos se cuelgan de la escena")
	expect(loose.finished.is_connected(loose.queue_free), "Los reproductores se liberan al terminar")
	# Volumen general: ajuste del atlas, guardado y aplicado al bus Master.
	var roster = root.get_node("DragonRoster")
	expect(is_equal_approx(roster.get_volume(), roster.DEFAULT_VOLUME), "Volumen por defecto")
	change_scene_to_file("res://scenes/world_menu.tscn")
	await scene_changed
	var theme: AudioStreamPlayer = current_scene.get_node_or_null("Musica")
	expect(theme != null and theme.playing and theme.stream.loop, "Tema del atlas en bucle")
	SFX.fade_music(current_scene, 0.05)
	for i in 10:
		await process_frame
	expect(not theme.playing or theme.volume_db < -40.0, "La música se desvanece")
	var slider: HSlider = current_scene.find_child("Volume", true, false)
	expect(slider != null and is_equal_approx(slider.value, roster.DEFAULT_VOLUME), "Deslizador de volumen en el atlas")
	slider.value = 0.5
	expect(is_equal_approx(roster.volume, 0.5) and is_equal_approx(AudioServer.get_bus_volume_db(0), linear_to_db(0.5)), "El deslizador cambia el volumen del bus")
	var saved := ConfigFile.new()
	expect(saved.load(roster.SETTINGS) == OK and is_equal_approx(float(saved.get_value("audio", "volumen", 0.0)), 0.5), "Volumen guardado")
	slider.value = 0.0
	expect(AudioServer.is_bus_mute(0), "Volumen cero silencia")
	roster.set_volume(roster.DEFAULT_VOLUME)
	expect(not AudioServer.is_bus_mute(0), "Se puede volver a subir")
	print("Sonido: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
