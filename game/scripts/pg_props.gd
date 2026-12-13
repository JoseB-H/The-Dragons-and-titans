extends RefCounted
## Kit de piezas del escenario y de las estructuras con forma propia.
## Recrea la forma y la paleta del juego original con geometría y shaders propios
## (ver docs/referencia/REFERENCIA_ORIGINAL.md). No usa recursos del original.

const COBBLE := preload("res://assets/pg/cobble.gdshader")
const STONE := preload("res://assets/pg/stone.gdshader")
const ROCK := preload("res://assets/pg/rock.gdshader")
const DOME := preload("res://assets/pg/dome.gdshader")
const GOLD := preload("res://assets/pg/gold_pool.gdshader")
const ENERGY := preload("res://assets/pg/energy.gdshader")
const FONT := preload("res://assets/fonts/Cinzel.ttf")

const GOLD_CRYSTAL := Color("e9d54a")
const RED_GLOW := Color(1.0, 0.18, 0.08)
const BLUE_ENERGY := Color(0.37, 0.78, 1.0)


static func shader(source: Shader, params := {}) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = source
	for key in params:
		material.set_shader_parameter(key, params[key])
	return material


static func glow(color: Color, energy := 2.0, metal := 0.1, rough := 0.35) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = energy
	material.metallic = metal
	material.roughness = rough
	return material


static func solid(color: Color, metal := 0.0, rough := 0.7) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metal
	material.roughness = rough
	return material


static func mount(parent: Node3D, mesh: Mesh, material: Material, at := Vector3.ZERO) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = material
	node.position = at
	parent.add_child(node)
	return node


static func cylinder(top: float, bottom: float, height: float, sides := 24) -> CylinderMesh:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
	mesh.radial_segments = sides
	mesh.rings = 2
	return mesh


static func rock_material(dark := Color("302b21"), mid := Color("6e5f42"), light := Color("a39474"), moss := 0.0, lump := 0.22) -> ShaderMaterial:
	return shader(ROCK, {"dark": dark, "mid": mid, "light": light, "moss_amount": moss, "lump": lump})


## Peñasco orgánico: esfera deformada por el shader de roca.
static func boulder(parent: Node3D, at: Vector3, size: Vector3, material: Material, spin := 0.0) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radial_segments = 28
	mesh.rings = 14
	var node := mount(parent, mesh, material, at)
	node.scale = size
	node.rotation.y = spin
	return node


## Pilar de roca que sube desde el vacío hasta `top` (altura del borde superior).
static func pillar(parent: Node3D, at: Vector3, top: float, depth: float, radius: float, material: Material) -> MeshInstance3D:
	var mesh := cylinder(radius, radius * 1.45, depth, 20)
	mesh.rings = 8
	return mount(parent, mesh, material, Vector3(at.x, top - depth * 0.5, at.z))


## Medallón circular de adoquín en anillos con borde de piedra clara.
static func medallion(parent: Node3D, at: Vector3, radius: float, top: float, depth := 1.2) -> Node3D:
	var root := Node3D.new()
	root.position = Vector3(at.x, top, at.z)
	parent.add_child(root)
	mount(root, cylinder(radius + 0.35, radius + 0.5, depth, 40), shader(STONE, {"blocks": 1.0, "block_size": 0.7}), Vector3.DOWN * depth * 0.5)
	var floor_mesh := cylinder(radius, radius, 0.06, 48)
	mount(root, floor_mesh, shader(COBBLE, {"polar": 1.0, "cells_per_meter": 3.2}), Vector3.UP * 0.02)
	return root


