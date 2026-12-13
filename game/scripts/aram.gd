extends "res://scripts/frontier.gd"

var bank := [0,0]
var bolts: Array[Dictionary] = []
var potions: Array[Node3D] = []
## Santuarios de Halvalas: según la wiki, 2 por equipo alimentan la jaula (verificado).
## Posición, vida y protección por torres: provisionales del proyecto.
const SHRINE_X := 31.0
const SHRINE_Z := 3.6
var shrines := [[],[]]
## Tesoro de la base. En ARAM el oro se deposita solo y el tesoro únicamente limpia
## estados negativos (wiki, verificado). Posición y radio: provisionales.
const HOARD_X := 35.0
const HOARD_RADIUS := 2.4
var hoards: Array[Vector3] = []
var landscape: Node3D
## Niveles y mejoras en Halvalas, como en el MOBA: 1 punto por nivel y nivel máximo 15
## (guía de runas, verificado). En ARAM el oro se deposita solo (wiki), así que cada esbirro
## o dragón abatido da experiencia al aliado más cercano al momento. Cifras provisionales.
const UPGRADES := preload("res://scripts/ability_upgrades.gd")
const XP_PER_LEVEL := 30
const MAX_LEVEL := 15
const CLAW_DAMAGE := 4
const SCALE_HEALTH := 20
const AWARD_RADIUS := 14.0
var experience := {}
var points := {}
var upgrades := {}
var upgrade_panel: Control

func _enter_tree() -> void:
	for bot_name in ["Ally","Enemy","Raider"]:
		get_node(bot_name).model_id = _bot_model(0,0)

func _bot_model(_index: int,_side: int) -> StringName:
	return [&"jade",&"cobre"].pick_random()

func _wave_lanes() -> Array:
	return [1]

func _create_tactical_hud() -> Control:
	return preload("res://scripts/aram_hud.gd").new()

func _tower_skin() -> String:
	return "elemental"

func _make_landscape() -> Node3D:
	landscape = preload("res://scripts/halvalas_landscape.gd").new()
	return landscape

func _ready() -> void:
	super._ready()
	for side in 2:
		for dragon in teams[side]:
			experience[dragon] = 0
			points[dragon] = 0
			upgrades[dragon] = UPGRADES.empty()
	_build_upgrades()
	player.uses_mana = true
	player.camera.projection = Camera3D.PROJECTION_PERSPECTIVE
	player.camera.fov = 40.0
	player.camera.far = 240.0
	player.camera.position = Vector3(0, 14.5, 9)
	player.camera.look_at(player.global_position)
	for side in 2:
		var sign_x := -1 if side == 0 else 1
		for i in 5:
			var dragon: Node3D = teams[side][i]
			dragon.arena_half_size.y = 5.7
			dragon.position = Vector3(sign_x*(33+i%2*2),1.5,(i-2)*1.25)
			spawns[dragon] = dragon.position
			dragon.reset_physics_interpolation()
		for j in 3:
			defenses[side][j].position = Vector3(sign_x*(15+7*j),1.5,0)
		hoards.append(Vector3(sign_x*HOARD_X,1.5,0))
		for edge in [-1.0, 1.0]:
			var shrine := preload("res://scripts/siege_core.gd").new()
			shrine.name = "Santuario%d%s" % [side, "N" if edge < 0 else "S"]
			shrine.faction = side+1
			shrine.max_health = 170
			shrine.team_color = [home_core.team_color,rival_core.team_color][side]
			shrine.skin = "shrine"
			shrine.position = Vector3(sign_x*SHRINE_X,1.5,edge*SHRINE_Z)
			var collider := CollisionShape3D.new()
			var sphere := SphereShape3D.new()
			sphere.radius = 1.2
			collider.shape = sphere
			shrine.add_child(collider)
			add_child(shrine)
			shrines[side].append(shrine)
			shrine.died.connect(_check_shields)
			shrine.died.connect(shrine.hide)
			# Rayo desde la torre más cercana a la base: se apaga cuando cae.
			var guard: Node3D = defenses[side][2]
			var link := preload("res://scripts/pg_props.gd").link_beam(self, guard.position + Vector3.UP*.3, shrine.position - Vector3.UP*.3,
				Color(1.0, 0.3, 0.12) if side == 1 else Color(0.45, 0.8, 1.0))
			guard.died.connect(link.hide)

func _frontier_target(dragon: Node3D,opponents: Array[Node3D],side: int) -> Node3D:
	var near := _nearest_target(dragon,opponents,8)
	if near != null: return near
	for tower in defenses[1-side]:
		if tower.can_act(): return tower
	for shrine in shrines[1-side]:
		if shrine.can_act() and not shrine.shielded: return shrine
	return rival_core if side == 0 else home_core

func _check_shields() -> void:
	for side in 2:
		var towers_down: bool = defenses[side].all(func(tower): return not tower.is_alive())
		for shrine in shrines[side]:
			if towers_down and shrine.shielded:
				shrine.drop_shield()
		var core: Node3D = [home_core,rival_core][side]
		if core.shielded and towers_down and shrines[side].all(func(shrine): return not shrine.is_alive()):
			core.drop_shield()

func _match_actors() -> Array[Node3D]:
	var actors := super._match_actors()
	actors.append_array(shrines[0]+shrines[1])
	return actors

