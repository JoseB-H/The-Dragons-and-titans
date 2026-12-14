extends "res://scripts/frontier.gd"
const RUNE_SHADER := preload("res://assets/pg/rune_disc.gdshader")
const ENERGY_SHADER := preload("res://assets/pg/energy.gdshader")
## Color de los teletransportadores activos (provisional).
const PAD_COLOR := Color("#52e5c5")

const POINTS := [Vector3(-21,1.5,-14),Vector3(18,1.5,-15),Vector3(0,1.5,0),Vector3(-18,1.5,15),Vector3(21,1.5,14)]
var owners := [0,0,0,0,0]
var progress := [0.,0.,0.,0.,0.]
var guards := [[],[],[],[],[]]
var land: Node3D
var home_time := 0.0
var last_hp := 0
var decay := [0.,0.]
var xp := {}
var gold := {}
var level := {}
var pads: Array[Node3D] = []
const PROPS := preload("res://scripts/pg_props.gd")
const STONE_SHADER := preload("res://assets/pg/stone.gdshader")
## Nivel máximo 15 y 1 punto de mejora por nivel (guía de runas, verificado), como en el MOBA.
const MAX_LEVEL := 15
const CLAW_DAMAGE := 4
const SCALE_HEALTH := 20
## Tope de oro que se lleva encima («Gold Capacity» en el original; cifra provisional).
const GOLD_CAP := 100
var points := {}
var upgrades := {}
var upgrade_panel: Control


func _make_landscape() -> Node3D:
	land = preload("res://scripts/capture_landscape.gd").new()
	land.points = POINTS
	return land


func _create_tactical_hud() -> Control:
	return preload("res://scripts/capture_hud.gd").new()


func _ready() -> void:
	super._ready()
	preload("res://scripts/runes.gd").on_level(player, 1)
	player.camera.projection = Camera3D.PROJECTION_PERSPECTIVE
	player.camera.fov = 40.0
	player.camera.far = 240.0
	player.camera.position = Vector3(0, 14.5, 9)
	player.camera.look_at(player.global_position)
	for side in 2:
		for tower in defenses[side]:
			tower.queue_free()
		defenses[side].clear()
		for dragon in teams[side]:
			xp[dragon] = 0.
			gold[dragon] = 0
			level[dragon] = 1
			points[dragon] = 0
			upgrades[dragon] = preload("res://scripts/ability_upgrades.gd").empty()
			dragon.position = base(side) + Vector3(0,0,teams[side].find(dragon)-2)
			spawns[dragon] = dragon.position
			dragon.reset_physics_interpolation()
		for i in POINTS.size():
			# Teletransportador: anillo de energía sobre un tambor de piedra (provisional).
			var pad := MeshInstance3D.new()
			var ring := TorusMesh.new()
			ring.inner_radius = .62
			ring.outer_radius = .82
			pad.mesh = ring
			pad.position = base(side) + Vector3(0,-1.3,(i-2)*2.15)
			add_child(pad)
			pads.append(pad)
			PROPS.mount(pad, PROPS.cylinder(.95, 1.05, .9, 16), PROPS.shader(STONE_SHADER, {"blocks": 1.0, "block_size": .4, "base": Color("8f8770")}), Vector3.DOWN * .45)
			# Runa tallada en la cara del tambor y haz de luz cuando el portal está activo.
			var rune := PROPS.shader(RUNE_SHADER, {"radius": .8}, true)
			PROPS.mount(pad, PROPS.cylinder(.8, .8, .04, 32), rune, Vector3.UP * .02).name = "Runa"
			pad.set_meta("rune", rune)
			var column := PROPS.mount(pad, PROPS.cylinder(.62, .7, 2.6, 16), PROPS.shader(ENERGY_SHADER, {"color": PAD_COLOR, "mode": 1, "intensity": 1.0}), Vector3.UP * 1.3)
			column.name = "Haz"
			column.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var label := Label3D.new()
			label.name = "Numero"
			label.text = str(i+1)
			label.font = PROPS.FONT
			label.font_size = 56
			label.pixel_size = .008
			label.outline_size = 14
			label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			label.position.y = 1.5
			pad.add_child(label)
			_set_pad(side,i)
	_build_upgrades()
	last_hp = player.current_health
	player.health_changed.connect(_health_changed)


