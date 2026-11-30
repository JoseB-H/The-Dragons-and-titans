extends SceneTree
## Demostración automática del visor real. --write-movie permite exportar vídeo.
var frames := 0
var gallery: Node3D
var output_dir := ""
func _initialize() -> void:
	run.call_deferred()
func run() -> void:
	output_dir = OS.get_cmdline_user_args()[0] if not OS.get_cmdline_user_args().is_empty() else ProjectSettings.globalize_path("res://../builds/motion-review")
	DirAccess.make_dir_recursive_absolute(output_dir)
	change_scene_to_file("res://scenes/model_gallery.tscn")
	await scene_changed
	gallery = current_scene
	gallery.auto_rotate = true
	gallery._orbit_button.set_pressed_no_signal(true)
func _process(_delta: float) -> bool:
	if not is_instance_valid(gallery):
		return false
	frames += 1
	if frames == 120:
		gallery.play_clip(&"Attack")
	if frames == 180:
		gallery.play_clip(&"Hit")
	if frames == 240:
		gallery.play_clip(&"Death")
	if frames == 330:
		gallery.play_clip(&"Flight")
	if frames == 420:
		gallery.show_model(&"jade")
	if frames == 480:
		gallery.show_model(&"sentinela")
	if frames == 540:
		gallery.play_clip(&"Attack")
	var captures := {30:"cobre-vuelo",130:"cobre-ataque",280:"cobre-muerte",450:"jade",510:"sentinela"}
	if captures.has(frames) and DisplayServer.get_name() != "headless":
		capture.call_deferred(output_dir+"/"+captures[frames]+".png")
	if frames >= 600:
		print("MOTION_REVIEW_COMPLETE")
		quit()
	return false
func capture(path: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
