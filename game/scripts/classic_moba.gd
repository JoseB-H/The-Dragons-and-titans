extends "res://scripts/frontier.gd"

const OBJECTIVE := preload("res://scripts/siege_core.gd")
const EFFIGY := preload("res://scripts/nether_effigy.gd")
const PROPS := preload("res://scripts/pg_props.gd")
const ENERGY := preload("res://assets/pg/energy.gdshader")
## Jaula detrás del tesoro central, como en la base del tutorial (provisional del proyecto).
const CAGE_X := 45.0
var links := [[],[]]
## Progresión de la partida: 1 punto de mejora por nivel, nivel máximo 15 (guía de runas,
## verificado). Experiencia por nivel y valor de cada mejora: provisionales del proyecto.
const XP_PER_LEVEL := 30
const MAX_LEVEL := 15
const CLAW_DAMAGE := 4
const SCALE_HEALTH := 20
var points := {}
var upgrades := {}
var upgrade_panel: Control
var upgrade_claws: Button
var upgrade_scales: Button
var points_label: Label
var structures := [[],[]]
var hoards := [[],[]]
var veils := [[],[]]
var wallets := {}
var experience := {}
var speed := {}
var team_gold := [0,0]
var chaos: Node3D
var heal_clock := 0.0
var ram_clock := 0.0

func _create_tactical_hud() -> Control:
	return preload("res://scripts/classic_hud.gd").new()

func _ready() -> void:
	super._ready()
	player.uses_mana = true
	_build_upgrades()
	home_core.position.x = -CAGE_X
	rival_core.position.x = CAGE_X
	player.camera.projection = Camera3D.PROJECTION_PERSPECTIVE
	player.camera.fov = 40.0
	player.camera.far = 260.0
	player.camera.position = Vector3(0, 14.5, 9)
	player.camera.look_at(player.global_position)
	for side in 2:
		var sign_x := -1 if side == 0 else 1
		for i in 6:
			var lane := i%3
			var shrine := i in [1,4]
			var actor := OBJECTIVE.new()
			actor.name = ("Santuario" if shrine else "Obelisco")+str(side)+str(i)
			actor.faction = side+1
			actor.max_health = 170 if shrine else 120
			actor.team_color = [home_core.team_color,rival_core.team_color][side]
			actor.skin = "shrine" if shrine else "obelisk"
			actor.position = Vector3(sign_x*(27+5*floori(i/3.0)),1.5,LANES[lane])
			var collider := CollisionShape3D.new()
			var sphere := SphereShape3D.new()
			sphere.radius = 1.2
			collider.shape = sphere
			actor.add_child(collider)
			add_child(actor)
			structures[side].append(actor)
			var tower: Node3D = defenses[side][[1,0,2][lane]]
			tower.died.connect(actor.drop_shield)
			# Rayo de la torre elemental a la estructura que protege; se apaga al caer la torre.
			var link := PROPS.link_beam(self, tower.position + Vector3.UP * 0.3, actor.position - Vector3.UP * 0.3,
				Color(1.0, 0.3, 0.12) if side == 1 else Color(0.45, 0.8, 1.0))
			links[side].append(link)
			tower.died.connect(link.hide)
			actor.died.connect(_check_shields)
			actor.died.connect(actor.hide)
		for dragon in teams[side]:
			wallets[dragon] = 0
			experience[dragon] = 0
			points[dragon] = 0
			upgrades[dragon] = {"claws": 0, "scales": 0}
			speed[dragon] = dragon.movement_speed
		for lane in 3:
			var point := Vector3(sign_x*36,1.5,LANES[lane])
			hoards[side].append(point)
			var veil := _veil(Vector3(sign_x*19,1.4,LANES[lane]),[home_core.team_color,rival_core.team_color][side])
			veils[side].append(veil)
			defenses[side][[1,0,2][lane]].died.connect(veil.hide)

func _tower_skin() -> String:
	return "elemental"

func _make_landscape() -> Node3D:
	var scenery := preload("res://scripts/moba_landscape.gd").new()
	scenery.lanes = LANES
	scenery.cage_x = CAGE_X
	return scenery

