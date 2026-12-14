extends SceneTree
## Esquema «clic para mover» (noticia de Steam de 2014): el clic derecho fija un destino y
## el aliento apunta solo al enemigo más cercano a su alcance.
const PROJECTILE := preload("res://scripts/projectile.gd")
var failures := 0
var checks := 0


func _initialize() -> void:
	root.get_node("DragonRoster").set_control_scheme(&"clic")
	run.call_deferred()


func expect(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr(label)


func run() -> void:
	var roster = root.get_node("DragonRoster")
	change_scene_to_file("res://scenes/proving_grounds.tscn")
	await scene_changed
	await process_frame
	var game = current_scene
	var p = game.player
	game._physics_process(1.7)
	expect(p.click_to_move and p.original_controls and p.get_node_or_null("SpellD") != null, "Clic para mover conserva las teclas del original")
	# Destino fijado: el dragón vuela hasta él y se detiene.
	var start: Vector3 = p.position
	p.move_target = start + Vector3(4, 0, 2)
	for i in 120:
		p._physics_process(1.0 / 60.0)
	expect(p.move_target == null and p.position.distance_to(start + Vector3(4, 0, 2)) <= p.ARRIVE_DISTANCE + 0.05, "Vuela al punto del clic y se detiene")
	# Objetivo automático.
	game._spawn_rival()
	var rival: Node3D = game.rival
	rival.set_physics_process(false)
	rival.position = p.position + Vector3(0, 0, 6)
	rival.reset_physics_interpolation()
	expect(p.auto_target() == rival, "Fija al rival más cercano a su alcance")
	p.facing.look_at(p.facing.global_position + Vector3.RIGHT, Vector3.UP)
	p.weapon.cooldown_remaining = 0.0
	p.mana = 100.0
	expect(p.fire_breath(), "Dispara")
	var shot: Node3D = null
	for node in game.get_node("Effects").get_children():
		if node is PROJECTILE:
			shot = node
	expect(shot != null and shot.direction.dot(Vector3(0, 0, 1)) > 0.95, "El aliento sale hacia el rival aunque el dragón mirara a otro lado")
	rival.position = p.position + Vector3(0, 0, 30)
	expect(p.auto_target() == null, "Fuera de alcance no fija a nadie")
	roster.set_control_scheme(&"original")
	print("Clic para mover: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
