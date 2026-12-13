extends SceneTree
## Emblema de fin de partida (video A 11:10): el cartel de Frontera y Nethergate conserva
## su texto, pero lo dibuja el emblema (placa con cuchillas doradas), no el Label.
const EMBLEM := preload("res://scripts/outcome_emblem.gd")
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
	var banner: Label = EMBLEM.new()
	banner.text = "VICTORIA"
	root.add_child(banner)
	await process_frame
	expect(banner.text == "VICTORIA", "El cartel conserva el texto para la lógica")
	expect(banner.get_theme_color("font_color").a == 0.0, "El texto del Label no se ve: lo dibuja el emblema")
	expect(banner.mouse_filter == Control.MOUSE_FILTER_IGNORE, "El emblema no bloquea el ratón")
	var kit: GDScript = load("res://scripts/hud_kit.gd")
	expect(kit.source_code.contains("static func outcome_emblem("), "El kit del HUD tiene el emblema")
	var frontier: GDScript = load("res://scripts/frontier.gd")
	expect(frontier.source_code.contains("outcome_emblem.gd") and not frontier.source_code.contains("outcome_banner.modulate"), "Frontera usa el emblema sin teñir el cartel")
	print("Emblema: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