func base(side: int) -> Vector3:
	return Vector3(-37 if side == 0 else 37,1.5,0)


func _health_changed(hp: int, _maximum: int) -> void:
	if hp < last_hp:
		home_time = 0
	last_hp = hp


func _regroup(dragon: Node3D, delta: float) -> bool:
	if dragon.rally_position != spawns[dragon]:
		dragon.rally_position = null
	return super._regroup(dragon,delta)


func _frontier_target(dragon: Node3D, opponents: Array[Node3D], side: int) -> Node3D:
	var near := _nearest_target(dragon,opponents,7)
	if near != null:
		return near
	var i: int = teams[side].find(dragon)
	if side == 1:
		i = 4-i
	for shift in POINTS.size():
		var idx: int = (i+shift)%POINTS.size()
		if owners[idx] == side+1:
			continue
		for tower in guards[idx]:
			if tower.can_act():
				return tower
		dragon.rally_position = POINTS[idx]
		return null
	return null


func _set_pad(side: int,i: int) -> void:
	var active: bool = owners[i] == side+1
	var pad: Node3D = pads[side*5+i]
	pad.material_override = PROPS.glow(PAD_COLOR, 2.2) if active else PROPS.solid(Color("#535461"), .3, .5)
	var rune: ShaderMaterial = pad.get_meta("rune")
	rune.set_shader_parameter("rune_color", PAD_COLOR if active else Color("#6d6f7a"))
	rune.set_shader_parameter("lit", 1.0 if active else 0.05)
	pad.get_node("Haz").visible = active
	var number := pad.get_node("Numero") as Label3D
	number.modulate = Color("#c9fff3") if active else Color("#9a9aa3")


func _occupy(i: int, faction: int) -> void:
	for old in guards[i]:
		defenses[old.faction-1].erase(old)
		old.queue_free()
	guards[i].clear()
	owners[i] = faction
	for j in 4:
		var tower := TOWER_SCENE.instantiate()
		var angle := PI/4 + TAU*j/4
		tower.position = POINTS[i] + Vector3(cos(angle),0,sin(angle))*3.2
		tower.faction = faction
		tower.max_health = 55
		tower.skin = "turret"
		tower.team_color = [home_core.team_color,rival_core.team_color][faction-1]
		add_child(tower)
		tower.weapon.projectile_parent = $Projectiles
		defenses[faction-1].append(tower)
		guards[i].append(tower)
	for side in 2:
		_set_pad(side,i)


