extends SceneTree
## Habilidad R propia de cada arma: llamarada (Ascua), sismo que aturde (Martillo astral) y
## acorde de mayor radio (Guitarra).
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
	var expected := {&"ascua": &"llamarada", &"martillo": &"sismo", &"guitarra": &"acorde"}
	var tints := []
	for weapon_id in expected:
		# Dentro de una arena el selector no deja cambiar de arma: se fija directamente.
		roster.selected_weapon_id = weapon_id
		change_scene_to_file("res://scenes/classic_moba.tscn")
		await scene_changed
		for i in 3:
			await physics_frame
		var a = current_scene
		var p = a.player
		expect(p.r_kind == expected[weapon_id], "%s: R es %s" % [weapon_id, expected[weapon_id]])
		tints.append(p.weapon_r.tint)
		if weapon_id == &"martillo":
			a.set_physics_process(false)
			var foe: Node3D = a.teams[1][0]
			foe.set_physics_process(false)
			foe.hoard_protection = false
			p.position = Vector3(-6, 1.5, 0)
			foe.position = p.position + Vector3(3, 0, 0)
			p.reset_physics_interpolation()
			foe.reset_physics_interpolation()
			await physics_frame
			p.mana = 100.0
			var health: int = foe.current_health
			expect(p.activate_weapon_r(), "El sismo se lanza")
			expect(foe.current_health < health and foe.is_stunned(), "El sismo daña y aturde")
		if weapon_id == &"ascua":
			expect(p.weapon_r.damage > 35 and p.weapon_r.stun_seconds == 0.0, "La llamarada pega más fuerte y no aturde")
		if weapon_id == &"guitarra":
			expect(p.weapon_r.radius > 5.0, "El acorde llega más lejos")
	expect(tints[0] != tints[1] and tints[1] != tints[2], "Cada R tiene su color")
	roster.selected_weapon_id = &"guitarra"
	print("R por arma: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
