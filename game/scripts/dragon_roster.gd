extends Node
## Selección temporal de la sesión; recargar la arena conserva este autoload.

const Arena := preload("res://scripts/arena.gd")
const COPPER := preload("res://data/dragons/cobre.tres")
const JADE := preload("res://data/dragons/jade.tres")
## Dragón de hielo jugable (antes solo lo usaban los bots).
const SENTINEL := preload("res://data/dragons/sentinela.tres")
## Dragón de sombra pesado (diseño propio): su W roba vida.
const ONYX := preload("res://data/dragons/onix.tres")
## Dragón serpiente sin alas (diseño propio): su W atraviesa a los enemigos.
const TYPHOON := preload("res://data/dragons/tifon.tres")
## Dragón koi (diseño propio): su W lanza tres burbujas en abanico.
const KOI := preload("res://data/dragons/carpa.tres")

var selected_id: StringName = &"cobre"


func get_profiles() -> Array[Resource]:
	return [COPPER, JADE, SENTINEL, ONYX, TYPHOON, KOI]


func selected_profile() -> Resource:
	for profile: Resource in get_profiles():
		if profile.id == selected_id:
			return profile
	return COPPER


func select_dragon(id: StringName) -> bool:
	for profile: Resource in get_profiles():
		if profile.id == id:
			selected_id = id
			_save_choices()
			return true
	return false

const EMBER := preload("res://data/weapons/ascua.tres")
const HAMMER := preload("res://data/weapons/martillo.tres")
const GUITAR := preload("res://data/weapons/guitarra.tres")
## Cuarta arma (diseño propio): tridente de marea, con una R de mayor alcance.
const TRIDENT := preload("res://data/weapons/tridente.tres")
## La guitarra de la jinete es el arma por defecto del proyecto.
var selected_weapon_id: StringName = &"guitarra"

func get_weapons() -> Array[Resource]:
	return [EMBER, HAMMER, GUITAR, TRIDENT]

func selected_weapon() -> Resource:
	for item: Resource in get_weapons():
		if item.id == selected_weapon_id:
			return item
	return GUITAR

func select_weapon(id: StringName) -> bool:
	# Solo el selector permite equipar. El combate utiliza una instantánea.
	if get_tree().current_scene is Arena:
		return false
	for item: Resource in get_weapons():
		if item.id == id:
			selected_weapon_id = id
			_save_choices()
			return true
	return false


const RECORDS := "user://duelos.cfg"

func completed_duels() -> int:
	var records := ConfigFile.new()
	if records.load(RECORDS) != OK:
		return 0
	return maxi(0, int(records.get_value("duelos","completados",0)))

func record_duel() -> void:
	var records := ConfigFile.new()
	records.set_value("duelos","completados", completed_duels()+1)
	if records.save(RECORDS) != OK:
		push_warning("No se pudo guardar el progreso LAN.")

const TRAINING_RECORD := "user://proving_grounds.cfg"

func training_record() -> ConfigFile:
	var record := ConfigFile.new()
	record.load(TRAINING_RECORD)
	return record

func award_training() -> Error:
	var record := training_record()
	if record.get_value("mission","proven",false): return OK
	record.set_value("mission","proven",true)
	record.set_value("mission","crystals",50)
	return record.save(TRAINING_RECORD)

func buy_training_trail() -> Error:
	var record := training_record()
	var balance := int(record.get_value("mission","crystals",0))
	if balance < 50 or record.get_value("mission","trail",false): return ERR_UNAVAILABLE
	record.set_value("mission","crystals",balance-50)
	record.set_value("mission","trail",true)
	return record.save(TRAINING_RECORD)


## Esquema de controles. "mixto" (por defecto): WASD y además vuelo al cursor.
## "original": como Dragons and Titans, solo clic derecho o Shift para volar al
## cursor y espacio para retroceder; WASD queda libre.
const SETTINGS := "user://ajustes.cfg"
## «clic»: clic para mover con objetivo automático. La noticia de Steam de 2014 cuenta que
## el original añadió ese esquema y dejó el anterior como «legacy»; Q, W, E, R, D, F y 1–5
## no cambian (verificado). Detalles del movimiento y del objetivo: provisionales.
const CONTROL_SCHEMES: Array[StringName] = [&"mixto", &"original", &"clic"]
## Por defecto, los controles del original (wiki «Getting Started»): Q o clic izquierdo
## ataque principal, W secundario, E y R habilidades del arma, D y F hechizos.
var control_scheme: StringName = &"original"
var _settings_loaded := false

func get_control_scheme() -> StringName:
	if not _settings_loaded:
		_settings_loaded = true
		var settings := ConfigFile.new()
		if settings.load(SETTINGS) == OK:
			var saved := StringName(settings.get_value("controles", "esquema", "original"))
			if saved in CONTROL_SCHEMES:
				control_scheme = saved
	return control_scheme

