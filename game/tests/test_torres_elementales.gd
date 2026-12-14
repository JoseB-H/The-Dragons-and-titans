extends SceneTree
## Torres elementales del MOBA (wiki «Getting Started»): Cannon dispara recto y lejos,
## Fireball persigue y Lightning alcanza a varios enemigos a la vez.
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
	for i in 3:
		await physics_frame
	var a = current_scene
	var power: float = a.player.power_weapon.max_range()
	for side in 2:
		var kinds := []
		for tower in a.defenses[side]:
			kinds.append(tower.element)
		kinds.sort()
		expect(kinds == ["cannon", "fireball", "lightning"], "Bando %d: una torre de cada elemento" % side)
	var rival: Array = a.defenses[1]
	var cannon: Node3D = rival.filter(func(t): return t.element == "cannon")[0]
	var fireball: Node3D = rival.filter(func(t): return t.element == "fireball")[0]
	var lightning: Node3D = rival.filter(func(t): return t.element == "lightning")[0]
	expect(cannon.reach() > power and fireball.reach() + 0.01 >= power and lightning.reach() + 0.01 >= power, "Todas alcanzan al menos lo que el dragón; el cañón, más")
	expect(fireball.seeking and not cannon.seeking and not lightning.seeking, "Solo la torre de fuego persigue")
	var emblems := true
	for tower in a.defenses[0] + a.defenses[1]:
		var emblem: Node3D = tower.get_node_or_null("Emblema")
		emblems = emblems and emblem != null and emblem.get_meta("element") == tower.element
	expect(emblems, "Cada torre lleva el emblema de su elemento")

	# Disparo del cañón: recto y con el alcance de la torre.
	var dummies: Array[Node3D] = []
	for bot in a.teams[0]:
		bot.set_physics_process(false)
		# Aparecen junto al tesoro, que protege; aquí van lejos de él.
		bot.hoard_protection = false
		dummies.append(bot)
	a.set_physics_process(false)
	for tower in rival:
		tower.weapon.cooldown_remaining = 0.0
	dummies[0].position = cannon.position + Vector3(-14.0, 0, 0)
	dummies[0].reset_physics_interpolation()
	await physics_frame
	cannon.defend(dummies.slice(0, 1))
	expect(cannon.weapon.cooldown_remaining > 0.0 and cannon.weapon.homing_turn == 0.0, "El cañón dispara recto a 14 m")
	expect(cannon.weapon.max_range() > 14.0, "Su proyectil llega hasta el objetivo")
	dummies[0].position = fireball.position + Vector3(-6.0, 0, 2.0)
	dummies[0].reset_physics_interpolation()
	await physics_frame
	fireball.defend(dummies.slice(0, 1))
	expect(fireball.weapon.homing_turn > 0.0 and fireball.weapon.cooldown_remaining > 0.0, "La torre de fuego lanza una bola buscadora")

	# Rayos: hasta tres objetivos a la vez dentro del alcance.
	var offsets := [Vector3(-4, 0, 0), Vector3(-5, 0, 3), Vector3(-6, 0, -3), Vector3(-7, 0, 1)]
	var before := []
	for i in 4:
		var target: Node3D = dummies[i]
		target.position = lightning.position + offsets[i]
		target.reset_physics_interpolation()
		target.current_health = target.max_health
		before.append(target.current_health)
	await physics_frame
	var sounds_before := a.find_children("*", "AudioStreamPlayer3D", false, false).filter(func(s): return s.stream == preload("res://scripts/sfx.gd").STREAMS[&"rayo"]).size()
	lightning.defend(dummies.slice(0, 4))
	var crackles := a.find_children("*", "AudioStreamPlayer3D", false, false).filter(func(s): return s.stream == preload("res://scripts/sfx.gd").STREAMS[&"rayo"]).size()
	expect(crackles == sounds_before + 1, "El rayo suena con su chasquido eléctrico")
	var hit := 0
	for i in 4:
		if dummies[i].current_health < before[i]:
			hit += 1
	expect(hit == 3, "El rayo alcanza a tres enemigos a la vez (alcanzó %d)" % hit)
	var bolts := get_nodes_in_group("tower_bolts")
	expect(bolts.size() == 3 and bolts.all(func(b): return b.get_child_count() == 7), "Se dibuja un rayo quebrado por objetivo")
	var after: int = dummies[0].current_health
	lightning.defend(dummies.slice(0, 4))
	expect(dummies[0].current_health == after, "La recarga impide encadenar rayos")
	await create_timer(0.4).timeout
	expect(get_nodes_in_group("tower_bolts").is_empty(), "Los rayos se desvanecen")
	print("Torres elementales: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
