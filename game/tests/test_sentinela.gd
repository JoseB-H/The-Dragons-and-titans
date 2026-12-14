extends SceneTree
## Sentinela jugable: tercer perfil, con montura y jinete, y W de hielo en cadena que salta
## del objetivo a los dos enemigos más cercanos (a menos de 6 m) con el 60 % del daño.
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
	var roster = root.get_node("DragonRoster")
	expect(roster.select_dragon(&"sentinela"), "Se puede elegir Sentinela")
	change_scene_to_file("res://scenes/classic_moba.tscn")
	await scene_changed
	for i in 3:
		await physics_frame
	var a = current_scene
	a.set_physics_process(false)
	for bot in a.teams[0] + a.teams[1]:
		if bot != a.player:
			bot.set_physics_process(false)
			bot.hoard_protection = false
	var p = a.player
	p.hoard_protection = false
	expect(p.profile_id == &"sentinela", "El jugador lleva a Sentinela")
	expect(p.find_child("Rider", true, false) != null, "Sentinela lleva montura y jinete")
	expect(p.power_weapon.chain_count == 2 and p.power_weapon.splash_radius == 0.0 and p.power_weapon.stun_seconds == 0.0, "La W de Sentinela salta en cadena")
	expect(a._tactical_hud._power_glyph(p) == &"cadena", "La casilla W de Sentinela muestra la cadena")
	expect(p.power_weapon.projectile_tint.b > p.power_weapon.projectile_tint.r, "La W de Sentinela es azul hielo")
	p.position = Vector3(-6, 1.5, 0)
	p.reset_physics_interpolation()
	var first: Node3D = a.teams[1][0]
	var second: Node3D = a.teams[1][1]
	var third: Node3D = a.teams[1][2]
	var far: Node3D = a.teams[1][3]
	first.position = p.position + Vector3(6, 0, 0)
	second.position = first.position + Vector3(0, 0, 3.0)
	third.position = second.position + Vector3(0, 0, 3.0)
	far.position = first.position + Vector3(0, 0, -12.0)
	for unit in [first, second, third, far]:
		unit.reset_physics_interpolation()
	await physics_frame
	var before := [first.current_health, second.current_health, third.current_health, far.current_health]
	p.power_weapon.cooldown_remaining = 0.0
	expect(p.power_weapon.try_fire(Vector3.RIGHT), "Sentinela lanza su W")
	var bolts := 0
	for i in 30:
		await physics_frame
		bolts = maxi(bolts, get_nodes_in_group(&"chain_bolts").size())
	var hit1: int = before[0] - first.current_health
	var hit2: int = before[1] - second.current_health
	var hit3: int = before[2] - third.current_health
	expect(hit1 > 0, "El impacto daña al objetivo")
	expect(hit2 > 0 and hit3 > 0, "El rayo de hielo salta a los dos enemigos cercanos")
	expect(hit2 < hit1 and hit3 < hit1, "Cada salto hace menos daño que el impacto")
	expect(far.current_health == before[3], "No salta a un enemigo lejano")
	expect(bolts == 2, "Se dibuja un arco por salto")
	roster.select_dragon(&"cobre")
	print("Sentinela: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
