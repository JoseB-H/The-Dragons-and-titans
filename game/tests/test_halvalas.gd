extends SceneTree
## Halvalas (ARAM): 2 santuarios por equipo alimentan la jaula (wiki); torres → santuarios → jaula.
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
	change_scene_to_file("res://scenes/aram.tscn")
	await scene_changed
	var a = current_scene
	await process_frame
	expect(a.shrines[0].size() == 2 and a.shrines[1].size() == 2, "Dos santuarios por equipo")
	var rival_shrines: Array = a.shrines[1]
	expect(rival_shrines.all(func(s): return s.shielded) and a.rival_core.shielded, "Santuarios y jaula empiezan protegidos")
	expect(a._match_actors().has(rival_shrines[0]), "Los santuarios cuentan como actores de la partida")
	var hp: int = rival_shrines[0].current_health
	expect(not rival_shrines[0].take_damage(50, 1) and rival_shrines[0].current_health == hp, "Escudo del santuario mientras vivan torres")
	for tower in a.defenses[1]:
		tower.take_damage(10000, 1)
	await process_frame
	expect(rival_shrines.all(func(s): return not s.shielded), "Sin torres, los santuarios pierden el escudo")
	expect(a.rival_core.shielded, "La jaula sigue protegida mientras viva un santuario")
	var nobody: Array[Node3D] = []
	expect(a._frontier_target(a.player, nobody, 0) in rival_shrines, "Los bots van a por los santuarios expuestos")
	rival_shrines[0].take_damage(10000, 1)
	await process_frame
	expect(a.rival_core.shielded, "Con un santuario en pie, la jaula resiste")
	rival_shrines[1].take_damage(10000, 1)
	await process_frame
	expect(not a.rival_core.shielded, "Sin santuarios, la jaula pierde el escudo")
	expect(a.home_core.shielded and a.shrines[0].all(func(s): return s.shielded), "El equipo aliado no se ve afectado")
	print("Halvalas: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
