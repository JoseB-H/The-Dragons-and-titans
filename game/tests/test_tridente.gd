extends SceneTree
## Tridente, cuarta arma: modelo a la espalda de la jinete, R «marea» (la de mayor radio),
## icono propio y nombre de su R en la previa.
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
	var weapons: Array = roster.get_weapons()
	expect(weapons.size() == 4 and weapons[3].id == &"tridente" and weapons[3].r_ability == &"marea", "El tridente es la cuarta arma, con la R marea")
	expect(preload("res://scripts/dragon_presentation.gd").WEAPON_MODELS.has(&"tridente"), "El tridente tiene modelo")
	var model: Node3D = preload("res://scripts/dragon_showcase.gd").flying(&"jade", &"tridente")
	root.add_child(model)
	var rider := model.find_child("Rider", true, false)
	expect(rider != null and model.find_children("*", "MeshInstance3D", true, false).any(func(m): return m.mesh != null and m.mesh.resource_name.contains("Tridente")) , "La jinete lleva el tridente a la espalda")
	model.queue_free()
	roster.select_dragon(&"jade")
	roster.selected_weapon_id = &"tridente"
	change_scene_to_file("res://scenes/classic_moba.tscn")
	await scene_changed
	for i in 3:
		await physics_frame
	var a = current_scene
	a.set_physics_process(false)
	var p = a.player
	expect(p.equipment_id == &"tridente" and p.r_kind == &"marea", "Con el tridente, la R es la marea")
	var widest := 0.0
	for kind in p.R_ABILITIES:
		if kind != &"marea":
			widest = maxf(widest, p.R_ABILITIES[kind].radius)
	expect(p.weapon_r.radius > widest and p.weapon_r.damage < p.R_ABILITIES[&"llamarada"].damage, "La marea llega más lejos y hace menos daño")
	var hud: Control = a._tactical_hud
	hud.queue_redraw()
	await process_frame
	expect(hud.slot_rects.size() >= 5, "El HUD dibuja la barra con el tridente")
	roster.selected_weapon_id = &"guitarra"
	roster.select_dragon(&"cobre")
	print("Tridente: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
