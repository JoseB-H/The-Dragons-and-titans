extends SceneTree
## Titán de piedra (assets/titans/titan.glb): carga, clips y runas teñidas por equipo.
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
	var EFFIGY := load("res://scripts/nether_effigy.gd")
	var ally = EFFIGY.new()
	root.add_child(ally)
	ally.sculpt(1)
	var rival = EFFIGY.new()
	root.add_child(rival)
	rival.sculpt(2)
	await process_frame
	expect(ally.model != null and ally.model.position.y < 0.0, "El modelo se monta con los pies bajo el torso")
	var skeleton: Skeleton3D = ally.model.find_children("*", "Skeleton3D", true, false)[0]
	expect(skeleton.get_bone_count() == 11 and skeleton.find_bone("ArmL") >= 0, "Esqueleto de 11 huesos")
	for clip in [&"Idle", &"Walk", &"Attack"]:
		expect(ally.animation.has_animation(clip), "Clip " + clip)
	expect(ally.animation.current_animation == "Idle", "Empieza en reposo")
	expect(ally.rune_material != null and ally.rune_material.emission.is_equal_approx(Color("#45edec")), "Runas cian del aliado")
	expect(rival.rune_material != null and rival.rune_material.emission.is_equal_approx(Color("#ff6748")), "Runas rojas del rival")
	expect(ally.rune_material != rival.rune_material, "Materiales de runa aislados")
	ally.play(&"Walk")
	expect(ally.animation.current_animation == "Walk" and ally.animation.get_animation(&"Walk").loop_mode == Animation.LOOP_LINEAR, "Camina en bucle")
	ally.play(&"Attack")
	expect(ally.animation.current_animation == "Attack", "Golpea")
	# Titanes de las jaulas (variantes demonio y serafín).
	var props := load("res://scripts/pg_props.gd")
	var holder := Node3D.new()
	root.add_child(holder)
	for kind in ["demon", "seraph"]:
		var cage_titan: Node3D = props.titan(holder, kind, Vector3.ZERO, 3.6)
		var meshes := cage_titan.find_children("*", "MeshInstance3D", true, false)
		var players := cage_titan.find_children("*", "AnimationPlayer", true, false)
		expect(meshes.size() > 0 and players.size() == 1 and players[0].current_animation == "Idle", "Titán %s con modelo y reposo" % kind)
		expect(is_equal_approx(cage_titan.rotation.y, -PI * 0.5 if kind == "demon" else PI * 0.5), "Titán %s mira al campo rival" % kind)
	print("Titán: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