func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if state != MatchState.PLAYING or _restart_pending:
		return
	for i in POINTS.size():
		var advantage := 0
		for side in 2:
			for dragon in teams[side]:
				if dragon.can_act() and dragon.position.distance_squared_to(POINTS[i]) <= 16:
					advantage += 1 if side == 0 else -1
		if not guards[i].any(func(tower): return tower.can_act()):
			progress[i] = clampf(progress[i]+advantage*delta/3,-1,1)
			if progress[i] == 1 and owners[i] != 1:
				_occupy(i,1)
			elif progress[i] == -1 and owners[i] != 2:
				_occupy(i,2)
		land.show_rune(i,owners[i],progress[i])
		land.signs[i].text = str(i+1) + land.signs[i].text.substr(1)
	for side in 2:
		var core: Node3D = [home_core,rival_core][side]
		decay[side] += delta * owners.count(2-side) * 2.0
		if decay[side] >= 1 and core.is_alive():
			core.current_health = maxi(0,core.current_health-int(decay[side]))
			decay[side] -= floorf(decay[side])
			core.health_changed.emit(core.current_health,core.max_health)
			if not core.is_alive():
				core.died.emit()
		for dragon in teams[side]:
			xp[dragon] += delta
			if dragon.can_act() and gold[dragon] > 0 and _can_deposit(dragon,side):
				xp[dragon] += gold[dragon]
				gold[dragon] = 0
			var rank := mini(MAX_LEVEL, 1 + floori(xp[dragon]/30.))
			if rank > level[dragon]:
				var gained: int = rank-int(level[dragon])
				dragon.max_health += gained*5
				if dragon.has_method("grow_mana"):
					dragon.grow_mana(gained)
				level[dragon] = rank
				points[dragon] += gained
				preload("res://scripts/level_up_fx.gd").celebrate(self, dragon, rank)
				preload("res://scripts/runes.gd").on_level(dragon, rank)
				if dragon == player:
					_refresh_upgrades()
				else:
					while points[dragon] > 0:
						spend(dragon, "claws" if upgrades[dragon].claws <= upgrades[dragon].scales else "scales")
	if home_time > 0:
		home_time = maxf(0,home_time-delta)
		if home_time == 0 and player.can_act():
			player.position = base(0) + Vector3.LEFT * 2
			player.reset_physics_interpolation()
	if player.can_act():
		for i in POINTS.size():
			if owners[i] == 1 and player.position.distance_squared_to(pads[i].position + Vector3.UP*1.3) < .8:
				_travel(i)


func _can_deposit(dragon: Node3D,side: int) -> bool:
	if dragon.position.distance_to(base(side)) < 5:
		return true
	for i in POINTS.size():
		if owners[i] == side+1 and dragon.position.distance_to(POINTS[i]) < 4:
			return true
	return false


func _record_defeat(dragon: Node3D) -> void:
	super._record_defeat(dragon)
	for ally in teams[2-dragon.faction]:
		if ally.can_act() and ally.position.distance_to(dragon.position) < 9:
			gold[ally] = mini(GOLD_CAP, gold[ally] + 5)


func _travel(i: int) -> void:
	if player.can_act() and owners[i] == 1 and player.position.distance_to(base(0)) < 6:
		home_time = 0
		player.position = POINTS[i]
		player.reset_physics_interpolation()


func _unhandled_input(event: InputEvent) -> void:
	if state == MatchState.PLAYING and player.can_act() and event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_T and home_time == 0:
			home_time = 2.5
			return
		if event.physical_keycode >= KEY_1 and event.physical_keycode <= KEY_5:
			_travel(event.physical_keycode-KEY_1)
			return
	super._unhandled_input(event)


func spend(dragon: Node3D, kind: String) -> bool:
	const UPGRADES := preload("res://scripts/ability_upgrades.gd")
	if int(points.get(dragon, 0)) <= 0 or not kind in UPGRADES.KINDS:
		return false
	points[dragon] -= 1
	upgrades[dragon][kind] += 1
	if kind in ["power", "weapon_e", "weapon_r"]:
		UPGRADES.apply_ability(dragon, kind)
	elif kind == "claws":
		dragon.weapon.damage += CLAW_DAMAGE
	else:
		dragon.max_health += SCALE_HEALTH
		dragon.current_health = mini(dragon.max_health, dragon.current_health + SCALE_HEALTH)
		dragon.health_changed.emit(dragon.current_health, dragon.max_health)
	if dragon == player:
		_refresh_upgrades()
	return true


func _build_upgrades() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	upgrade_panel = preload("res://scripts/upgrade_panel.gd").new()
	layer.add_child(upgrade_panel)
	upgrade_panel.chosen.connect(func(kind: String): spend(player, kind))
	_refresh_upgrades()


func _refresh_upgrades() -> void:
	if upgrade_panel != null:
		upgrade_panel.show_points(points.get(player, 0), state == MatchState.PLAYING, upgrades.get(player, {}))


func _finish_match(result: MatchState) -> void:
	super._finish_match(result)
	_refresh_upgrades()
