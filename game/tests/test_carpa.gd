extends SceneTree
## Carpa, dragón koi (tools/art/build_koi.py): modelo con aletas que baten como alas (huesos
## TipL/TipR, así que deja estelas), jugable, entre los bots, y W que lanza tres burbujas.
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
	var presentation := preload("res://scripts/dragon_presentation.gd")
	expect(presentation.MODELS.has(&"carpa"), "Carpa tiene modelo")
	var model: Node3D = presentation.MODELS[&"carpa"].instantiate()
	root.add_child(model)
	var player: AnimationPlayer = model.find_children("*", "AnimationPlayer", true, false)[0]
	for clip in [&"Flight", &"Attack", &"Hit", &"Death"]:
		expect(player.has_animation(clip), "Animación %s" % clip)
	var skeleton: Skeleton3D = model.find_children("*", "Skeleton3D", true, false)[0]
	expect(skeleton.find_bone("TipL") >= 0 and skeleton.find_bone("TipR") >= 0, "Aletas con huesos de punta")
	expect(not presentation.mount_rider_on(model, &"carpa").is_empty(), "La jinete monta a Carpa")
	model.queue_free()
	var roster = root.get_node("DragonRoster")
	expect(roster.select_dragon(&"carpa"), "Se puede elegir Carpa")
	change_scene_to_file("res://scenes/classic_moba.tscn")
	await scene_changed
	for i in 3:
		await physics_frame
	var a = current_scene
	a.set_physics_process(false)
	var kinds := {}
	for bot in a.teams[0] + a.teams[1]:
		if bot != a.player:
			bot.set_physics_process(false)
			bot.hoard_protection = false
			kinds[bot.model_id] = true
	expect(kinds.has(&"carpa"), "Carpa vuela entre los bots del MOBA")
	var p = a.player
	p.hoard_protection = false
	expect(p.profile_id == &"carpa" and p.find_child("Rider", true, false) != null, "El jugador lleva a Carpa con la jinete")
	var trails = p.find_child("EstelaAlas", true, false)
	expect(trails != null and trails.tips.size() == 2, "Las aletas dejan estelas")
	expect(p.power_weapon.spread == 1 and a._tactical_hud._power_glyph(p) == &"abanico", "La W de Carpa es un abanico")
	expect(p.power_weapon.sound == &"burbujas", "El abanico suena a burbujas")
	p.position = Vector3(-6, 1.5, 0)
	p.reset_physics_interpolation()
	var before: int = a.get_node("Projectiles").get_child_count()
	p.power_weapon.cooldown_remaining = 0.0
	expect(p.power_weapon.try_fire(Vector3.RIGHT), "Carpa lanza su W")
	var shots: Array = a.get_node("Projectiles").get_children().slice(before)
	expect(shots.size() == 3, "Salen tres burbujas")
	if shots.size() == 3:
		var angles := shots.map(func(s): return rad_to_deg(Vector3.RIGHT.signed_angle_to(s.direction, Vector3.UP)))
		angles.sort()
		expect(absf(angles[0] + 15.0) < 1.0 and absf(angles[1]) < 0.5 and absf(angles[2] - 15.0) < 1.0, "En abanico de ±15° (%s)" % [angles])
		var damages := shots.map(func(s): return s.damage)
		damages.sort()
		expect(damages[2] == p.power_weapon.damage and damages[0] == ceili(p.power_weapon.damage * 0.6), "La central hace todo el daño y las laterales el 60 %")
		expect(shots.all(func(s): return s.bubble and s.has_node("Reflejo")), "Las tres se ven como burbujas")
	roster.select_dragon(&"cobre")
	print("Carpa: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
