extends SceneTree
## Ónix: cuarto dragón (modelo de build_dragon_v3.py con corona de hueso y maza en la cola),
## jugable y también entre los bots de los modos 5 contra 5. Su W roba la mitad del daño.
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
	expect(roster.select_dragon(&"onix"), "Se puede elegir Ónix")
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
	expect(kinds.has(&"onix"), "Ónix vuela entre los bots del MOBA")
	var p = a.player
	p.hoard_protection = false
	expect(p.profile_id == &"onix" and p.find_child("Rider", true, false) != null, "El jugador lleva a Ónix con la jinete")
	expect(p.power_weapon.lifesteal > 0.0 and p.power_weapon.chain_count == 0 and p.power_weapon.splash_radius == 0.0, "La W de Ónix roba vida")
	expect(a._tactical_hud._power_glyph(p) == &"drenaje", "La casilla W de Ónix muestra la gota")
	p.position = Vector3(-6, 1.5, 0)
	p.reset_physics_interpolation()
	var foe: Node3D = a.teams[1][0]
	foe.position = p.position + Vector3(6, 0, 0)
	foe.reset_physics_interpolation()
	await physics_frame
	p.current_health = p.max_health - 60
	var hp_before: int = p.current_health
	var foe_before: int = foe.current_health
	p.power_weapon.cooldown_remaining = 0.0
	expect(p.power_weapon.try_fire(Vector3.RIGHT), "Ónix lanza su W")
	var threads := 0
	for i in 30:
		await physics_frame
		threads = maxi(threads, get_nodes_in_group(&"drain_bolts").size())
	var dealt: int = foe_before - foe.current_health
	var healed: int = p.current_health - hp_before
	expect(dealt > 0, "El impacto daña al objetivo")
	expect(healed >= ceili(p.power_weapon.damage * 0.5) - 1 and healed <= dealt, "Ónix recupera la mitad del daño de la W (%d de %d)" % [healed, dealt])
	expect(threads == 1, "Un hilo violeta une al objetivo con Ónix")
	p.current_health = p.max_health
	foe.position = p.position + Vector3(6, 0, 0)
	foe.reset_physics_interpolation()
	await physics_frame
	p.power_weapon.cooldown_remaining = 0.0
	p.power_weapon.try_fire(Vector3.RIGHT)
	for i in 30:
		await physics_frame
	expect(p.current_health == p.max_health, "La vida robada no pasa del máximo")
	roster.select_dragon(&"cobre")
	print("Ónix: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
