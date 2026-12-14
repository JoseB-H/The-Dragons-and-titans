extends SceneTree
## Prueba de resistencia: carga un modo y lo deja correr solo (bots, oleadas, titanes)
## durante N fotogramas de física. Los errores del motor y de script salen en la salida.
## Uso, desde game/:
##   godot --headless --fixed-fps 60 --audio-driver Dummy --path . \\
##     --script ../tools/qa/resistencia.gd -- res://scenes/classic_moba.tscn 7200
var frames := 0
var limit := 7200
var args := OS.get_cmdline_user_args()
var scene: Node

func _initialize() -> void:
	if args.size() > 1:
		limit = int(args[1])
	change_scene_to_file(args[0])

func _physics_process(_delta: float) -> bool:
	frames += 1
	if scene == null and current_scene != null:
		scene = current_scene
	if frames >= limit:
		var state = scene.get("state") if scene != null else null
		var phase = scene.get("phase") if scene != null else null
		print("RESISTENCIA %s fotogramas=%d estado=%s fase=%s nodos=%d" % [args[0].get_file(), frames, state, phase, scene.get_child_count() if scene else -1])
		quit()
	return false
