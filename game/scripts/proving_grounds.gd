extends Node3D

enum Phase { FLIGHT, DEFEND, BANK, DUEL, TOWERS, SHRINE, CAGE, WON, LOST }
const INSTRUCTIONS := [
	"Vuela con WASD hasta la flecha. Apunta con el cursor.",
	"Defiende el obelisco. Usa clic para disparar, Q para un tiro potente y E para el pulso.",
	"Lleva el oro al círculo dorado del tesoro aliado.",
	"Vence al dragón rival. Retrocede mientras mantienes la mira sobre él.",
	"Destruye ambas torres elementales para retirar el escudo del santuario.",
	"Derriba el santuario para exponer la jaula.",
	"Destruye la jaula y libera a tu titán.",
	"Victoria · Has liberado al titán.",
	"Derrota · El obelisco ha caído."
]
const BASE := Vector3(-40,1.5,0)
const BANK := Vector3(-34,1.5,0)
const OBELISK := Vector3(-12,1.5,0)
const LIMIT := 25
const CAMERA_FOV := 40.0
@onready var player = $Dragon
var phase := Phase.FLIGHT
var purse := 0
var intro_time := 1.6
var points := 0
var respawn := 0.0
var impact_pause := 0.0
var shake := 0.0
var obelisk: Node3D
var shrine: Node3D
var cage: Node3D
var rival: Node3D
var towers: Array[Node3D] = []
var minions: Array[Node3D] = []
var arrow := Label3D.new()
var overlay := CanvasLayer.new()
var hud: Control = preload("res://scripts/pg_hud.gd").new()
var upgrade := Button.new()
var goal := OBELISK
var defeats := 0
var deaths := 0
var upgrades := 0
var elapsed := 0.0

func _ready() -> void:
	preload("res://scripts/sfx.gd").music(self, &"batalla")
	player.uses_mana = true
	if get_node("/root/DragonRoster").training_record().get_value("mission","trail",false):
		player.weapon.luminous_trail = true
		player.weapon.projectile_tint = Color.AQUAMARINE
	player.weapon.projectile_parent = $Effects
	player.power_weapon.projectile_parent = $Effects
	player.pulse_ability.effects_parent = $Effects
	player.died.connect(func(): respawn = 3.0; deaths += 1; player.facing.hide())
	# Cámara en perspectiva como el original: unos 60° de inclinación y 40° de campo.
	player.camera.projection = Camera3D.PROJECTION_PERSPECTIVE
	player.camera.fov = CAMERA_FOV
	player.camera.far = 220.0
	player.camera.position = Vector3(0,14.5,9)
	player.camera.look_at(player.global_position)
	player.combat_enabled = false
	_core(BASE-Vector3.RIGHT*2, "Jaula aliada", 1, 250, "cage_demon")
	obelisk = _core(OBELISK, "Obelisco", 1, 320, "obelisk")
	obelisk.drop_shield()
	obelisk.died.connect(_end.bind(false))
	shrine = _core(Vector3(25,1.5,0), "Santuario", 2, 140, "shrine")
	cage = _core(Vector3(39,1.5,0), "Jaula del titán", 2, 230, "cage_seraph")
	shrine.died.connect(func(): phase = Phase.CAGE; cage.drop_shield(); shrine.shatter())
	cage.died.connect(_end.bind(true))
	for z in [-4,4]:
		var tower = preload("res://scenes/siege_tower.tscn").instantiate()
		tower.position = Vector3(20,1.5,z)
		tower.faction = 2
		tower.skin = "elemental"
		tower.seeking = true
		tower.team_color = Color(1.0, 0.22, 0.1)
		tower.max_health = 85
		add_child(tower)
		tower.combat_enabled = false
		tower.weapon.projectile_parent = $Effects
		var link := preload("res://scripts/pg_props.gd").link_beam(self, tower.position + Vector3.UP * 0.3, Vector3(25, 1.2, 0), Color(1.0, 0.3, 0.12))
		tower.died.connect(link.hide)
		tower.died.connect(tower.hide)
		_watch(tower)
		towers.append(tower)
	arrow.text = "➤"
	arrow.modulate = Color.GREEN_YELLOW
	arrow.font_size = 96
	arrow.pixel_size = .018
	arrow.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(arrow)
	_build_hud()

func _core(at: Vector3, title: String, side: int, hp: int, form := "") -> Node3D:
	var actor = preload("res://scripts/siege_core.gd").new()
	actor.skin = form
	actor.position = at
	actor.faction = side
	actor.max_health = hp
	actor.team_color = Color.SKY_BLUE if side == 1 else Color.ORANGE_RED
	var collider := CollisionShape3D.new()
	collider.shape = SphereShape3D.new()
	collider.shape.radius = 1.2
	actor.add_child(collider)
	add_child(actor)
	var label := Label3D.new()
	label.text = title
	label.font = preload("res://assets/fonts/Cinzel.ttf")
	label.outline_size = 10
	label.position.y = 3.2 if form != "" else 2.0
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	actor.add_child(label)
	_watch(actor)
	return actor

func _watch(actor: Node3D) -> void:
	var previous := [int(actor.current_health)]
	actor.health_changed.connect(func(hp: int, _maximum: int):
		var damage := int(previous[0])-hp
		previous[0] = hp
		if damage <= 0: return
		if not actor.is_inside_tree(): return
		shake = .12
		if damage >= 25 and impact_pause <= 0:
			impact_pause = .045
			get_tree().paused = true
			get_tree().create_timer(impact_pause,true,false,true).timeout.connect(_resume_impact)
		var number := Label3D.new()
		number.text = "−%d" % damage
		number.modulate = Color.GOLD
		number.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		number.position = actor.position + Vector3.UP*2
		add_child(number)
		var fade := number.create_tween()
		fade.tween_interval(.06)
		fade.tween_property(number,"position:y",number.position.y+1.3,.4)
		fade.parallel().tween_property(number,"modulate:a",0,.4)
		fade.tween_callback(number.queue_free))

