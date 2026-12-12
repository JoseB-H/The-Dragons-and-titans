extends SceneTree
## Equipo por defecto: Cobre v2 con jinete y guitarra; aura de la tecla E con aturdimiento.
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
	expect(roster.selected_weapon().id == &"guitarra", "La guitarra es el arma por defecto")
	expect(roster.get_weapons().size() == 3 and roster.get_weapons()[2].ability == &"aura", "Ascua y Martillo conservan su orden; la guitarra aporta el aura")
	change_scene_to_file("res://scenes/proving_grounds.tscn")
	await scene_changed
	var game = current_scene
	var player = game.player
	var aura = player.get_node_or_null("GuitarAura")
	expect(aura != null and player.e_ability() == aura, "La tecla E usa el aura con la guitarra")
	expect(not player.get_node("Facing/EquipmentMarker").visible, "La guitarra sustituye al marcador genérico")
	var presentation = player.get_node("Facing")
	expect(presentation.rider != null and presentation.rider.get_parent() is BoneAttachment3D, "La jinete va sujeta al hueso del lomo")
	expect(presentation.guitar != null and presentation.guitar.get_parent() == presentation.rider, "La guitarra cuelga de la jinete")
	expect(presentation.skeleton.get_bone_count() == 27 and presentation.skeleton.find_bone("Finger3L") >= 0 and presentation.animation.has_animation(&"Flight"), "Dragón v3 con 27 huesos (ala de cuatro dedos) y clips")
	game._physics_process(1.7)
	player.position = game.OBELISK
	game._physics_process(0.01)
	expect(game.minions.size() == 3, "Súbditos para probar el aura")
	var near = game.minions[0]
	var far = game.minions[1]
	near.position = player.position + Vector3(2.0, 0, 0)
	far.position = player.position + Vector3(6.0, 0, 0)
	var near_health: int = near.current_health
	var far_health: int = far.current_health
	expect(aura.try_activate() and aura.is_active() and aura.get_node("AuraVisual").visible, "El aura se activa y se ve")
	expect(not aura.try_activate() and is_equal_approx(aura.cooldown_remaining, 14.0), "Recarga de 14 s; no se reactiva")
	expect(presentation.playing_guitar, "La jinete pasa la guitarra al frente y toca")
	presentation._process(0.1)
	expect(presentation.rider.position.y >= presentation._rider_rest.y, "La jinete marca el ritmo")
	var stuns := []
	aura.stunned_target.connect(func(target): stuns.append(target))
	for i in 16:
		near.position = player.position + Vector3(2.0, 0, 0)
		far.position = player.position + Vector3(6.0, 0, 0)
		aura._physics_process(0.1)
	expect(near_health - near.current_health >= 18 and near_health - near.current_health <= 20, "12 de daño por segundo dentro del radio")
	expect(far.current_health == far_health, "Fuera del radio no hay daño")
	expect(stuns.size() == 1 and stuns[0] == near and near.is_stunned(), "Aturde tras 1,5 s seguidos dentro")
	expect(near.can_act(), "El aturdido sigue siendo objetivo válido")
	expect(near.find_child("StunHalo", false, false) != null, "Halo sobre el aturdido")
	var before: Vector3 = near.position
	near._physics_process(0.2)
	expect(near.position == before, "El aturdido no se mueve")
	# Salir y volver reinicia la cuenta: 1 s dentro no basta para otro aturdimiento.
	var other = game.minions[2]
	other.position = player.position + Vector3(0, 0, 2.0)
	for i in 10:
		other.position = player.position + Vector3(0, 0, 2.0)
		aura._physics_process(0.1)
	other.position = player.position + Vector3(0, 0, 9.0)
	aura._physics_process(0.1)
	other.position = player.position + Vector3(0, 0, 2.0)
	for i in 10:
		other.position = player.position + Vector3(0, 0, 2.0)
		aura._physics_process(0.1)
	expect(not stuns.has(other), "Salir del aura reinicia la cuenta de aturdimiento")
	for i in 30:
		aura._physics_process(0.1)
	expect(not aura.is_active() and not aura.get_node("AuraVisual").visible, "El aura dura 4 s")
	presentation._process(0.1)
	expect(not presentation.playing_guitar and presentation.rider.position.distance_to(presentation._rider_rest) < 0.03, "Al terminar, la guitarra vuelve a la espalda (la jinete solo conserva el leve rebote del vuelo)")
	for i in 40:
		await process_frame
	expect(presentation.guitar.transform.is_equal_approx(presentation.guitar_slung), "La guitarra queda colgada otra vez")
	print("Guitarra y aura: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