## Losa recta de piedra (pasarelas, muros, terrazas).
static func slab(parent: Node3D, at: Vector3, size: Vector3, material: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return mount(parent, mesh, material, at)


## Tesoro (Hoard): pila octogonal con estanque de oro y cuatro haces cian.
static func hoard(parent: Node3D, at: Vector3, top: float) -> Node3D:
	var root := Node3D.new()
	root.position = Vector3(at.x, top, at.z)
	parent.add_child(root)
	var stone := shader(STONE, {"blocks": 1.0, "block_size": 0.6, "base": Color("b6ad8c")})
	mount(root, cylinder(2.7, 3.0, 0.7, 8), stone, Vector3.UP * 0.2)
	var pool := cylinder(2.25, 2.25, 0.08, 8)
	mount(root, pool, shader(GOLD), Vector3.UP * 0.58)
	for side in range(4):
		var angle := PI / 8.0 + side * TAU / 4.0
		var corner := Vector3(cos(angle), 0, sin(angle)) * 2.55
		mount(root, cylinder(0.22, 0.32, 1.1, 8), stone, corner + Vector3.UP * 0.75)
		var beam := mount(root, cylinder(0.28, 0.22, 7.0, 12), shader(ENERGY, {"color": Color(0.25, 0.85, 1.0), "mode": 1, "intensity": 0.5}), corner + Vector3.UP * 4.6)
		beam.rotation.z = 0.12 * cos(angle)
		beam.rotation.x = -0.12 * sin(angle)
		beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.92, 0.35)
	light.light_energy = 2.2
	light.omni_range = 7.0
	light.position = Vector3.UP * 1.6
	root.add_child(light)
	return root


## Torreta aliada: tambor de piedra con domo de energía azul.
static func turret_drum(parent: Node3D, at: Vector3, top: float, tint := BLUE_ENERGY) -> Node3D:
	var root := Node3D.new()
	root.position = Vector3(at.x, top, at.z)
	parent.add_child(root)
	var stone := shader(STONE, {"blocks": 1.0, "block_size": 0.5, "base": Color("a49d82")})
	mount(root, cylinder(1.0, 1.15, 1.3, 20), stone, Vector3.UP * 0.65)
	mount(root, cylinder(1.12, 1.12, 0.18, 20), solid(Color("5b5646"), 0.2, 0.6), Vector3.UP * 1.32)
	var dome := SphereMesh.new()
	dome.radius = 1.05
	dome.height = 2.1
	dome.is_hemisphere = true
	var shell := mount(root, dome, shader(ENERGY, {"color": tint, "mode": 0, "intensity": 0.8}), Vector3.UP * 1.4)
	shell.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mount(root, cylinder(0.18, 0.25, 0.9, 10), solid(Color("2f2b26"), 0.4, 0.4), Vector3.UP * 1.85)
	return root


## Edificio con cúpula verde nervada sobre tambor de piedra.
static func dome_tower(parent: Node3D, at: Vector3, base_y: float, radius: float) -> Node3D:
	var root := Node3D.new()
	root.position = Vector3(at.x, base_y, at.z)
	parent.add_child(root)
	var stone := shader(STONE, {"blocks": 1.0, "block_size": 0.8, "base": Color("b8ab84")})
	mount(root, cylinder(radius * 1.05, radius * 1.12, 3.2, 32), stone, Vector3.UP * 1.6)
	mount(root, cylinder(radius * 1.12, radius * 1.12, 0.3, 32), solid(Color("8c8269")), Vector3.UP * 3.3)
	var cap := SphereMesh.new()
	cap.radius = radius
	cap.height = radius * 2.0
	cap.is_hemisphere = true
	cap.radial_segments = 48
	cap.rings = 16
	mount(root, cap, shader(DOME), Vector3.UP * 3.42)
	mount(root, cylinder(0.05, 0.22, 0.9, 8), solid(Color("6f7d60"), 0.5, 0.3), Vector3.UP * (3.42 + radius + 0.35))
	return root


## Etiqueta en el suelo con letra serif, como «Hoard» u «Obelisk» en el original.
static func ground_label(parent: Node3D, text: String, at: Vector3, size := 1.0) -> Label3D:
	var label := Label3D.new()
	label.text = text
	label.font = FONT
	label.font_size = 96
	label.outline_size = 18
	label.modulate = Color("efe6cf")
	label.outline_modulate = Color(0.08, 0.06, 0.04, 0.85)
	label.pixel_size = 0.011 * size
	label.rotation = Vector3(-PI / 2.0, 0, 0)
	label.position = at
	label.no_depth_test = false
	parent.add_child(label)
	return label