func set_control_scheme(scheme: StringName) -> bool:
	if not scheme in CONTROL_SCHEMES:
		return false
	_settings_loaded = true
	control_scheme = scheme
	var settings := ConfigFile.new()
	settings.load(SETTINGS)
	settings.set_value("controles", "esquema", String(scheme))
	if settings.save(SETTINGS) != OK:
		push_warning("No se pudo guardar el esquema de controles.")
	return true

## Teclas del original (Q, W, E, R, D, F): el esquema clásico y el de clic para mover.
func uses_original_controls() -> bool:
	return get_control_scheme() in [&"original", &"clic"]


func uses_click_to_move() -> bool:
	return get_control_scheme() == &"clic"


## Volumen general (0 a 1), guardado con los ajustes y aplicado al bus Master.
const DEFAULT_VOLUME := 0.8
var volume := DEFAULT_VOLUME
var _volume_loaded := false


func _ready() -> void:
	apply_volume()
	_load_choices()


## La elección de dragón, arma y hechizos se recuerda entre sesiones (user://ajustes.cfg).
func _load_choices() -> void:
	var settings := ConfigFile.new()
	if settings.load(SETTINGS) != OK:
		return
	var dragon := StringName(settings.get_value("eleccion", "dragon", String(selected_id)))
	for profile: Resource in get_profiles():
		if profile.id == dragon:
			selected_id = dragon
	var weapon := StringName(settings.get_value("eleccion", "arma", String(selected_weapon_id)))
	for item: Resource in get_weapons():
		if item.id == weapon:
			selected_weapon_id = weapon
	var spells: Array = settings.get_value("eleccion", "hechizos", [])
	if spells.size() == 2 and StringName(spells[0]) in SPELLS and StringName(spells[1]) in SPELLS and spells[0] != spells[1]:
		selected_spells.assign([StringName(spells[0]), StringName(spells[1])])
	var page := StringName(settings.get_value("eleccion", "runas", String(selected_rune_page)))
	if page in RUNE_PAGES:
		selected_rune_page = page


func _save_choices() -> void:
	var settings := ConfigFile.new()
	settings.load(SETTINGS)
	settings.set_value("eleccion", "dragon", String(selected_id))
	settings.set_value("eleccion", "arma", String(selected_weapon_id))
	settings.set_value("eleccion", "hechizos", [String(selected_spells[0]), String(selected_spells[1])])
	settings.set_value("eleccion", "runas", String(selected_rune_page))
	if settings.save(SETTINGS) != OK:
		push_warning("No se pudo guardar la elección.")


func get_volume() -> float:
	if not _volume_loaded:
		_volume_loaded = true
		var settings := ConfigFile.new()
		if settings.load(SETTINGS) == OK:
			volume = clampf(float(settings.get_value("audio", "volumen", DEFAULT_VOLUME)), 0.0, 1.0)
	return volume


func set_volume(value: float) -> void:
	_volume_loaded = true
	volume = clampf(value, 0.0, 1.0)
	var settings := ConfigFile.new()
	settings.load(SETTINGS)
	settings.set_value("audio", "volumen", volume)
	if settings.save(SETTINGS) != OK:
		push_warning("No se pudo guardar el volumen.")
	apply_volume()


func apply_volume() -> void:
	var level := get_volume()
	AudioServer.set_bus_mute(0, level <= 0.001)
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(level, 0.001)))


## Hechizos del jinete en D y F (nombres del Códice; efectos provisionales, ver spell.gd).
const SPELLS: Array[StringName] = [&"blink", &"rejuvenate", &"iron_hide", &"immunity", &"recall"]
## Como en la captura del usuario: D cura (Rejuvenate) y F abre el portal a la base (Recall).
var selected_spells: Array[StringName] = [&"rejuvenate", &"recall"]
## Página de runas para la próxima partida (ver runes.gd). Provisional.
const RUNE_PAGES: Array[StringName] = [&"equilibrada", &"ofensiva", &"defensiva"]
var selected_rune_page: StringName = &"equilibrada"


func select_rune_page(page: StringName) -> bool:
	if not page in RUNE_PAGES:
		return false
	selected_rune_page = page
	_save_choices()
	return true


## Elige el hechizo de una ranura (0 = D, 1 = F). Si ya estaba en la otra, las intercambia.
func select_spell(slot: int, kind: StringName) -> bool:
	if slot < 0 or slot > 1 or not kind in SPELLS:
		return false
	var other := 1 - slot
	if selected_spells[other] == kind:
		selected_spells[other] = selected_spells[slot]
	selected_spells[slot] = kind
	_save_choices()
	return true
