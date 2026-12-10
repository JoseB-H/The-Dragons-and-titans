extends "res://scripts/prematch.gd"
## Lobby de ARAM (Halvalas): la previa con el dragón sorteado al azar, un único
## nuevo sorteo (dato verificado: «dragón aleatorio con 1 cambio») y la elección de arma.

var chosen: StringName
var repeated := false
var status := Label.new()
var reroll := Button.new()


func _ready() -> void:
	prepare("res://scenes/aram.tscn", "Halvalas", "ARAM · 5 contra 5 con bots · dragón al azar")
	var pool: Array = get_node("/root/DragonRoster").get_profiles()
	chosen = pool.pick_random().id
	super._ready()


func _build_dragon_section(column: Control) -> void:
	_section(column, "Dragón asignado")
	status.add_theme_font_size_override("font_size", 20)
	status.add_theme_color_override("font_color", KIT.GOLD_TEXT)
	column.add_child(status)
	reroll.text = "Repetir sorteo · 1 disponible"
	reroll.custom_minimum_size.y = 38
	reroll.pressed.connect(_reroll)
	column.add_child(reroll)


func _reroll() -> void:
	if repeated:
		return
	repeated = true
	var alternatives: Array = roster.get_profiles().filter(func(p): return p.id != chosen)
	if not alternatives.is_empty():
		chosen = alternatives.pick_random().id
	reroll.disabled = true
	reroll.text = "Sorteo utilizado"
	_refresh()


func _current_profile() -> Resource:
	for profile in roster.get_profiles():
		if profile.id == chosen:
			return profile
	return roster.selected_profile()


func _play_text(_profile: Resource) -> String:
	return "Entrar en Halvalas"


func _refresh() -> void:
	status.text = String(chosen).capitalize()
	super._refresh()


func play() -> void:
	roster.select_dragon(chosen)
	super.play()