## Titán atrapado. kind = "demon" (rojo con cuernos) o "seraph" (claro y alado).
static func titan(parent: Node3D, kind: String, at := Vector3.ZERO, height := 3.2) -> Node3D:
	var root := Node3D.new()
	root.position = at
	parent.add_child(root)
	var s := height / 3.2
	var skin: Material
	var trim: Material
	if kind == "demon":
		skin = solid(Color("7a1a14"), 0.1, 0.55)
		trim = glow(Color(1.0, 0.35, 0.1), 1.4)
	else:
		skin = solid(Color("d8d2c0"), 0.55, 0.35)
		trim = glow(Color(0.65, 0.85, 1.0), 1.2)
	var torso := CapsuleMesh.new()
	torso.radius = 0.62 * s
	torso.height = 2.0 * s
	mount(root, torso, skin, Vector3.UP * 1.45 * s)
	var head := SphereMesh.new()
	head.radius = 0.4 * s
	head.height = 0.8 * s
	mount(root, head, skin, Vector3.UP * 2.75 * s)
	for side: float in [-1.0, 1.0]:
		var shoulder := SphereMesh.new()
		shoulder.radius = 0.42 * s
		shoulder.height = 0.84 * s
		mount(root, shoulder, skin, Vector3(side * 0.78 * s, 2.15 * s, 0))
		var arm := mount(root, CapsuleMesh.new(), skin, Vector3(side * 1.0 * s, 1.35 * s, 0.1 * s))
		arm.scale = Vector3.ONE * 0.62 * s
		arm.rotation.z = side * 0.35
		var eye := SphereMesh.new()
		eye.radius = 0.07 * s
		eye.height = 0.14 * s
		mount(root, eye, trim, Vector3(side * 0.15 * s, 2.82 * s, -0.33 * s))
		if kind == "demon":
			var horn := mount(root, cylinder(0.0, 0.16 * s, 1.2 * s, 8), solid(Color("1e130f"), 0.2, 0.35), Vector3(side * 0.42 * s, 3.2 * s, 0.1 * s))
			horn.rotation = Vector3(0.5, 0, -side * 0.7)
			var membrane := solid(Color("5a120d"), 0.0, 0.65)
			membrane.cull_mode = BaseMaterial3D.CULL_DISABLED
			var wing := mount(root, PrismMesh.new(), membrane, Vector3(side * 2.0 * s, 2.5 * s, 0.6 * s))
			wing.scale = Vector3(3.0, 2.2, 0.05) * s
			wing.rotation = Vector3(PI / 2.0 - 0.25, 0, side * 0.2)
			for bone in range(3):
				var finger := mount(root, cylinder(0.03 * s, 0.07 * s, 2.4 * s, 6), solid(Color("2b0d0a")), Vector3(side * (1.2 + bone * 0.55) * s, 2.65 * s, (0.2 + bone * 0.45) * s))
				finger.rotation = Vector3(0.0, side * (0.4 + bone * 0.35), side * PI / 2.0 - side * 0.15)
		else:
			var feather_mat := solid(Color("efe9da"), 0.25, 0.4)
			var gold_mat := solid(Color("c9a65a"), 0.8, 0.3)
			for feather in range(6):
				var plume := mount(root, BoxMesh.new(), feather_mat if feather % 2 == 0 else gold_mat, Vector3.ZERO)
				var length := (2.6 - feather * 0.25) * s
				plume.scale = Vector3(length, 0.05 * s, 0.34 * s)
				var fan: float = side * (0.15 + feather * 0.2)
				plume.rotation = Vector3(0.0, -fan, side * 0.22)
				plume.position = Vector3(side * 0.7 * s, (2.45 - feather * 0.06) * s, 0.35 * s) + Basis(Vector3.UP, plume.rotation.y) * Vector3(side * length * 0.5, 0, 0)
			var halo := TorusMesh.new()
			halo.inner_radius = 0.45 * s
			halo.outer_radius = 0.55 * s
			mount(root, halo, trim, Vector3(0, 3.35 * s, 0.1 * s))
	return root