## Velo de Disrupción: cortina de energía del color del equipo entre dos postes.
## Ralentiza al rival que lo cruza mientras viva la torre del carril.
func _veil(pos: Vector3, tint: Color) -> MeshInstance3D:
	var curtain := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.12, 3.2, 5.2)
	curtain.mesh = mesh
	var material := ShaderMaterial.new()
	material.shader = ENERGY
	material.set_shader_parameter("color", tint)
	material.set_shader_parameter("intensity", 0.75)
	material.set_shader_parameter("mode", 2)
	curtain.material_override = material
	curtain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	curtain.position = pos
	add_child(curtain)
	var post_material := PROPS.solid(Color("1d1820"), 0.4, 0.4)
	for edge in [-1.0, 1.0]:
		var post := PROPS.mount(curtain, PROPS.cylinder(0.14, 0.22, 4.2, 8), post_material, Vector3(0, -0.4, edge * 2.75))
		post.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		PROPS.mount(curtain, SphereMesh.new(), PROPS.glow(tint, 2.0), Vector3(0, 1.85, edge * 2.75)).scale = Vector3.ONE * 0.35
	return curtain

func _check_shields() -> void:
	for side in 2:
		var cage: Node3D = [home_core,rival_core][side]
		if cage.shielded and structures[side].size()==6 and structures[side].all(func(obj): return not obj.is_alive()):
			cage.drop_shield()

func _match_actors() -> Array[Node3D]:
	var actors := super._match_actors()
	actors.append_array(structures[0]+structures[1])
	if is_instance_valid(chaos): actors.append(chaos)
	return actors

func _frontier_target(dragon: Node3D, opponents: Array[Node3D], side: int) -> Node3D:
	if is_instance_valid(chaos) and chaos.faction!=side+1 and chaos.can_act() and dragon.position.distance_to(chaos.position)<10:
		return chaos
	var standard := super._frontier_target(dragon,opponents,side)
	if standard==home_core or standard==rival_core:
		for obj in structures[1-side]:
			if obj.can_act() and not obj.shielded: return obj
	return standard

func _regroup(dragon: Node3D, delta: float) -> bool:
	if int(wallets.get(dragon,0)) >= 15 and dragon.can_act():
		dragon.rally_position = hoards[dragon.faction-1][lanes[dragon]]
		dragon.target = null
		return true
	if dragon.rally_position != spawns[dragon]: dragon.rally_position = null
	return super._regroup(dragon,delta)

func _award(at: Vector3, side: int, value: int) -> void:
	var nearest: Node3D
	var best := 14.0
	for dragon in teams[side]:
		var distance: float = dragon.position.distance_to(at)
		if dragon.can_act() and distance<best:
			nearest = dragon
			best = distance
	if nearest!=null: wallets[nearest] += value

func _record_defeat(dragon: Node3D) -> void:
	super._record_defeat(dragon)
	_award(dragon.position,2-dragon.faction,15)

func _spawn_wave() -> void:
	super._spawn_wave()
	for unit in constructs:
		if unit.has_meta("gold"): continue
		unit.set_meta("gold",true)
		unit.died.connect(func(): _award(unit.position,2-unit.faction,5))

func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if state!=MatchState.PLAYING or _restart_pending: return
	heal_clock += delta
	var tick := heal_clock>=1
	if tick: heal_clock -= 1
	for side in 2:
		for dragon in teams[side]:
			var safe: bool = hoards[side].any(func(p): return dragon.position.distance_to(p)<3.2)
			var slow: bool = veils[1-side].any(func(v): return v.visible and absf(dragon.position.x-v.position.x)<1 and absf(dragon.position.z-v.position.z)<2.8)
			dragon.hoard_protection = safe
			dragon.movement_speed = speed[dragon]*(.5 if slow and not safe else 1.)
			if not safe or not dragon.can_act(): continue
			if tick:
				_heal(dragon,10)
				if dragon==player: player.mana=minf(100,player.mana+10)
			var earned: int = wallets[dragon]
			if earned>0:
				var before := level_of(dragon)
				experience[dragon]+=earned
				var gained := level_of(dragon)-before
				dragon.max_health+=5*gained
				points[dragon]+=gained
				team_gold[side]+=earned
				wallets[dragon]=0
				if dragon == player:
					_refresh_upgrades()
				else:
					while points[dragon] > 0:
						spend(dragon, "claws" if upgrades[dragon].claws <= upgrades[dragon].scales else "scales")
		if team_gold[side]>=60 and not is_instance_valid(chaos):
			team_gold[side]-=60
			_summon(side)
	if is_instance_valid(chaos) and chaos.can_act():
		var opposite: int = 2-chaos.faction
		var target: Node3D = [home_core,rival_core][opposite]
		for obj in defenses[opposite]+structures[opposite]:
			if obj.can_act():
				target=obj
				break
		var span: float = chaos.position.distance_to(target.position)
		if span>2.5:
			chaos.look_at(target.position)
			chaos.position=chaos.position.move_toward(target.position,delta*4)
		elif ram_clock<=0:
			target.take_damage(60,chaos.faction)
			ram_clock=1.5
		ram_clock-=delta
		if tick:
			for dragon in teams[chaos.faction-1]:
				if dragon.can_act() and dragon.position.distance_to(chaos.position)<6: _heal(dragon,10)

