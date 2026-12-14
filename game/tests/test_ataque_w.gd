extends SceneTree
## Ataque secundario (W) propio de cada dragón: Cobre explota en área y Jade enreda (aturde).
var failures := 0
var checks := 0


func _initialize() -> void:
	run.call_deferred()


func expect(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr(label)


func setup(kind: StringName):
	var roster = root.get_node("DragonRoster")
	roster.select_dragon(kind)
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
	a.player.hoard_protection = false
	a.player.position = Vector3(-6, 1.5, 0)
	a.player.reset_physics_interpolation()
	return a


func run() -> void:
	var a = await setup(&"cobre")
	var p = a.player
	expect(p.power_weapon.splash_radius > 0.0 and p.power_weapon.stun_seconds == 0.0, "La W de Cobre explota en área")
	expect(a._tactical_hud._power_glyph(p) == &"explosion", "La casilla W de Cobre muestra la explosión")
	var first: Node3D = a.teams[1][0]
	var second: Node3D = a.teams[1][1]
	first.position = p.position + Vector3(6, 0, 0)
	second.position = first.position + Vector3(0, 0, 2.0)
	first.reset_physics_interpolation()
	second.reset_physics_interpolation()
	await physics_frame
	var hp1: int = first.current_health
	var hp2: int = second.current_health
	p.power_weapon.cooldown_remaining = 0.0
	expect(p.power_weapon.try_fire(Vector3.RIGHT), "Cobre lanza su W")
	for i in 30:
		await physics_frame
	expect(first.current_health < hp1, "El impacto daña al objetivo")
	expect(second.current_health < hp2 and hp2 - second.current_health < hp1 - first.current_health, "La explosión daña a quien está cerca, con menos daño")
	expect(not first.is_stunned(), "La W de Cobre no aturde")
	a = await setup(&"jade")
	p = a.player
	expect(p.power_weapon.stun_seconds > 0.0 and p.power_weapon.splash_radius == 0.0, "La W de Jade enreda")
	expect(a._tactical_hud._power_glyph(p) == &"enredo", "La casilla W de Jade muestra las lianas")
	expect(p.power_weapon.projectile_tint.g > p.power_weapon.projectile_tint.r, "La W de Jade conserva su verde en el MOBA")
	first = a.teams[1][0]
	first.position = p.position + Vector3(6, 0, 0)
	first.reset_physics_interpolation()
	await physics_frame
	p.power_weapon.cooldown_remaining = 0.0
	p.power_weapon.try_fire(Vector3.RIGHT)
	var stunned := false
	for i in 30:
		await physics_frame
		stunned = stunned or first.is_stunned()
	expect(stunned, "El enredo de Jade aturde al objetivo")
	root.get_node("DragonRoster").select_dragon(&"cobre")
	print("Ataque W: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