func _wave() -> void:
	for i in 3:
		var unit = preload("res://scripts/lane_construct.gd").new()
		unit.faction = 2
		unit.max_health = 35
		unit.position = OBELISK + Vector3(5+i,0,(i-1)*2)
		add_child(unit)
		unit.weapon.projectile_parent = $Effects
		unit.target = obelisk
		unit.died.connect(func(): defeats += 1; purse = mini(LIMIT,purse+10))
		minions.append(unit)
		_watch(unit)

func _spawn_rival() -> void:
	rival = preload("res://scenes/enemy.tscn").instantiate()
	rival.arena_half_size = Vector2(48,22)
	rival.position = Vector3(4,1.5,0)
	rival.max_health = 95
	add_child(rival)
	rival.weapon.projectile_parent = $Effects
	rival.target = player
	_watch(rival)
	rival.died.connect(func():
		rival.hide()
		phase = Phase.TOWERS
		for tower in towers: tower.combat_enabled = true)

func _physics_process(delta: float) -> void:
	if phase >= Phase.WON: return
	if intro_time > 0:
		intro_time = maxf(0,intro_time-delta)
		player.camera.fov = lerpf(CAMERA_FOV,CAMERA_FOV+14.0,smoothstep(0,1.6,intro_time))
		if intro_time == 0: player.combat_enabled = true
		return
	elapsed += delta
	if respawn > 0:
		respawn = maxf(0,respawn-delta)
		if respawn == 0:
			player.position = BASE
			player.reset_physics_interpolation()
			player.current_health = player.max_health
			player.health_changed.emit(player.current_health,player.max_health)
			player.mana = player.max_mana
			player.facing.show()
	# La regeneración de maná (2/s) la aplica el propio dragón (dragon_controller.gd).
	shake = maxf(0,shake-delta)
	player.camera.h_offset = sin(shake*115)*shake
	match phase:
		Phase.FLIGHT:
			if player.position.distance_to(OBELISK)<4:
				phase = Phase.DEFEND
				_wave()
		Phase.DEFEND:
			if defeats == 3: phase = Phase.BANK
		Phase.BANK:
			goal = BANK
			if player.can_act() and player.position.distance_to(BANK)<3:
				purse = 0
				points += 1
				phase = Phase.DUEL
				_spawn_rival()
		Phase.DUEL: goal = rival.position
		Phase.TOWERS:
			var live := towers.filter(func(t): return t.is_alive())
			if live.is_empty():
				phase = Phase.SHRINE
				shrine.drop_shield()
			else:
				goal = live[0].position
				var targets: Array[Node3D] = [player]
				for tower in live: tower.defend(targets)
		Phase.SHRINE: goal = shrine.position
		Phase.CAGE: goal = cage.position
	var direction: Vector3 = goal-player.position
	arrow.position = player.position + direction.limit_length(4) + Vector3.UP*.8
	var screen_dir: Vector2 = player.camera.unproject_position(goal)-player.camera.unproject_position(player.position)
	arrow.text = ["→","↘","↓","↙","←","↖","↑","↗"][posmod(roundi(screen_dir.angle()/(PI/4)),8)]
	_refresh()

func _end(won: bool) -> void:
	if phase >= Phase.WON: return
	phase = Phase.WON if won else Phase.LOST
	preload("res://scripts/sfx.gd").fade_music(self)
	preload("res://scripts/sfx.gd").play_ui(self, &"victoria" if won else &"derrota", -4.0)
	player.camera.h_offset = 0
	if won:
		cage.shatter()
		if get_node("/root/DragonRoster").award_training() != OK:
			push_warning("No se pudo guardar la recompensa del tutorial.")
	arrow.hide()
	for actor in get_tree().get_nodes_in_group("combat_actors"):
		actor.combat_enabled = false
	_refresh()
	var back := Button.new()
	back.text = "Volver al atlas"
	overlay.add_child(back)
	back.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/world_menu.tscn"))
	back.grab_focus()

func _build_hud() -> void:
	add_child(overlay)
	hud.setup(self)
	overlay.add_child(hud)
	overlay.add_child(upgrade)
	upgrade.text = "+  Mejorar disparo"
	upgrade.add_theme_font_override("font", preload("res://assets/fonts/Cinzel.ttf"))
	upgrade.add_theme_font_size_override("font_size", 13)
	for state in ["normal", "hover", "pressed", "focus"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color(0.1, 0.09, 0.08, 0.92) if state != "hover" else Color(0.2, 0.16, 0.1, 0.95)
		style.border_color = Color("#b08d58")
		style.set_border_width_all(2)
		style.set_corner_radius_all(4)
		style.content_margin_left = 12
		style.content_margin_right = 12
		upgrade.add_theme_stylebox_override(state, style)
	upgrade.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	upgrade.offset_left = -80
	upgrade.offset_right = 80
	upgrade.offset_top = -104
	upgrade.offset_bottom = -78
	upgrade.pressed.connect(func():
		if points>0 and phase<Phase.WON:
			player.weapon.damage += 5
			points -= 1
			upgrades += 1
			_refresh())
	_refresh()

func _refresh() -> void:
	upgrade.visible = points>0 and phase<Phase.WON
	hud.queue_redraw()

func seconds_to_respawn() -> int:
	return ceili(respawn)

func _resume_impact() -> void:
	if impact_pause > 0:
		impact_pause = 0
		get_tree().paused = false

func _exit_tree() -> void:
	_resume_impact()
