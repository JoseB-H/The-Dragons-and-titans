extends SceneTree
## Aviso de alcance: anillo rojo alrededor de las torres enemigas cuando el jugador se acerca.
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
	await process_frame
	var a = current_scene
	var p = a.player
	a.set_physics_process(false)
	var enemy: Node3D = a.defenses[1][0]
	var ally: Node3D = a.defenses[0][0]
	var ring: MeshInstance3D = enemy.get_node("AnilloAlcance")
	p.position = Vector3(0, 1.5, 0)
	await process_frame
	expect(not ring.visible, "Lejos de la torre no hay anillo")
	p.position = enemy.position + Vector3(-enemy.reach() * 1.2, 0, 0)
	await process_frame
	expect(ring.visible and ring.material_override.albedo_color.a < 0.25, "Al acercarse aparece tenue")
	expect(absf((ring.mesh as TorusMesh).outer_radius - enemy.reach()) < 0.01, "El anillo marca el alcance de la torre")
	p.position = enemy.position + Vector3(-enemy.reach() * 0.6, 0, 0)
	await process_frame
	expect(ring.visible and ring.material_override.albedo_color.a >= 0.5, "Dentro del alcance se aviva")
	p.position = ally.position + Vector3(2, 0, 0)
	await process_frame
	expect(not ally.get_node("AnilloAlcance").visible, "Las torres aliadas no avisan")
	print("Anillo de alcance: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
