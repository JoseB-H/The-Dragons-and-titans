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
	game._physics_process(1.7)
	var player = game.player
	var before: int = player.find_children("*", "AudioStreamPlayer3D", false, false).size()
	expect(player.e_ability().try_activate(), "Aura activada")
	var riffs: Array = player.find_children("*", "AudioStreamPlayer3D", false, false)
	expect(riffs.size() == before + 1 and riffs.back().stream == SFX.STREAMS[&"aura_guitarra"], "El riff de guitarra sigue al dragón")
	var loose = SFX.play_at(player, &"impacto")
	expect(loose != null and loose.get_parent() == game, "Los efectos sueltos se cuelgan de la escena")
	expect(loose.finished.is_connected(loose.queue_free), "Los reproductores se liberan al terminar")
	print("Sonido: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
