extends SceneTree
## ARAM «todos al azar»: los bots salen con cualquiera de los cuatro dragones.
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
	var aram := preload("res://scripts/aram.gd").new()
	var seen := {}
	for i in 80:
		seen[aram._bot_model(0, 0)] = true
	aram.free()
	expect(seen.size() == 4, "Salen los cuatro dragones (%s)" % [seen.keys()])
	for kind in seen:
		expect(preload("res://scripts/dragon_presentation.gd").MODELS.has(kind), "%s tiene modelo" % kind)
	print("ARAM al azar: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
