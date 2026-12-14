extends SceneTree
## El aliento (ataque principal) es del dragón: su color sale del perfil, no del arma.
const PROJECTILE := preload("res://scripts/projectile.gd")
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
	for kind in [&"cobre", &"jade"]:
		roster.select_dragon(kind)
		change_scene_to_file("res://scenes/proving_grounds.tscn")
		await scene_changed
		await process_frame
		var player = current_scene.player
		# Pasa la introducción del tutorial, como test_hechizos.
		current_scene._physics_process(1.7)
		var profile: Resource = roster.selected_profile()
		expect(player.weapon.projectile_tint == profile.breath_color and profile.breath_color != Color.WHITE, "%s: el aliento tiene el color del dragón" % kind)
		expect(player.weapon.luminous_trail, "%s: el aliento deja estela" % kind)
		player.weapon.cooldown_remaining = 0.0
		expect(player.weapon.try_fire(Vector3.RIGHT), "%s: dispara" % kind)
		var shots: Array = current_scene.get_node("Effects").get_children().filter(func(n): return n is PROJECTILE)
		var lit := false
		for shot in shots:
			for child in shot.get_children():
				if child is MeshInstance3D and child.material_override is StandardMaterial3D and child.material_override.emission_enabled:
					lit = lit or child.material_override.emission == profile.breath_color
		expect(lit, "%s: el proyectil brilla con el color del aliento" % kind)
	expect(roster.selected_profile().breath_color != load("res://data/dragons/cobre.tres").breath_color, "Cobre y Jade tienen alientos distintos")
	roster.select_dragon(&"cobre")
	print("Aliento del dragón: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