## Forma propia de cada estructura enlazada a la jaula. Devuelve el nodo brillante
## principal (lo que `shatter()` oculta) y los materiales a apagar al morir.
static func skin(core: Node3D, kind: String, team_color: Color) -> Dictionary:
	var floor_y := -2.5
	var lights: Array[StandardMaterial3D] = []
	var main: Node3D
	match kind:
		"obelisk":
			var rock := rock_material(Color("302b21"), Color("6e5f42"), Color("a39474"), 0.0, 0.3)
			pillar(core, Vector3.ZERO, floor_y + 0.9, 12.0, 1.9, rock)
			boulder(core, Vector3(0, floor_y + 0.8, 0), Vector3(2.3, 0.9, 2.3), rock)
			var crystal := glow(GOLD_CRYSTAL, 1.25, 0.2, 0.2)
			lights.append(crystal)
			main = Node3D.new()
			core.add_child(main)
			var tilts := [Vector2(0, 0), Vector2(0.35, 0.3), Vector2(-0.4, 1.2), Vector2(0.3, 2.0), Vector2(-0.3, 2.9), Vector2(0.5, 3.7), Vector2(-0.55, 4.5), Vector2(0.62, 5.3), Vector2(-0.2, 6.0)]
			for index in range(tilts.size()):
				var t: Vector2 = tilts[index]
				var tall := 4.6 if index == 0 else 2.6 + 0.45 * (index % 3)
				var shard := mount(main, cylinder(0.05, 0.5 if index == 0 else 0.34, tall, 6), crystal, Vector3.ZERO)
				var lean := Basis(Vector3.UP, t.y) * Basis(Vector3.RIGHT, t.x)
				shard.basis = lean
				shard.position = Vector3(0, floor_y + 1.1, 0) + lean * Vector3.UP * tall * 0.5
			var ring := TorusMesh.new()
			ring.inner_radius = 1.25
			ring.outer_radius = 1.55
			ring.rings = 32
			var band := mount(core, ring, rock_material(Color("2a251c"), Color("5d5038"), Color("8f8264"), 0.0, 0.08), Vector3(0, floor_y + 1.9, 0))
			band.rotation = Vector3(0.35, 0, 0.2)
			var light := OmniLight3D.new()
			light.light_color = GOLD_CRYSTAL
			light.light_energy = 2.0
			light.omni_range = 6.0
			light.position = Vector3(0, floor_y + 3.0, 0)
			core.add_child(light)
		"shrine":
			var dark_rock := rock_material(Color("120d0a"), Color("2c1a1d"), Color("4a3030"), 0.0, 0.3)
			pillar(core, Vector3.ZERO, floor_y + 0.6, 10.0, 2.6, dark_rock)
			var obsidian := solid(Color("1f1815"), 0.35, 0.18)
			var ember := glow(RED_GLOW, 2.4)
			lights.append(ember)
			mount(core, cylinder(1.3, 1.8, 0.8, 7), obsidian, Vector3(0, floor_y + 1.0, 0))
			var spire := mount(core, cylinder(0.04, 0.75, 4.6, 7), obsidian, Vector3(0, floor_y + 3.6, 0))
			spire.rotation.y = 0.3
			for index in range(7):
				var angle := index * TAU / 7.0
				var out := Vector3(cos(angle), 0, sin(angle))
				var horn := mount(core, cylinder(0.02, 0.32, 2.6, 6), obsidian, out * 1.35 + Vector3.UP * (floor_y + 2.2))
				horn.basis = Basis(out.cross(Vector3.UP).normalized(), -0.6)
				var vein := mount(core, cylinder(0.01, 0.08, 1.6, 4), ember, out * 1.15 + Vector3.UP * (floor_y + 1.9))
				vein.basis = horn.basis
			var heart := SphereMesh.new()
			heart.radius = 0.5
			heart.height = 1.0
			main = mount(core, heart, ember, Vector3(0, floor_y + 2.0, 0))
			var light := OmniLight3D.new()
			light.light_color = RED_GLOW
			light.light_energy = 2.5
			light.omni_range = 7.0
			light.position = Vector3(0, floor_y + 2.4, 0)
			core.add_child(light)
		"cage_demon", "cage_seraph":
			var stone := shader(STONE, {"blocks": 1.0, "block_size": 0.6, "base": Color("9d967e") if kind == "cage_demon" else Color("4a3c3a")})
			mount(core, cylinder(2.5, 2.8, 0.6, 32), stone, Vector3(0, floor_y + 0.3, 0))
			mount(core, cylinder(2.15, 2.15, 0.06, 32), glow(BLUE_ENERGY, 1.2), Vector3(0, floor_y + 0.64, 0))
			main = titan(core, "demon" if kind == "cage_demon" else "seraph", Vector3(0, floor_y + 0.6, 0), 3.6)
			var bolt := shader(ENERGY, {"color": Color(0.3, 0.62, 1.0), "mode": 2, "intensity": 0.7})
			for index in range(10):
				var angle := index * TAU / 10.0
				var bar := mount(core, cylinder(0.045, 0.045, 4.6, 6), bolt, Vector3(cos(angle) * 1.95, floor_y + 2.9, sin(angle) * 1.95))
				bar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var crown := TorusMesh.new()
			crown.inner_radius = 1.85
			crown.outer_radius = 2.05
			crown.rings = 40
			mount(core, crown, bolt, Vector3(0, floor_y + 5.2, 0))
			var light := OmniLight3D.new()
			light.light_color = BLUE_ENERGY
			light.light_energy = 2.0
			light.omni_range = 7.0
			light.position = Vector3(0, floor_y + 3.0, 0)
			core.add_child(light)
		"keep_gate":
			return keep_gate(core, team_color)
	return {"main": main, "lights": lights}