func _regroup(_dragon: Node3D,_delta: float) -> bool:
	return false

func _spawn_wave() -> void:
	super._spawn_wave()
	for unit in constructs:
		if not unit.died.is_connected(_on_minion.bind(unit)):
			unit.died.connect(_on_minion.bind(unit))

func _on_minion(unit: Node3D) -> void:
	bank[2-unit.faction] += 10
	_grant(unit.position, 2-unit.faction, 10)
	var mana_drop := randf() < .5
	var potion := preload("res://scripts/pg_props.gd").potion_flask(Color("#40a8ff") if mana_drop else Color("#65e17b"))
	potion.set_meta("mana",mana_drop)
	potion.set_meta("team",3-unit.faction)
	potion.set_meta("expires",elapsed+25)
	potion.position = Vector3(unit.position.x, 0.6, unit.position.z)
	potion.set_meta("spin", randf() * TAU)
	potions.append(potion)
	add_child(potion)

func _record_defeat(dragon: Node3D) -> void:
	super._record_defeat(dragon)
	bank[2-dragon.faction] += 25
	_grant(dragon.position, 2-dragon.faction, 25)

func _respawn(dragon: Node3D) -> void:
	super._respawn(dragon)
	if dragon == player: player.mana = 100

func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if state != MatchState.PLAYING or _restart_pending: return
	# El tesoro propio quita el aturdimiento (no cura: en ARAM solo limpia estados).
	for side in 2:
		for dragon in teams[side]:
			if dragon.is_stunned() and dragon.position.distance_to(hoards[side]) <= HOARD_RADIUS:
				dragon.cleanse()
	for potion in potions.duplicate():
		# Flota y gira despacio para que se vea en el suelo.
		var spin: float = potion.get_meta("spin") + delta * 1.6
		potion.set_meta("spin", spin)
		potion.rotation.y = spin
		potion.position.y = 0.6 + sin(spin * 1.5) * 0.12
		if elapsed >= float(potion.get_meta("expires")):
			potions.erase(potion)
			potion.queue_free()
			continue
		for dragon in teams[int(potion.get_meta("team"))-1]:
			if not dragon.can_act() or Vector2(dragon.position.x - potion.position.x, dragon.position.z - potion.position.z).length()>1.8: continue
			if potion.get_meta("mana"):
				if dragon != player or player.mana >= 100: continue
				player.mana = minf(100,player.mana+35)
			else:
				if dragon.current_health >= dragon.max_health: continue
				dragon.current_health = mini(dragon.max_health,dragon.current_health+30)
				dragon.health_changed.emit(dragon.current_health,dragon.max_health)
			potions.erase(potion)
			potion.queue_free()
			break
	for side in 2:
		if bank[side] >= 75:
			bank[side] -= 75
			var shot := preload("res://scripts/pg_props.gd").ballista_bolt([home_core.team_color,rival_core.team_color][side])
			shot.position = Vector3(-42 if side == 0 else 42,1.5,0)
			shot.rotation.y = 0.0 if side == 0 else PI
			shot.scale = Vector3.ONE * 1.35
			$Effects.add_child(shot)
			if landscape != null and landscape.has_method("fire_ballista"):
				landscape.fire_ballista(side)
			preload("res://scripts/sfx.gd").play_at(shot, &"tiro_potente", 2.0)
			bolts.append({"shot":shot,"side":side,"hit":{}})
	for bolt in bolts.duplicate():
		var shot: Node3D = bolt.shot
		var start := shot.position
		shot.position.x += delta*28*(1 if bolt.side == 0 else -1)
		for unit in _match_actors()+constructs:
			if unit.faction == bolt.side+1 or not unit.can_act() or bolt.hit.has(unit.get_instance_id()): continue
			if unit.position.distance_to(Geometry3D.get_closest_point_to_segment(unit.position,start,shot.position)) <= 2.2:
				bolt.hit[unit.get_instance_id()] = true
				unit.take_damage(65,bolt.side+1)
				preload("res://scripts/sfx.gd").play_at(unit, &"impacto", -2.0)
		if absf(shot.position.x)>45:
			shot.queue_free()
			bolts.erase(bolt)


func level_of(dragon: Node3D) -> int:
	return mini(MAX_LEVEL, 1 + floori(experience.get(dragon, 0) / float(XP_PER_LEVEL)))


## Experiencia para el dragón del bando más cercano a la baja (el oro se deposita solo).
func _grant(at: Vector3, side: int, value: int) -> void:
	var nearest: Node3D
	var best := AWARD_RADIUS
	for dragon in teams[side]:
		var distance: float = dragon.position.distance_to(at)
		if dragon.can_act() and distance < best:
			nearest = dragon
			best = distance
	if nearest == null or not experience.has(nearest):
		return
	var before := level_of(nearest)
	experience[nearest] += value
	var gained := level_of(nearest) - before
	if gained <= 0:
		return
	nearest.max_health += 5 * gained
	points[nearest] += gained
	if nearest == player:
		_refresh_upgrades()
	else:
		while points[nearest] > 0:
			spend(nearest, "claws" if upgrades[nearest].claws <= upgrades[nearest].scales else "scales")


func spend(dragon: Node3D, kind: String) -> bool:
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
