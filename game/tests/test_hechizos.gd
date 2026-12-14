extends SceneTree
## Hechizos D/F (Blink y Rejuvenate, nombres del Códice; cifras provisionales).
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
	expect(roster.uses_original_controls() and roster.selected_spells == [&"rejuvenate", &"recall"], "Por defecto: controles originales, D cura y F portal")
	roster.set_control_scheme(&"mixto")
	change_scene_to_file("res://scenes/proving_grounds.tscn")
	await scene_changed
	expect(current_scene.player.get_node_or_null("SpellD") == null, "Sin hechizos en el esquema WASD")
	roster.set_control_scheme(&"original")
	change_scene_to_file("res://scenes/proving_grounds.tscn")
	await scene_changed
	var game = current_scene
	var player = game.player
	game._physics_process(1.7)
	var cure = player.get_node("SpellD")
	var recall = player.get_node("SpellF")
	expect(cure.kind == &"rejuvenate" and recall.kind == &"recall" and recall.display_name() == "Recall", "D es Rejuvenate y F es Recall")
	# Recall: canaliza 2 s y devuelve al jinete a su base.
	var home: Vector3 = recall.home_of(player)
	player.position = home + Vector3(14, 0, 3)
	expect(recall.try_cast() and recall.is_recalling() and player.get_node_or_null("PortalRecall") != null, "Recall abre el portal bajo el dragón")
	for i in 10:
		recall._physics_process(0.1)
	expect(recall.is_recalling() and player.position.distance_to(home) > 10.0, "A mitad de la canalización aún no viaja")
	for i in 11:
		recall._physics_process(0.1)
	expect(not recall.is_recalling() and player.position.distance_to(home) < 0.1, "Tras 2 s vuelve a la base")
	await process_frame
	expect(player.get_node_or_null("PortalRecall") == null, "El portal se cierra al llegar")
	# Una herida interrumpe el portal.
	recall.cooldown_remaining = 0.0
	player.position = home + Vector3(14, 0, 3)
	var away: Vector3 = player.position
	player.faction = 1
	expect(recall.try_cast(), "Recall se vuelve a lanzar")
	var hum: Node = recall._hum
	expect(hum != null and hum.get_parent() == player and hum.stream == preload("res://scripts/sfx.gd").STREAMS[&"portal"], "El zumbido del portal sigue al dragón")
	for i in 5:
		recall._physics_process(0.1)
	player.take_damage(5, 2)
	for i in 20:
		recall._physics_process(0.1)
	await process_frame
	expect(not recall.is_recalling() and player.position.is_equal_approx(away) and player.get_node_or_null("PortalRecall") == null, "Una herida interrumpe el portal")
	expect(not is_instance_valid(hum), "Al interrumpirse, el zumbido se corta")
	expect(is_equal_approx(recall.cooldown_remaining, recall.cooldown - 2.1) or recall.cooldown_remaining > 25.0, "Recall entra en recarga")
	roster.select_spell(0, &"blink")
	roster.select_spell(1, &"rejuvenate")
	change_scene_to_file("res://scenes/proving_grounds.tscn")
	await scene_changed
	game = current_scene
	player = game.player
	game._physics_process(1.7)
	var blink = player.get_node("SpellD")
	var heal = player.get_node("SpellF")
	expect(blink.kind == &"blink" and heal.kind == &"rejuvenate" and blink.display_name() == "Blink", "Elegidos: D es Blink y F es Rejuvenate")
	player.position = game.BASE + Vector3(4, 0, 0)
	var start: Vector3 = player.position
	expect(blink.try_cast(Vector3.RIGHT), "Blink se lanza")
	expect(get_nodes_in_group("spell_fx").filter(func(n): return n.has_meta("blink_puff")).size() == 2, "Blink deja una nube al salir y otra al llegar")
	expect(is_equal_approx(player.position.distance_to(start), blink.BLINK_DISTANCE), "Blink desplaza 8 m")
	expect(not blink.try_cast(Vector3.RIGHT) and is_equal_approx(blink.cooldown_remaining, 12.0), "Recarga de 12 s")
	var mana_before: float = player.mana
	player.current_health = player.max_health - 60
	expect(heal.try_cast(), "Rejuvenate se lanza")
	expect(player.get_node_or_null("Efecto_rejuvenate") != null, "Rejuvenate envuelve al dragón en chispas verdes")
	expect(not player.uses_mana or is_equal_approx(player.mana, mana_before - 25.0), "Cobra maná si el modo lo usa")
	var hp: int = player.current_health
	for i in 40:
		heal._physics_process(0.1)
	expect(player.current_health == hp + 40 and not heal.is_healing(), "Cura 40 en 4 s")
	for i in 130:
		blink._physics_process(0.1)
	expect(blink.cooldown_remaining == 0.0 and blink.try_cast(Vector3.LEFT), "Tras la recarga vuelve a estar listo")
	player.stun(1.0)
	heal.cooldown_remaining = 0.0
	expect(not heal.try_cast(), "Aturdido no puede lanzar hechizos")
	# Iron Hide e Immunity, elegidos en el selector de «Dragones y equipo».
	expect(roster.select_spell(0, &"iron_hide") and roster.select_spell(1, &"immunity"), "Se eligen Iron Hide e Immunity")
	expect(roster.select_spell(0, &"immunity") and roster.selected_spells == [&"immunity", &"iron_hide"], "Elegir el de la otra ranura los intercambia")
	expect(not roster.select_spell(0, &"inventado"), "Rechaza hechizos desconocidos")
	change_scene_to_file("res://scenes/dragon_selection.tscn")
	await scene_changed
	expect(current_scene.find_child("SpellRow", true, false).visible, "Selector de hechizos visible con el esquema original")
	var picker_d: OptionButton = current_scene.find_child("SpellD", true, false)
	var picker_f: OptionButton = current_scene.find_child("SpellF", true, false)
	expect(picker_d != null and picker_d.get_item_metadata(picker_d.selected) == &"immunity" and picker_f.get_item_metadata(picker_f.selected) == &"iron_hide", "El selector muestra la elección")
	picker_f.select(0)
	picker_f.item_selected.emit(0)
	expect(roster.selected_spells == [&"immunity", &"blink"], "El selector cambia la ranura F")
	roster.select_spell(0, &"iron_hide")
	roster.select_spell(1, &"immunity")
	change_scene_to_file("res://scenes/proving_grounds.tscn")
	await scene_changed
	game = current_scene
	player = game.player
	game._physics_process(1.7)
	var hide = player.get_node("SpellD")
	var immunity = player.get_node("SpellF")
	expect(hide.kind == &"iron_hide" and immunity.kind == &"immunity", "El dragón usa los hechizos elegidos")
	player.faction = 1
	var full: int = player.current_health
	player.take_damage(50, 2)
	var normal_loss: int = full - player.current_health
	expect(hide.try_cast(), "Iron Hide se lanza")
	expect(player.get_node_or_null("Efecto_iron_hide") != null, "Iron Hide muestra su brillo de acero")
	var before_hit: int = player.current_health
	player.take_damage(50, 2)
	expect(before_hit - player.current_health == 30 and normal_loss == 50, "Iron Hide reduce el daño un 40 %")
	for i in 41:
		hide._physics_process(0.1)
	expect(is_equal_approx(player.damage_taken_multiplier, 1.0), "Iron Hide se acaba a los 4 s")
	player.stun(3.0)
	expect(player.is_stunned() and immunity.try_cast() and not player.is_stunned(), "Immunity se lanza aturdido y quita el aturdimiento")
	player.stun(1.0)
	expect(not player.is_stunned(), "Immunity protege de nuevos aturdimientos")
	roster.select_spell(0, &"rejuvenate")
	roster.select_spell(1, &"recall")
	print("Hechizos: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