## Torre elemental: pilón de obsidiana con púas y cristal del color del equipo.
## Devuelve el cristal, que se oculta al morir la torre.
static func tower_skin(tower: Node3D, color: Color) -> Node3D:
	var obsidian := solid(Color("1c1513"), 0.35, 0.2)
	var dark_rock := rock_material(Color("120d0a"), Color("2c1a1d"), Color("4a3a36"), 0.0, 0.18)
	boulder(tower, Vector3(0, -1.25, 0), Vector3(1.4, 0.5, 1.4), dark_rock)
	mount(tower, cylinder(0.35, 0.8, 2.4, 6), obsidian, Vector3.UP * 0.0)
	for index in range(4):
		var angle := index * TAU / 4.0 + 0.4
		var out := Vector3(cos(angle), 0, sin(angle))
		var spike := mount(tower, cylinder(0.01, 0.18, 1.5, 5), obsidian, out * 0.62 + Vector3.UP * 0.6)
		spike.basis = Basis(out.cross(Vector3.UP).normalized(), -0.5)
	var crystal := mount(tower, cylinder(0.02, 0.34, 1.3, 6), glow(color, 2.0, 0.2, 0.2), Vector3.UP * 1.75)
	var light := OmniLight3D.new()
	light.light_color = color
	light.light_energy = 1.2
	light.omni_range = 4.0
	light.position = Vector3.UP * 1.8
	crystal.add_child(light)
	return crystal


## Rayo de enlace entre una torre y la estructura que protege.
static func link_beam(parent: Node3D, from: Vector3, to: Vector3, color: Color) -> MeshInstance3D:
	var span := to - from
	var beam := mount(parent, cylinder(0.06, 0.06, span.length(), 6), shader(ENERGY, {"color": color, "mode": 2, "intensity": 0.6}), (from + to) * 0.5)
	beam.basis = Basis(Quaternion(Vector3.UP, span.normalized()))
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return beam


## Keep Gate de Nethergate: muro de bloques de piedra redondeados con una puerta
## central y runa del equipo (referencia: video B 2:20). Devuelve la runa.
static func keep_gate(core: Node3D, color: Color) -> Dictionary:
	var floor_y := -2.1
	var stone := rock_material(Color("2a2721"), Color("5a5446"), Color("8c8470"), 0.15, 0.12)
	var random := RandomNumberGenerator.new()
	random.seed = 4040
	for row in range(3):
		for index in range(-5, 6):
			if abs(index) <= 1 and row < 2:
				continue
			var z := index * 1.55 + (0.75 if row % 2 else 0.0)
			var size := Vector3(2.3, 1.2, 1.4) * random.randf_range(0.9, 1.15)
			boulder(core, Vector3(random.randf_range(-0.25, 0.25), floor_y + 0.7 + row * 1.1, z), size, stone, random.randf() * TAU)
	for side in [-1.0, 1.0]:
		var post := mount(core, cylinder(0.85, 1.1, 4.6, 10), shader(STONE, {"blocks": 1.0, "block_size": 0.55, "base": Color("6d6656")}), Vector3(0, floor_y + 2.2, side * 1.75))
		post.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	var rune := glow(color, 1.8)
	var mark := mount(core, cylinder(0.55, 0.55, 0.12, 6), rune, Vector3(0, floor_y + 1.6, 0))
	mark.rotation.z = PI / 2.0
	return {"main": mark, "lights": [rune]}


