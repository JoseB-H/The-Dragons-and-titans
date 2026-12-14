extends SceneTree
## La jinete lleva a la espalda el arma equipada: Guitarra, Martillo astral o Ascua.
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
	var presentation_script := preload("res://scripts/dragon_presentation.gd")
	expect(presentation_script.WEAPON_MODELS.size() == 4, "Las cuatro armas tienen modelo")
	for weapon_id in [&"martillo", &"ascua", &"guitarra"]:
		roster.select_weapon(weapon_id)
		change_scene_to_file("res://scenes/proving_grounds.tscn")
		await scene_changed
		await process_frame
		var player = current_scene.player
		var presentation = player.get_node("Facing")
		var slung: Node3D = presentation.rider.get_node_or_null("Guitar" if weapon_id == &"guitarra" else "Weapon")
		expect(slung != null, "%s cuelga de la jinete" % weapon_id)
		expect(slung != null and slung.find_children("*", "MeshInstance3D", true, false).size() > 0, "%s tiene malla" % weapon_id)
		expect(not presentation.get_node("EquipmentMarker").visible, "%s sustituye al marcador genérico" % weapon_id)
		expect((presentation.guitar != null) == (weapon_id == &"guitarra"), "%s: solo la guitarra se toca en el aura" % weapon_id)
	# Un dragón sin silla (sin jinete) conserva el marcador del arma.
	roster.select_weapon(&"martillo")
	var other: Variant = null
	for profile in roster.get_profiles():
		if not presentation_script.SADDLES.has(profile.id):
			other = profile.id
			break
	if other != null:
		roster.select_dragon(other)
		change_scene_to_file("res://scenes/proving_grounds.tscn")
		await scene_changed
		await process_frame
		var facing = current_scene.player.get_node("Facing")
		expect(facing.rider == null and facing.get_node("EquipmentMarker").visible, "Sin jinete se ve el marcador del arma")
	print("Armas de la jinete: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
