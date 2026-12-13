extends SceneTree
## Alcances: los ataques de los dragones tienen alcance limitado, las torres alcanzan lo
## mismo o más, y los proyectiles buscadores siguen al objetivo pero desaparecen si no lo
## alcanzan antes de que se les acabe la vida.
var failures := 0
var checks := 0


func _initialize() -> void:
	run.call_deferred()


func expect(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr(label)


func steps(count: int) -> void:
	for i in count:
		await physics_frame


func shoot(game: Node, from: Vector3, aim: Vector3, homing: float, target: Node3D) -> Node3D:
	var projectile: Node3D = preload("res://scenes/projectile.tscn").instantiate()
	projectile.direction = aim
	projectile.speed = 28.0
	projectile.lifetime = 0.45
	projectile.damage = 10
	projectile.source_faction = 1
	projectile.homing_turn = homing
	projectile.homing_target = target
	game.get_node("Effects").add_child(projectile)
	projectile.global_position = from
	return projectile


func run() -> void:
	var roster = root.get_node("DragonRoster")
	change_scene_to_file("res://scenes/proving_grounds.tscn")
	await scene_changed
	var game = current_scene
	var player = game.player
	await steps(2)
	var primary: float = player.weapon.max_range()
	var secondary: float = player.power_weapon.max_range()
	expect(absf(primary - 11.0) < 0.05 and absf(secondary - 13.0) < 0.05, "Cobre: ataque principal 11 m y secundario 13 m")
	expect(player.weapon.homing_turn == 0.0, "El aliento de Cobre vuela recto")
	var reach := true
	for tower in game.towers:
		reach = reach and tower.attack_range + 0.01 >= secondary and tower.seeking
	expect(reach, "Las torres de fuego de Proving Grounds alcanzan lo mismo o más y persiguen")

	# Un disparo recto desaparece al llegar a su alcance.
	game._spawn_rival()
	var rival: Node3D = game.rival
	rival.set_physics_process(false)
	rival.position = Vector3(30, 1.5, 15)
	var origin: Vector3 = player.global_position
	var straight := shoot(game, origin, Vector3.RIGHT, 0.0, null)
	var last := straight.global_position
	for i in 40:
		await physics_frame
		if not is_instance_valid(straight):
			break
		last = straight.global_position
	expect(not is_instance_valid(straight) and last.distance_to(origin) < 13.5, "El disparo recto desaparece al agotar su alcance")

	# El proyectil buscador gira hacia el rival; el recto, no.
	rival.position = origin + Vector3(6, 0, 5)
	rival.reset_physics_interpolation()
	var health: int = rival.current_health
	shoot(game, origin, Vector3.RIGHT, 0.0, null)
	await steps(30)
	expect(rival.current_health == health, "El disparo recto no alcanza a un rival fuera de su línea")
	shoot(game, origin, Vector3.RIGHT, 220.0, rival)
	await steps(30)
	expect(rival.current_health < health, "El proyectil buscador persigue y alcanza al rival")

	# Si el rival se aleja más que el alcance, el buscador lo sigue y luego desaparece.
	health = rival.current_health
	rival.position = origin + Vector3(5, 0, 0)
	var chaser := shoot(game, origin, Vector3.RIGHT, 220.0, rival)
	await physics_frame
	rival.position = origin + Vector3(20, 0, 7)
	var turned := false
	for i in 40:
		await physics_frame
		if not is_instance_valid(chaser):
			break
		turned = turned or chaser.direction.z > 0.05
	expect(not is_instance_valid(chaser) and rival.current_health == health and turned, "Si el rival huye, el buscador lo sigue y desaparece sin alcanzarlo")

	# El arma elige objetivo al disparar si es buscadora.
	rival.position = origin + Vector3(7, 0, 2)
	player.weapon.homing_turn = 200.0
	expect(player.weapon._seek(player, Vector3.RIGHT) == rival, "El arma buscadora fija al rival que tiene delante")
	expect(player.weapon._seek(player, Vector3.LEFT) == null, "No fija objetivos a la espalda")
	player.weapon.homing_turn = 0.0

	# Jade tiene aliento buscador; MOBA: torres con alcance de dragón y bots con alcance limitado.
	roster.select_dragon(&"jade")
	change_scene_to_file("res://scenes/classic_moba.tscn")
	await scene_changed
	await steps(2)
	var moba = current_scene
	expect(moba.player.weapon.homing_turn > 0.0 and absf(moba.player.weapon.max_range() - 11.0) < 0.05, "Jade lanza un aliento buscador de 11 m")
	var towers_ok := true
	for side in 2:
		for tower in moba.defenses[side]:
			towers_ok = towers_ok and tower.attack_range + 0.01 >= moba.player.power_weapon.max_range()
	expect(towers_ok, "Las torres del MOBA alcanzan al menos lo que el dragón")
	var bots_ok := true
	for bot in moba.bots:
		bots_ok = bots_ok and bot.weapon.max_range() <= 11.5
	expect(bots_ok, "Los bots tampoco disparan de punta a punta del mapa")
	roster.select_dragon(&"cobre")
	print("Alcances: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
