extends SceneTree
## Proving Grounds: columnas de humo blanco que suben de las nubes (video A, 6:40), sin
## llegar al plano de vuelo ni proyectar sombra.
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
	change_scene_to_file("res://scenes/proving_grounds.tscn")
	await scene_changed
	await process_frame
	var smoke: Array = current_scene.find_children("Humo*", "CPUParticles3D", true, false)
	expect(smoke.size() == 3, "Tres columnas de humo")
	for column: CPUParticles3D in smoke:
		var top := column.global_position.y + column.initial_velocity_max * column.lifetime
		expect(top < 0.5, "El humo no llega al plano de vuelo (sube hasta %.1f m)" % top)
		expect(column.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF and column.emitting, "Emite sin sombra")
	print("Humo: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