## Torre de cristal (Nethergate): roca, tambor de piedra y cristal del equipo.
static func crystal_tower(tower: Node3D, color: Color) -> Node3D:
	var rock := rock_material(Color("2a2721"), Color("514b3c"), Color("7d7461"), 0.3, 0.2)
	boulder(tower, Vector3(0, -1.3, 0), Vector3(1.6, 0.55, 1.6), rock)
	mount(tower, cylinder(0.75, 0.95, 1.6, 12), shader(STONE, {"blocks": 1.0, "block_size": 0.45, "base": Color("6d6656")}), Vector3.UP * -0.35)
	var crystal_mat := glow(color, 1.8, 0.2, 0.15)
	var cluster := Node3D.new()
	tower.add_child(cluster)
	for index in range(5):
		var angle := index * TAU / 5.0
		var lean := 0.0 if index == 0 else 0.42
		var tall := 2.0 if index == 0 else 1.2
		var shard := mount(cluster, cylinder(0.03, 0.28 if index == 0 else 0.18, tall, 6), crystal_mat, Vector3.ZERO)
		shard.basis = Basis(Vector3.UP, angle) * Basis(Vector3.RIGHT, lean)
		shard.position = Vector3(0, 0.45, 0) + shard.basis * Vector3.UP * tall * 0.5
	var light := OmniLight3D.new()
	light.light_color = color
	light.light_energy = 1.3
	light.omni_range = 4.5
	light.position = Vector3.UP * 1.2
	cluster.add_child(light)
	return cluster


## Racimo de cristales azules del suelo (referencia: video B 2:50).
static func crystal_patch(parent: Node3D, at: Vector3, count: int, seed_value: int, color := Color(0.3, 0.55, 1.0)) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = seed_value
	var mat := glow(color, 1.1, 0.3, 0.12)
	for index in range(count):
		var offset := Vector3(random.randf_range(-1.6, 1.6), 0, random.randf_range(-1.6, 1.6))
		var tall := random.randf_range(0.6, 1.8)
		var shard := mount(parent, cylinder(0.02, random.randf_range(0.1, 0.22), tall, 5), mat, Vector3.ZERO)
		shard.basis = Basis(Vector3.UP, random.randf() * TAU) * Basis(Vector3.RIGHT, random.randf_range(0.0, 0.5))
		shard.position = at + offset + shard.basis * Vector3.UP * tall * 0.5


## Portal de fuego dorado en un marco de piedra, de pie y mirando a `facing`.
static func portal(parent: Node3D, at: Vector3, facing: float, size := 3.2) -> Node3D:
	var root := Node3D.new()
	root.position = at
	root.rotation.y = facing
	parent.add_child(root)
	var ring := TorusMesh.new()
	ring.inner_radius = size * 0.5
	ring.outer_radius = size * 0.5 + 0.45
	ring.rings = 36
	var frame := mount(root, ring, rock_material(Color("2a2721"), Color("5a5446"), Color("8c8470"), 0.0, 0.06), Vector3.UP * size * 0.55)
	frame.rotation.x = PI / 2.0
	var disc := QuadMesh.new()
	disc.size = Vector2(size, size)
	mount(root, disc, shader(preload("res://assets/pg/portal.gdshader")), Vector3.UP * size * 0.55)
	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.78, 0.3)
	light.light_energy = 2.0
	light.omni_range = 7.0
	light.position = Vector3(0, size * 0.55, 0.8)
	root.add_child(light)
	return root


## Aplica el entorno al WorldEnvironment que ya tenga la escena (Godot usa uno solo).
static func apply_environment(landscape: Node, env: Environment) -> void:
	var holder := landscape.get_parent()
	var world: WorldEnvironment = null
	if holder != null:
		world = holder.get_node_or_null("WorldEnvironment") as WorldEnvironment
	if world == null:
		world = WorldEnvironment.new()
		landscape.add_child(world)
	world.environment = env
