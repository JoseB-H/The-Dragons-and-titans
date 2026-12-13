extends SceneTree
## Mide el coste de render de una escena (promedio de 120 fotogramas tras 2 s de carga).
## Uso, desde game/:
##   godot --path . --fixed-fps 60 --rendering-driver opengl3 --resolution 1280x720 \
##     --script ../tools/perf/medir_escena.gd -- res://scenes/classic_moba.tscn
## Imprime llamadas de dibujo, objetos y primitivas por fotograma, mallas y materiales.
## proc_ms solo sirve para comparar en la misma máquina (con llvmpipe no es realista).
var n := 0
var args := OS.get_cmdline_user_args()
var samples := []
func _initialize():
	change_scene_to_file(args[0])
func _process(_d):
	n += 1
	if n > 120 and n <= 240:
		samples.append([
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME),
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
			Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0])
	if n == 241:
		var mats := {}
		var meshes := 0
		for node in current_scene.find_children("*", "MeshInstance3D", true, false):
			meshes += 1
			if node.material_override != null:
				mats[node.material_override.get_rid()] = true
		var avg := func(i): return samples.reduce(func(a, s): return a + s[i], 0.0) / samples.size()
		print("PERF %s draw=%d objetos=%d prims=%d proc_ms=%.2f mallas=%d materiales_override=%d" % [args[0].get_file(), avg.call(0), avg.call(1), avg.call(2), avg.call(3), meshes, mats.size()])
		quit()
	return false
