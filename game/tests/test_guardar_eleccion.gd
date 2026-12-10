extends SceneTree
## La elección de dragón, arma y hechizos se guarda y se recupera al reiniciar.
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
	expect(roster.selected_id == &"cobre" and roster.selected_weapon_id == &"guitarra", "Sin ajustes: Cobre con Guitarra")
	expect(roster.select_dragon(&"jade") and roster.select_weapon(&"martillo") and roster.select_spell(0, &"immunity"), "Se elige Jade, Martillo e Immunity")
	var saved := ConfigFile.new()
	expect(saved.load(roster.SETTINGS) == OK and saved.get_value("eleccion", "dragon", "") == "jade" and saved.get_value("eleccion", "arma", "") == "martillo", "Elección guardada")
	# Simula un reinicio: valores por defecto y nueva carga del archivo.
	roster.selected_id = &"cobre"
	roster.selected_weapon_id = &"guitarra"
	roster.selected_spells.assign([&"blink", &"rejuvenate"])
	roster._load_choices()
	expect(roster.selected_id == &"jade" and roster.selected_weapon_id == &"martillo", "Al reiniciar recupera dragón y arma")
	expect(roster.selected_spells == [&"immunity", &"rejuvenate"], "Al reiniciar recupera los hechizos")
	saved.set_value("eleccion", "dragon", "inventado")
	saved.set_value("eleccion", "hechizos", ["blink", "blink"])
	saved.save(roster.SETTINGS)
	roster._load_choices()
	expect(roster.selected_id == &"jade" and roster.selected_spells == [&"immunity", &"rejuvenate"], "Ignora valores no válidos")
	print("Guardar elección: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