func _summon(side: int) -> void:
	chaos=preload("res://scripts/combat_actor.gd").new()
	chaos.faction=side+1
	chaos.max_health=700
	chaos.position=hoards[side][1]
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius=1.35
	shape.shape=sphere
	chaos.add_child(shape)
	add_child(chaos)
	var body:=EFFIGY.new()
	chaos.add_child(body)
	body.sculpt(side+1)
	body.play(&"Walk")
	chaos.died.connect(chaos.queue_free)

func _heal(dragon: Node3D, amount: int) -> void:
	dragon.current_health=mini(dragon.max_health,dragon.current_health+amount)
	dragon.health_changed.emit(dragon.current_health,dragon.max_health)


func level_of(dragon: Node3D) -> int:
	return mini(MAX_LEVEL, 1 + floori(experience.get(dragon, 0) / float(XP_PER_LEVEL)))


## Gasta un punto de mejora: «claws» sube el daño del disparo; «scales», la vida máxima.
func spend(dragon: Node3D, kind: String) -> bool:
	if int(points.get(dragon, 0)) <= 0 or not kind in ["claws", "scales"]:
		return false
	points[dragon] -= 1
	upgrades[dragon][kind] += 1
	if kind == "claws":
		dragon.weapon.damage += CLAW_DAMAGE
	else:
		dragon.max_health += SCALE_HEALTH
		_heal(dragon, SCALE_HEALTH)
	if dragon == player:
		_refresh_upgrades()
	return true


func _build_upgrades() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	upgrade_panel = VBoxContainer.new()
	upgrade_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	upgrade_panel.offset_left = -150
	upgrade_panel.offset_right = 150
	upgrade_panel.offset_top = -138
	upgrade_panel.offset_bottom = -78
	layer.add_child(upgrade_panel)
	var font := preload("res://assets/fonts/Cinzel.ttf")
	points_label = Label.new()
	points_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	points_label.add_theme_font_override("font", font)
	points_label.add_theme_font_size_override("font_size", 13)
	points_label.add_theme_color_override("font_outline_color", Color.BLACK)
	points_label.add_theme_constant_override("outline_size", 4)
	upgrade_panel.add_child(points_label)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	upgrade_panel.add_child(row)
	upgrade_claws = Button.new()
	upgrade_scales = Button.new()
	for pair in [[upgrade_claws, "+ Garras (daño)", "claws"], [upgrade_scales, "+ Escamas (vida)", "scales"]]:
		var button: Button = pair[0]
		button.text = pair[1]
		button.add_theme_font_override("font", font)
		button.add_theme_font_size_override("font_size", 12)
		for state_name in ["normal", "hover", "pressed", "focus"]:
			var style := StyleBoxFlat.new()
			style.bg_color = Color(0.1, 0.09, 0.08, 0.92) if state_name != "hover" else Color(0.2, 0.16, 0.1, 0.95)
			style.border_color = Color("#b08d58")
			style.set_border_width_all(2)
			style.set_corner_radius_all(4)
			style.content_margin_left = 10
			style.content_margin_right = 10
			button.add_theme_stylebox_override(state_name, style)
		var kind: String = pair[2]
		button.pressed.connect(func(): spend(player, kind))
		row.add_child(button)
	_refresh_upgrades()


func _refresh_upgrades() -> void:
	if upgrade_panel == null:
		return
	var available: int = points.get(player, 0)
	upgrade_panel.visible = available > 0 and state == MatchState.PLAYING
	points_label.text = "Tienes %d punto%s de mejora" % [available, "" if available == 1 else "s"]


func _finish_match(result: MatchState) -> void:
	super._finish_match(result)
	_refresh_upgrades()
