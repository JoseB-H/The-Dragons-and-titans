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
	change_scene_to_file("res://scenes/proving_grounds.tscn")
	await scene_changed
	expect(current_scene.player.get_node_or_null("SpellD") == null, "Sin hechizos en el esquema WASD")
	roster.set_control_scheme(&"original")
	change_scene_to_file("res://scenes/proving_grounds.tscn")
	await scene_changed
	var game = current_scene
	var player = game.player
	game._physics_process(1.7)
	var blink = player.get_node("SpellD")
	var heal = player.get_node("SpellF")
	expect(blink.kind == &"blink" and heal.kind == &"rejuvenate" and blink.display_name() == "Blink", "D es Blink y F es Rejuvenate")
	player.position = game.BASE + Vector3(4, 0, 0)
	var start: Vector3 = player.position
	expect(blink.try_cast(Vector3.RIGHT), "Blink se lanza")
	expect(is_equal_approx(player.position.distance_to(start), blink.BLINK_DISTANCE), "Blink desplaza 8 m")
	expect(not blink.try_cast(Vector3.RIGHT) and is_equal_approx(blink.cooldown_remaining, 12.0), "Recarga de 12 s")
	var mana_before: float = player.mana
	player.current_health = player.max_health - 60
	expect(heal.try_cast(), "Rejuvenate se lanza")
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
	roster.set_control_scheme(&"mixto")
	print("Hechizos: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
