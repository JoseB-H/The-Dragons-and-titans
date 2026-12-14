extends SceneTree
## Runas: 30 espacios y 2 activas por nivel (guía de runas y wiki).
const RUNES := preload("res://scripts/runes.gd")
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
	expect(RUNES.DEFAULT_PAGE.size() == RUNES.SLOTS and RUNES.SLOTS == 30 and RUNES.PER_LEVEL * 15 == RUNES.SLOTS, "La página tiene 30 espacios: 2 por cada uno de los 15 niveles")
	# Fuera de los modos con niveles no se activan runas.
	change_scene_to_file("res://scenes/proving_grounds.tscn")
	await scene_changed
	await process_frame
	expect(current_scene.player.runes_active == 0, "Sin runas en el tutorial")
	change_scene_to_file("res://scenes/classic_moba.tscn")
	await scene_changed
	await process_frame
	var a = current_scene
	var p = a.player
	expect(p.runes_active == 2, "Nivel 1: 2 runas activas")
	var damage: int = p.weapon.damage
	var health: int = p.max_health
	var mana: float = p.max_mana
	var cooldown: float = p.power_weapon.cooldown
	RUNES.on_level(p, 3)
	expect(p.runes_active == 6, "Nivel 3: 6 runas activas")
	var counts := RUNES.count(p)
	expect(p.weapon.damage == damage + RUNES.ATTACK * (int(counts.get(&"ataque", 0)) - 1), "Las runas de ataque suman daño al aliento")
	expect(p.max_health > health and p.max_mana > mana and p.power_weapon.cooldown < cooldown, "Vida, maná y recarga mejoran")
	RUNES.on_level(p, 3)
	expect(p.runes_active == 6, "No se activan dos veces")
	RUNES.on_level(p, 40)
	expect(p.runes_active == 30, "Nunca más de 30")
	var total := 0
	for kind in RUNES.count(p):
		total += RUNES.count(p)[kind]
	expect(total == 30 and RUNES.count(p).size() == RUNES.TYPES.size(), "La página usa los cinco tipos")
	# Subir de nivel por depósito activa las runas del nuevo nivel.
	change_scene_to_file("res://scenes/classic_moba.tscn")
	await scene_changed
	await process_frame
	a = current_scene
	p = a.player
	a.wallets[p] = 65
	p.position = a.hoards[0][1]
	a._physics_process(0.016)
	expect(a.level_of(p) == 3 and p.runes_active == 6, "Al subir a nivel 3 hay 6 runas activas")
	print("Runas: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
