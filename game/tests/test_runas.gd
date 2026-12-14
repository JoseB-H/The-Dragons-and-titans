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
	# Página elegida antes de la partida: ofensiva.
	var roster = root.get_node("DragonRoster")
	expect(roster.selected_rune_page == &"equilibrada", "Página por defecto: equilibrada")
	expect(roster.select_rune_page(&"ofensiva") and not roster.select_rune_page(&"inventada"), "Se elige la página ofensiva")
	change_scene_to_file("res://scenes/classic_moba.tscn")
	await scene_changed
	await process_frame
	p = current_scene.player
	RUNES.on_level(p, 15)
	expect(p.rune_page == &"ofensiva" and RUNES.count(p).get(&"ataque", 0) == 14 and not RUNES.count(p).has(&"regeneracion"), "La página ofensiva da 14 runas de ataque")
	for page in RUNES.PAGES:
		expect(RUNES.PAGES[page].size() == RUNES.SLOTS, "La página %s tiene 30 runas" % page)
	roster.select_rune_page(&"equilibrada")
	# La pantalla previa a un modo con niveles ofrece las tres páginas.
	preload("res://scripts/prematch.gd").prepare("res://scenes/classic_moba.tscn", "El Pacto", "MOBA 5v5")
	change_scene_to_file("res://scenes/prematch.tscn")
	await scene_changed
	await process_frame
	var pages: Node = current_scene.find_child("PaginasRunas", true, false)
	expect(pages != null and pages.get_child_count() == 3, "La previa del MOBA muestra las tres páginas de runas")
	if pages != null:
		pages.get_child(2).pressed.emit()
		expect(roster.selected_rune_page == &"defensiva" and pages.get_child(2).button_pressed, "Elegir «Defensiva» la marca y la guarda")
	roster.select_rune_page(&"equilibrada")
	preload("res://scripts/prematch.gd").prepare("res://scenes/proving_grounds.tscn", "Proving Grounds", "Tutorial")
	change_scene_to_file("res://scenes/prematch.tscn")
	await scene_changed
	await process_frame
	expect(current_scene.find_child("PaginasRunas", true, false) == null, "El tutorial no muestra runas")
	print("Runas: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
