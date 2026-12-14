extends "res://scripts/arena.gd"

const STARS := "user://estrellas.cfg"
const VILLAGE := Vector3(-8,1.5,8)
const GROVE := Vector3(7,1.5,-7)
var rescued := false
var elder := Node3D.new()
var star_saved := false

func _ready() -> void:
	super._ready()
	player.position = VILLAGE
	enemy.position = GROVE
	$ArenaPresentation.hide()
	add_child(preload("res://scripts/mire_landscape.gd").new())
	add_child(elder)
	elder.position = GROVE
	# Modelo propio (tools/art/build_pantano.py); el origen está en los pies.
	var figure: Node3D = preload("res://assets/pantano/anciano.glb").instantiate()
	figure.name = "Figura"
	figure.position = Vector3.DOWN * 1.5
	figure.scale = Vector3.ONE * 1.1
	elder.add_child(figure)
	_mark(elder,"Anciano de Morth",Vector3.UP * .55)
	_mark(self,"Aldea · regreso",VILLAGE+Vector3.UP)
	var saved := ConfigFile.new()
	star_saved = saved.load(STARS)==OK and saved.get_value("MireBog","rescate",false)
	match_finished.connect(_save_star)
	preload("res://scripts/duel_hud.gd").attach(self, "MIRE BOG · AVENTURA", "Guardián", 18.0)


## Puntos de interés del minimapa: la aldea (verde) y el anciano (dorado).
func _map_marks() -> Array:
	return [[VILLAGE, Color("#7de08a")], [elder.position, Color("#f2c14e")]]

func _mark(parent: Node3D,caption: String,pos: Vector3) -> void:
	var tag := Label3D.new()
	tag.text = caption
	tag.position = pos
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.pixel_size = .011
	tag.font = preload("res://scripts/pg_props.gd").FONT
	tag.outline_size = 12
	parent.add_child(tag)

func _victory_ready(delta: float) -> bool:
	if not rescued and not enemy.is_alive() and player.position.distance_to(elder.position)<2.5:
		rescued = true
	if rescued:
		elder.position = elder.position.move_toward(player.position,delta*5.5)
		var to_player := player.position - elder.position
		if Vector2(to_player.x, to_player.z).length() > .2:
			elder.rotation.y = atan2(to_player.x, to_player.z)
	return rescued and elder.position.distance_to(VILLAGE)<2.2 and player.position.distance_to(VILLAGE)<2.2

func _objective_text() -> String:
	var task := "Derrota al guardián" if enemy.is_alive() else "Acércate al anciano"
	if rescued: task="Escolta al anciano hasta la aldea"
	return "Mire Bog · %s · Estrellas %d/1" % [task,int(star_saved)]

func _save_star(result: int) -> void:
	if result != MatchState.VICTORY: return
	var record := ConfigFile.new()
	record.load(STARS)
	record.set_value("MireBog","rescate",true)
	star_saved = record.save(STARS)==OK
	hud.get_node("ResultPanel/Margin/Content/Hint").text = "Anciano a salvo · 1 estrella guardada" if star_saved else "Anciano a salvo · Falló el guardado"
