extends SceneTree
var checks := 0
var failures := 0
func _initialize() -> void:
	run.call_deferred()
func expect(value: bool, message: String) -> void:
	checks += 1
	if not value:
		failures += 1
		printerr("FAIL: "+message)
func ticks(count: int) -> void:
	for i in count:
		await physics_frame
		await process_frame
func run() -> void:
	change_scene_to_file("res://scenes/arena.tscn")
	await scene_changed
	var arena := current_scene
	var player: Node3D = arena.player
	var enemy: Node3D = arena.enemy
	player.set_physics_process(false)
	enemy.set_physics_process(false)
	var visual: Node3D = player.facing
	var physical_origin: Transform3D = player.transform
	var shape: Shape3D = player.get_node("CollisionShape3D").shape
	visual.set_process(false)
	var last_yaw: float = visual.visual_yaw
	for i in 145:
		visual.rotation.y = wrapf(float(i)*TAU/72.0,-PI,PI)
		player.velocity = Vector3(cos(i*.1)*6,0,sin(i*.1)*6)
		visual._process(1.0/60.0)
		expect(absf(wrapf(visual.visual_yaw-last_yaw,-PI,PI)) < .15,"Giro continuo por el arco corto: "+str(i))
		last_yaw = visual.visual_yaw
	expect(absf(visual.model.rotation.z) > .01,"El giro produce inclinación visual")
	expect(player.transform == physical_origin and player.get_node("CollisionShape3D").shape == shape,"La animación no desplaza ni gira la colisión")
	expect(absf(visual.global_basis.z.y) < .001,"El apuntado físico sigue horizontal")
	visual.set_process(true)
	player.velocity = Vector3.ZERO
	var weapon: Node3D = player.weapon
	expect(weapon.try_fire(Vector3.FORWARD),"Disparo real aceptado")
	expect(visual.active_clip == &"Attack","Disparo conectado al clip de ataque")
	var previous_time: float = visual.attack_time
	expect(not weapon.try_fire(Vector3.FORWARD) and visual.attack_time == previous_time,"La recarga no reinicia el gesto")
	await ticks(8)
	expect(visual.motion.attack > .1 and not visual.motion.flying_clip,"Ataque combina recoil y sustentación")
	var model_before: Transform3D = visual.model.transform
	player.take_damage(1,2)
	expect(visual.active_clip == &"Hit","Daño real activa reacción")
	await ticks(5)
	expect(not visual.model.transform.is_equal_approx(model_before),"La reacción produce movimiento corporal")
	var camera: Camera3D = player.camera
	await ticks(2)
	var view_key := InputEventKey.new()
	view_key.physical_keycode = KEY_V
	view_key.pressed = true
	player._unhandled_input(view_key)
	expect(camera.view_index == 1,"V cambia la vista desde el controlador")
	view_key.echo = true
	player._unhandled_input(view_key)
	expect(camera.view_index == 1,"El eco del teclado no recorre varios presets")
	for preset in 3:
		camera.set_view(preset)
		await ticks(70)
		expect(camera.view_index == preset and camera.basis.is_finite(),"Preset estable "+str(preset))
		var flat := preload("res://scripts/flight_geometry.gd").movement(camera,Vector2.RIGHT)
		var right := camera.global_basis.x
		right.y = 0
		expect(flat.dot(right.normalized()) > .99,"Movimiento relativo a la vista "+str(preset))
		var target := player.global_position+Vector3(2,0,-2)
		var aim := preload("res://scripts/flight_geometry.gd").aim(camera,player.global_position,camera.unproject_position(target))
		expect(aim.dot((target-player.global_position).normalized()) > .999,"Mira coherente en preset "+str(preset))
	camera.size = 18
	camera.zoom_by(-4)
	await ticks(2)
	expect(camera.size < 18 and camera.size > 14,"Zoom gradual, no salto instantáneo")
	await ticks(70)
	expect(absf(camera.size-14) < .02,"Zoom converge al objetivo")
	for i in 40:
		camera.zoom_by(-2)
	await ticks(70)
	expect(camera.size >= 8 and is_equal_approx(camera.target_size,8),"Límite de acercamiento")
	for i in 40:
		camera.zoom_by(2)
	await ticks(70)
	expect(camera.size <= 30 and is_equal_approx(camera.target_size,30),"Límite de alejamiento")
	player.take_damage(player.max_health,2)
	await ticks(8)
	var early_death: Transform3D = visual.model.transform
	await ticks(55)
	expect(not early_death.is_equal_approx(visual.model.transform),"Muerte continúa con caída y giro")
	expect(player.transform == physical_origin and not player.can_act(),"La muerte visual no mueve al actor ni permite atacar")
	reload_current_scene()
	await scene_changed
	expect(current_scene.player.facing.death_amount == 0 and current_scene.player.is_alive(),"Reinicio limpio")
	change_scene_to_file("res://scenes/nethergate.tscn")
	await scene_changed
	var level := current_scene
	level.set_physics_process(false)
	for actor in level._match_actors():
		actor.set_physics_process(false)
	player = level.player
	player.take_damage(player.max_health,2)
	await ticks(20)
	expect(player.facing._was_dead,"Muerte registrada antes de reaparecer")
	level._respawn(player)
	expect(player.facing.model.transform.is_equal_approx(Transform3D.IDENTITY) and not player.facing.motion.dead,"Reaparición restaura malla y esqueleto")
	expect(player.facing.attack_time == 0 and player.facing.hit_time == 0 and player.facing.active_clip == &"Flight","Reaparición limpia reacciones y reanuda vuelo")
	change_scene_to_file("res://scenes/model_gallery.tscn")
	await scene_changed
	var gallery := current_scene
	for view in 5:
		gallery.set_view(view)
		await ticks(25)
		expect(is_equal_approx(gallery.angle,float(gallery.VIEWS[view][1])) and gallery.camera.basis.is_finite(),"Vista de galería "+str(view))
	gallery.set_view(0)
	gallery.auto_rotate = true
	var before_angle: float = gallery.angle
	await ticks(40)
	expect(absf(wrapf(gallery.angle-before_angle,-PI,PI)) > .15,"Órbita automática continua")
	gallery.dragging = true
	var drag := InputEventMouseMotion.new()
	drag.relative = Vector2(100,80)
	gallery._unhandled_input(drag)
	expect(gallery.elevation > .4,"Arrastre vertical cambia elevación")
	gallery.dragging = false
	for id in [&"cobre",&"jade",&"sentinela"]:
		gallery.show_model(id)
		gallery.play_clip(&"Attack")
		await ticks(8)
		expect(gallery.motion.attack > .1 and not gallery.motion.dead,"Sustentación y ataque en "+str(id))
		await ticks(40)
		expect(gallery.clip == &"Flight","Ataque de galería vuelve a vuelo: "+str(id))
	gallery.play_clip(&"Death")
	await ticks(130)
	var settled: Transform3D = gallery.model.transform
	await ticks(20)
	expect(gallery.model.transform.is_equal_approx(settled) and gallery.motion.dead,"Muerte de galería termina y mantiene pose")
	gallery.play_clip(&"Flight")
	await ticks(3)
	expect(not gallery.motion.dead and absf(gallery.model.position.y) < .1,"Reproducir vuelo limpia caída anterior")
	print("MOTION 360: ",checks," checks, ",failures," failures")
	quit(1 if failures else 0)
