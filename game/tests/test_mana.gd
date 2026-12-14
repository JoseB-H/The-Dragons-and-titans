extends SceneTree
## Maná con las proporciones del original (wiki): regeneración del 2 % del máximo por
## segundo y aliento que gasta lo mismo mientras se mantiene.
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
	var p = a.player
	a.set_physics_process(false)
	p.hoard_protection = false
	p.position = Vector3(-10, 1.5, 0)
	p.reset_physics_interpolation()
	expect(p.uses_mana, "El MOBA usa maná")
	p.mana = 50.0
	p._physics_process(1.0)
	expect(absf(p.mana - 52.0) < 0.01, "Regenera 2 de maná por segundo")
	var cost: float = p.breath_cost()
	expect(absf(cost - p.BREATH_MANA_PER_SECOND * p.weapon.cooldown) < 0.001 and cost > 0.0, "El aliento cuesta 2 de maná por segundo de disparo")
	p.weapon.cooldown_remaining = 0.0
	var before: float = p.mana
	expect(p.fire_breath() and absf(p.mana - (before - cost)) < 0.001, "Cada disparo gasta su parte de maná")
	p.weapon.cooldown_remaining = 0.0
	p.mana = cost * 0.5
	expect(not p.fire_breath() and p.weapon.cooldown_remaining == 0.0, "Sin maná no hay aliento")
	# Disparo sostenido: el gasto y la regeneración se compensan.
	p.mana = 60.0
	var shots := 0
	for i in 600:
		p.mana = minf(100.0, p.mana + p.MANA_REGEN / 60.0)
		p.weapon._physics_process(1.0 / 60.0)
		if p.fire_breath():
			shots += 1
	expect(shots > 20 and absf(p.mana - 60.0) < 3.0, "Disparar sin parar no agota el maná (%d disparos, %.1f de maná)" % [shots, p.mana])
	# Maná máximo por nivel: +5 (en el original, +50 sobre 1000).
	a.set_physics_process(true)
	p.mana = 40.0
	a.wallets[p] = 65
	p.position = a.hoards[0][1]
	a._physics_process(0.016)
	# Las runas de maná (PR #93) también suben el máximo.
	var from_runes: float = preload("res://scripts/runes.gd").count(p).get(&"mana", 0) * preload("res://scripts/runes.gd").MANA
	var expected := 110.0 + from_runes
	expect(a.level_of(p) == 3 and is_equal_approx(p.max_mana, expected) and p.mana >= 50.0, "Dos niveles suben el maná máximo a 110 (más las runas) y rellenan lo añadido")
	p.mana = expected - 1.0
	p._physics_process(1.0)
	expect(is_equal_approx(p.mana, expected), "La regeneración llega al nuevo máximo")
	# Vida: 2 % de la vida base por segundo (24/s sobre 1200 en la wiki).
	p.current_health = 40
	var regen_per_second: float = p.base_max_health * p.HEALTH_REGEN_FRACTION
	for i in 60:
		p._physics_process(1.0 / 60.0)
	expect(p.current_health == 40 + int(regen_per_second), "Regenera el 2 %% de la vida base por segundo (%d)" % p.current_health)
	p.current_health = p.max_health
	p._physics_process(1.0)
	expect(p.current_health == p.max_health, "No pasa del máximo")
	print("Maná: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
