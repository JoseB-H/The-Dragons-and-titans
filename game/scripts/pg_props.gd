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
const HOARD_MODEL := preload("res://assets/pg/modelos/tesoro.glb")
const CAGE_MODEL := preload("res://assets/pg/modelos/jaula.glb")
const OBELISK_SLABS := preload("res://assets/pg/modelos/obelisco_losas.glb")
const KEEP_WALL := preload("res://assets/nethergate/keep_muro.glb")
const KEEP_DOOR := preload("res://assets/nethergate/keep_puerta.glb")
const CRYSTAL_FIELD := preload("res://assets/nethergate/campo_cristales.glb")
const NETHER_TOWER_BASE := preload("res://assets/nethergate/torre_nether_base.glb")
const NETHER_TOWER_CRYSTAL := preload("res://assets/nethergate/torre_nether_cristal.glb")
const CRYSTAL_SHADER := preload("res://assets/nethergate/cristal.gdshader")
const FLOATING_ROCKS := [
	preload("res://assets/pg/modelos/roca_flotante_a.glb"),
	preload("res://assets/pg/modelos/roca_flotante_b.glb"),
	preload("res://assets/pg/modelos/roca_flotante_c.glb"),
]
const RED_GLOW := Color(1.0, 0.18, 0.08)
const BLUE_ENERGY := Color(0.37, 0.78, 1.0)


## Materiales, mallas compartidos: piezas iguales reutilizan el mismo recurso, lo que
## ahorra memoria y cambios de estado en la GPU. Pide `unique = true` si vas a
## modificar el material de una sola pieza (por ejemplo, el color de una runa).
static var _materials := {}
static var _meshes := {}
## Por debajo de esta altura la decoración no proyecta sombra: queda bajo el plano
## de vuelo y su sombra caería en las nubes o el vacío.
const SHADOW_FLOOR := -2.5


static func shader(source: Shader, params := {}, unique := false) -> ShaderMaterial:
	var key := ""
	if not unique:
		var names := params.keys()
		names.sort()
		key = source.resource_path
		for name in names:
			key += "|%s=%s" % [name, params[name]]
		if _materials.has(key):
			return _materials[key]
	var material := ShaderMaterial.new()
	material.shader = source
	for name in params:
		material.set_shader_parameter(name, params[name])
	if not unique:
		_materials[key] = material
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


## Material liso compartido por color, metal y rugosidad (no lo modifiques después).
static func solid(color: Color, metal := 0.0, rough := 0.7) -> StandardMaterial3D:
	var key := "solid|%s|%s|%s" % [color.to_html(), metal, rough]
	if _materials.has(key):
		return _materials[key]
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metal
	material.roughness = rough
	_materials[key] = material
	return material


static func mount(parent: Node3D, mesh: Mesh, material: Material, at := Vector3.ZERO) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = material
	node.position = at
	parent.add_child(node)
	var height := node.global_position.y if node.is_inside_tree() else at.y
	if height < SHADOW_FLOOR:
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node


static func cylinder(top: float, bottom: float, height: float, sides := 24) -> CylinderMesh:
	var key := "cyl|%s|%s|%s|%s" % [top, bottom, height, sides]
	if _meshes.has(key):
		return _meshes[key]
	var mesh := CylinderMesh.new()
	_meshes[key] = mesh
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
	mesh.radial_segments = sides
	mesh.rings = 2
	return mesh


static func rock_material(dark := Color("302b21"), mid := Color("6e5f42"), light := Color("a39474"), moss := 0.0, lump := 0.22, cracks := 0.0) -> ShaderMaterial:
	var params := {"dark": dark, "mid": mid, "light": light, "moss_amount": moss, "lump": lump}
	if cracks > 0.0:
		params["cracks"] = cracks
	return shader(ROCK, params)


## Peñasco orgánico: esfera deformada por el shader de roca.
static func boulder(parent: Node3D, at: Vector3, size: Vector3, material: Material, spin := 0.0) -> MeshInstance3D:
	if not _meshes.has("boulder"):
		var sphere := SphereMesh.new()
		sphere.radial_segments = 28
		sphere.rings = 14
		_meshes["boulder"] = sphere
	var node := mount(parent, _meshes["boulder"], material, at)
	node.scale = size
	node.rotation.y = spin
	return node


## Peñasco flotante del video A (8:30): roca angulosa, casi plana arriba y afilada abajo
## (tools/art/build_rocas_flotantes.py). `at` y `size` como en boulder(): centro y semiejes.
## El material debe tener `lump` 0: las caras son planas y el relieve las separaría.
static func floating_rock(parent: Node3D, at: Vector3, size: Vector3, material: Material, spin := 0.0, variant := 0) -> MeshInstance3D:
	var key := "floating_rock_%d" % (variant % FLOATING_ROCKS.size())
	if not _meshes.has(key):
		var holder: Node3D = FLOATING_ROCKS[variant % FLOATING_ROCKS.size()].instantiate()
		_meshes[key] = (holder.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
		holder.free()
	# El modelo mide 1 m de radio y unos 2,4 m de alto: la cara de arriba queda algo por
	# encima del centro y la punta, por debajo de la esfera que sustituye.
	var node := mount(parent, _meshes[key], material, at + Vector3.UP * size.y * 0.55)
	node.scale = Vector3(size.x * 0.8, size.y * 0.8, size.z * 0.8)
	node.rotation.y = spin
	return node


## Pilar de roca que sube desde el vacío hasta `top` (altura del borde superior).
static func pillar(parent: Node3D, at: Vector3, top: float, depth: float, radius: float, material: Material) -> MeshInstance3D:
	var key := "pillar|%s|%s" % [radius, depth]
	if not _meshes.has(key):
		var column := cylinder(radius, radius * 1.45, depth, 20).duplicate() as CylinderMesh
		column.rings = 8
		_meshes[key] = column
	var mesh: CylinderMesh = _meshes[key]
	return mount(parent, mesh, material, Vector3(at.x, top - depth * 0.5, at.z))


## Medallón circular de adoquín en anillos con borde de piedra clara.
static func medallion(parent: Node3D, at: Vector3, radius: float, top: float, depth := 1.2) -> Node3D:
	var root := Node3D.new()
	root.position = Vector3(at.x, top, at.z)
	parent.add_child(root)
	mount(root, cylinder(radius + 0.35, radius + 0.5, depth, 40), shader(STONE, {"blocks": 1.0, "block_size": 0.7}), Vector3.DOWN * depth * 0.5)
	var floor_mesh := cylinder(radius, radius, 0.06, 48)
	# Adoquín menudo y gris en anillos, abombado a la vista (video A 5:20).
	mount(root, floor_mesh, shader(COBBLE, {"polar": 1.0, "cells_per_meter": 7.0, "setts": 1.0, "dome": 0.45,
		"disc_radius": radius, "stone_a": Color("6d6b66"), "stone_b": Color("b9b6ad"), "mortar": Color("2b2925")}), Vector3.UP * 0.02)
	return root


## Losa recta de piedra (pasarelas, muros, terrazas).
static func slab(parent: Node3D, at: Vector3, size: Vector3, material: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return mount(parent, mesh, material, at)


## Tesoro (Hoard), como en el video A (5:05-5:20): estanque de oro dentro de un borde de
## bloques pardos, cuatro colmillos de cristal que lanzan haces cian hacia fuera y monedas
## desparramadas alrededor. Borde, colmillos y monedas: tools/art/build_tesoro.py.
static func hoard(parent: Node3D, at: Vector3, top: float) -> Node3D:
	var root := Node3D.new()
	root.position = Vector3(at.x, top, at.z)
	parent.add_child(root)
	var model: Node3D = HOARD_MODEL.instantiate()
	model.name = "TesoroModelo"
	root.add_child(model)
	var looks := {
		"Borde": shader(STONE, {"blocks": 1.0, "block_size": 0.45, "base": Color("7a5f3d")}),
		"Cristal": glow(Color(0.3, 0.82, 1.0), 0.9, 0.0, 0.15),
		"Moneda": _coin_material(),
	}
	for found in model.find_children("*", "MeshInstance3D", true, false):
		var mesh_node := found as MeshInstance3D
		# Sin sombra: cientos de monedas y bloques encarecen el pase de sombras para nada.
		mesh_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for surface in mesh_node.mesh.get_surface_count():
			var source := mesh_node.mesh.surface_get_material(surface)
			if source != null and looks.has(source.resource_name):
				mesh_node.set_surface_override_material(surface, looks[source.resource_name])
	mount(root, cylinder(2.3, 2.3, 0.08, 8), shader(GOLD), Vector3.UP * 0.56)
	# Haces cian desde la punta de cada colmillo, abiertos hacia fuera.
	var beam_material := shader(ENERGY, {"color": Color(0.25, 0.85, 1.0), "mode": 1, "intensity": 1.3})
	for side in range(4):
		var angle := PI / 8.0 + side * TAU / 4.0
		var out := Vector3(cos(angle), 0, sin(angle))
		var tip := out * 3.32 + Vector3.UP * 2.1
		var direction := (out * 0.38 + Vector3.UP).normalized()
		var beam := mount(root, cylinder(0.34, 0.1, 7.0, 12), beam_material, tip + direction * 3.5)
		beam.basis = Basis(Quaternion(Vector3.UP, direction))
		beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.92, 0.35)
	light.light_energy = 2.2
	light.omni_range = 7.0
	light.position = Vector3.UP * 1.6
	root.add_child(light)
	return root


static func _coin_material() -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(1.0, 0.78, 0.22)
	material.metallic = 0.6
	material.roughness = 0.35
	material.emission_enabled = true
	material.emission = Color(0.75, 0.52, 0.08)
	material.emission_energy_multiplier = 0.85
	return material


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
	# Titán de la jaula: modelo propio (tools/art/build_titan.py, variantes demon y seraph).
	var root := Node3D.new()
	root.position = at
	# El demonio (jaula aliada, x < 0) mira hacia +X; el serafín (rival), hacia −X.
	root.rotation.y = -PI * 0.5 if kind == "demon" else PI * 0.5
	parent.add_child(root)
	var model: Node3D = load("res://assets/titans/titan_demon.glb" if kind == "demon" else "res://assets/titans/titan_seraph.glb").instantiate()
	model.scale = Vector3.ONE * height / 3.2
	root.add_child(model)
	var tint := Color(1.0, 0.35, 0.1) if kind == "demon" else Color(0.65, 0.85, 1.0)
	for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		for index in mesh.mesh.get_surface_count():
			var source := mesh.get_active_material(index) as StandardMaterial3D
			if source != null and source.resource_name == "Rune":
				var rune := source.duplicate() as StandardMaterial3D
				rune.albedo_color = tint
				rune.emission_enabled = true
				rune.emission = tint
				rune.emission_energy_multiplier = 2.6
				mesh.set_surface_override_material(index, rune)
	for node in model.find_children("*", "AnimationPlayer", true, false):
		var player := node as AnimationPlayer
		if player.has_animation(&"Idle"):
			player.get_animation(&"Idle").loop_mode = Animation.LOOP_LINEAR
			player.play(&"Idle")
	return root


## Forma propia de cada estructura enlazada a la jaula. Devuelve el nodo brillante
## principal (lo que `shatter()` oculta) y los materiales a apagar al morir.
static func skin(core: Node3D, kind: String, team_color: Color) -> Dictionary:
	var floor_y := -2.5
	var lights: Array[StandardMaterial3D] = []
	var main: Node3D
	match kind:
		"obelisk":
			var rock := rock_material(Color("302b21"), Color("6e5f42"), Color("a39474"), 0.0, 0.3, 1.0)
			# Roca alta modelada (casi sin relieve: el pilar se escala ×2 en altura) con una
			# espiral de piedra que la rodea, como en el video A (7:25).
			var column := rock_material(Color("302b21"), Color("6e5f42"), Color("a39474"), 0.0, 0.06, 0.8)
			rock_pillar(core, Vector3.ZERO, floor_y + 0.9, 12.0, 1.7, column, 1)
			var step_stone := rock_material(Color("3b3427"), Color("80704f"), Color("b3a582"), 0.0, 0.04)
			var step := BoxMesh.new()
			# Peldaños con el lado largo tangente; empiezan bajo la corona para que se lea
			# como una rampa que baja en espiral, no como una rueda dentada.
			step.size = Vector3(0.7, 0.26, 1.15)
			for index in range(20):
				var angle := index * 0.42
				var down := 1.0 + index * 0.5
				var reach := 1.8 + down * 0.08
				var stair := mount(core, step, step_stone, Vector3(cos(angle) * reach, floor_y + 0.55 - down, sin(angle) * reach))
				stair.rotation.y = -angle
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
			# Corona de losas oscuras que se abren como pétalos alrededor de los cristales
			# (video A 7:25). Modelo de tools/art/build_obelisco.py.
			var slabs: Node3D = OBELISK_SLABS.instantiate()
			slabs.name = "ObeliscoLosas"
			slabs.position = Vector3(0, floor_y + 0.95, 0)
			core.add_child(slabs)
			override_materials(slabs, {"Losa": rock_material(Color("1a1816"), Color("35312d"), Color("615a52"), 0.0, 0.0, 0.6)})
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
			# Jaula del video A (6:15): barrotes curvos como cuernos que se cierran sobre el
			# titán y rayos azules entre ellos. Modelo de tools/art/build_jaula.py.
			var ally := kind == "cage_demon"
			var bolt := shader(ENERGY, {"color": Color(0.55, 0.85, 1.0), "mode": 2, "intensity": 1.7})
			var looks := {
				"Piedra": shader(STONE, {"blocks": 1.0, "block_size": 0.6, "base": Color("9d967e") if ally else Color("4a3c3a")}),
				"Cuerno": solid(Color("6e3d24") if ally else Color("2b2127"), 0.45, 0.35),
				"Rayo": bolt,
			}
			var model: Node3D = CAGE_MODEL.instantiate()
			model.name = "JaulaModelo"
			model.position = Vector3(0, floor_y, 0)
			core.add_child(model)
			for found in model.find_children("*", "MeshInstance3D", true, false):
				var mesh_node := found as MeshInstance3D
				mesh_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				for surface in mesh_node.mesh.get_surface_count():
					var source := mesh_node.mesh.surface_get_material(surface)
					if source != null and looks.has(source.resource_name):
						mesh_node.set_surface_override_material(surface, looks[source.resource_name])
			mount(core, cylinder(2.0, 2.0, 0.06, 32), glow(BLUE_ENERGY, 1.2), Vector3(0, floor_y + 0.61, 0))
			main = titan(core, "demon" if ally else "seraph", Vector3(0, floor_y + 0.6, 0), 3.6)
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


## Keep Gate de Nethergate: muro de bloques de piedra facetados con pilares y una puerta
## de tablones con la runa del equipo (referencia: video B 2:20 y 6:25). Devuelve la puerta.
static func keep_gate(core: Node3D, color: Color) -> Dictionary:
	var floor_y := -2.1
	# Muro de bloques facetados y pilares (tools/art/build_keep_gate.py).
	var wall: Node3D = KEEP_WALL.instantiate()
	wall.name = "KeepMuro"
	wall.position = Vector3(0, floor_y, 0)
	core.add_child(wall)
	override_materials(wall, {"Roca": rock_material(Color("2a2721"), Color("5a5446"), Color("8c8470"), 0.15, 0.12)})
	# Puerta de tablones con herrajes y la runa del equipo: se oculta entera cuando cae
	# la Keep Gate y deja pasar al titán.
	var door := Node3D.new()
	door.name = "PuertaKeep"
	core.add_child(door)
	var planks: Node3D = KEEP_DOOR.instantiate()
	planks.position = Vector3(0, floor_y, 0)
	door.add_child(planks)
	override_materials(planks, {"Madera": solid(Color("3d2817"), 0.0, 0.9), "Hierro": solid(Color("26272a"), 0.7, 0.4)})
	var rune := glow(color, 1.8)
	var mark := mount(door, cylinder(0.55, 0.55, 0.34, 6), rune, Vector3(0, floor_y + 1.6, 0))
	mark.rotation.z = PI / 2.0
	return {"main": door, "lights": [rune]}


## Pone a cada superficie de un modelo importado el material del juego según el nombre de
## su material en Blender.
static func override_materials(model: Node3D, looks: Dictionary) -> void:
	for found in model.find_children("*", "MeshInstance3D", true, false):
		var mesh_node := found as MeshInstance3D
		for surface in mesh_node.mesh.get_surface_count():
			var source := mesh_node.mesh.surface_get_material(surface)
			if source != null and looks.has(source.resource_name):
				mesh_node.set_surface_override_material(surface, looks[source.resource_name])


## Torre de cristal (Nethergate, video B 0:05): dado de piedra oscura con gemas del equipo
## en las esquinas y, encima, un cristal oscuro en rombo que brilla con el color del equipo.
## Modelos de tools/art/build_torre_nether.py. Devuelve el cristal, que se oculta al caer.
static func crystal_tower(tower: Node3D, color: Color) -> Node3D:
	var rock := rock_material(Color("2a2721"), Color("514b3c"), Color("7d7461"), 0.3, 0.2)
	boulder(tower, Vector3(0, -1.3, 0), Vector3(1.7, 0.55, 1.7), rock)
	var plinth: Node3D = NETHER_TOWER_BASE.instantiate()
	plinth.name = "TorreNetherBase"
	plinth.position = Vector3(0, -1.35, 0)
	plinth.scale = Vector3.ONE * 1.05
	tower.add_child(plinth)
	override_materials(plinth, {
		"Piedra": shader(STONE, {"blocks": 1.0, "block_size": 0.4, "base": Color("2b2825")}),
		"Gema": glow(color, 1.8, 0.2, 0.15),
	})
	var cluster := Node3D.new()
	cluster.name = "CristalTorre"
	tower.add_child(cluster)
	var crystal: Node3D = NETHER_TOWER_CRYSTAL.instantiate()
	crystal.position = plinth.position
	crystal.scale = plinth.scale
	cluster.add_child(crystal)
	var heart := glow(color.darkened(0.7), 1.1, 0.3, 0.12)
	override_materials(crystal, {"Cristal": heart})
	var light := OmniLight3D.new()
	light.light_color = color
	light.light_energy = 1.3
	light.omni_range = 4.5
	light.position = Vector3.UP * 0.9
	cluster.add_child(light)
	return cluster


## Campo de cristales de Nethergate (video B 2:50): cientos de púas azules en abanico sobre
## un montículo, con una roca oscura en medio. Modelo de tools/art/build_cristales.py.
static func crystal_field(parent: Node3D, at: Vector3, yaw: float, size := 1.0) -> Node3D:
	var field: Node3D = CRYSTAL_FIELD.instantiate()
	field.name = "CampoCristales%d" % parent.get_child_count()
	field.position = at
	field.rotation.y = yaw
	field.scale = Vector3.ONE * size
	parent.add_child(field)
	var crystal := ShaderMaterial.new()
	crystal.shader = CRYSTAL_SHADER
	override_materials(field, {"Cristal": crystal, "Roca": rock_material(Color("1c1a17"), Color("34302a"), Color("4e483e"), 0.0, 0.1)})
	for found in field.find_children("*", "MeshInstance3D", true, false):
		(found as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var light := OmniLight3D.new()
	light.light_color = Color(0.45, 0.7, 1.0)
	light.light_energy = 1.2
	light.omni_range = 5.0
	light.position = Vector3.UP * 1.2
	field.add_child(light)
	return field


## Portal de fuego dorado en un marco de piedra, de pie y mirando a `facing`.
## `flames`: llamas que suben por el aro, como el portal de la base de Nethergate (video B 3:20).
static func portal(parent: Node3D, at: Vector3, facing: float, size := 3.2, flames := false) -> Node3D:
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
	if flames:
		root.add_child(_portal_flames(size))
	return root


static func _portal_flames(size: float) -> CPUParticles3D:
	var fire := CPUParticles3D.new()
	fire.name = "LlamasPortal"
	fire.amount = 90
	fire.lifetime = 0.9
	fire.position = Vector3.UP * size * 0.55
	fire.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	fire.emission_ring_axis = Vector3(0, 0, 1)
	fire.emission_ring_radius = size * 0.5 + 0.3
	fire.emission_ring_inner_radius = size * 0.5
	fire.emission_ring_height = 0.2
	fire.direction = Vector3.UP
	fire.spread = 25.0
	fire.gravity = Vector3(0, 2.5, 0)
	fire.initial_velocity_min = 0.6
	fire.initial_velocity_max = 1.4
	fire.scale_amount_min = 0.5
	fire.scale_amount_max = 1.0
	var curve := Curve.new()
	curve.add_point(Vector2(0, 0.4))
	curve.add_point(Vector2(0.3, 1.0))
	curve.add_point(Vector2(1, 0))
	fire.scale_amount_curve = curve
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1.0, 0.85, 0.35))
	ramp.set_color(1, Color(0.9, 0.25, 0.05, 0.0))
	fire.color_ramp = ramp
	var quad := QuadMesh.new()
	quad.size = Vector2(0.9, 1.3)
	var flame := StandardMaterial3D.new()
	flame.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flame.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	flame.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	flame.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	flame.vertex_color_use_as_albedo = true
	flame.albedo_texture = _flame_texture()
	quad.material = flame
	fire.mesh = quad
	fire.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return fire


## Lengua de fuego suave dibujada por código (64×96): más ancha abajo, punta arriba.
static func _flame_texture() -> ImageTexture:
	if _meshes.has("flame_texture"):
		return _meshes["flame_texture"]
	var image := Image.create(64, 96, false, Image.FORMAT_RGBA8)
	for y in 96:
		for x in 64:
			var v := 1.0 - y / 95.0
			var half := 0.5 * pow(1.0 - v, 0.6) * (0.9 if v < 0.85 else 0.9 - (v - 0.85) * 4.0)
			var dx := absf((x - 31.5) / 32.0)
			var a := clampf(1.0 - dx / maxf(half, 0.01), 0.0, 1.0) * clampf(v * 3.0, 0.0, 1.0)
			image.set_pixel(x, y, Color(1, 1, 1, a * a))
	var texture := ImageTexture.create_from_image(image)
	_meshes["flame_texture"] = texture
	return texture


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
	# Viento ambiente de los escenarios recreados.
	if landscape.get_node_or_null("Viento") == null:
		preload("res://scripts/sfx.gd").ambience(landscape)
	# Sombra del sol solo cerca de la cámara: menos objetos en la pasada de sombras.
	var sun: DirectionalLight3D = holder.get_node_or_null("Sun") as DirectionalLight3D if holder != null else null
	if sun != null:
		sun.directional_shadow_max_distance = 60.0
		sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS


## Saeta de balista: astil de madera, punta de hierro, tres plumas y estela del color del
## equipo. Mira hacia +X. Diseño del proyecto (no hay imágenes del original).
static func ballista_bolt(color: Color) -> Node3D:
	var bolt := Node3D.new()
	bolt.name = "Saeta"
	var wood := solid(Color("6b4a2b"), 0.0, 0.75)
	var iron := solid(Color("3a3734"), 0.7, 0.35)
	var shaft := mount(bolt, cylinder(0.07, 0.07, 2.6, 8), wood)
	shaft.rotation.z = PI * 0.5
	var head := mount(bolt, cylinder(0.0, 0.2, 0.6, 8), iron, Vector3(1.6, 0, 0))
	head.rotation.z = -PI * 0.5
	var collar := mount(bolt, cylinder(0.11, 0.11, 0.16, 8), iron, Vector3(1.2, 0, 0))
	collar.rotation.z = PI * 0.5
	var fin := BoxMesh.new()
	fin.size = Vector3(0.55, 0.32, 0.02)
	for i in 3:
		var holder := Node3D.new()
		holder.rotation.x = TAU * i / 3.0
		bolt.add_child(holder)
		mount(holder, fin, solid(color.lightened(0.25), 0.0, 0.6), Vector3(-1.05, 0.2, 0))
	var streak := QuadMesh.new()
	streak.size = Vector2(3.2, 0.36)
	var trail := glow(color, 3.0)
	trail.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	trail.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	trail.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	trail.cull_mode = BaseMaterial3D.CULL_DISABLED
	trail.albedo_color = Color(color, 0.55)
	for angle in [0.0, PI * 0.5]:
		var plane := mount(bolt, streak, trail, Vector3(-2.6, 0, 0))
		plane.name = "Estela"
		plane.rotation.x = angle
	return bolt


## Poción que sueltan los esbirros en ARAM: matraz de vidrio con líquido luminoso,
## cuello y corcho. Verde = vida, azul = maná. Diseño del proyecto.
static func potion_flask(color: Color) -> Node3D:
	var flask := Node3D.new()
	flask.name = "Pocion"
	var glass := solid(Color(0.85, 0.95, 1.0), 0.0, 0.05)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.albedo_color = Color(0.85, 0.95, 1.0, 0.28)
	glass.cull_mode = BaseMaterial3D.CULL_BACK
	var body := SphereMesh.new()
	body.radius = 0.36
	body.height = 0.7
	body.radial_segments = 16
	body.rings = 8
	var liquid := SphereMesh.new()
	liquid.radius = 0.3
	liquid.height = 0.56
	liquid.radial_segments = 16
	liquid.rings = 8
	mount(flask, liquid, glow(color, 0.35), Vector3(0, 0.3, 0))
	mount(flask, body, glass, Vector3(0, 0.34, 0)).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mount(flask, cylinder(0.09, 0.12, 0.3, 10), glass, Vector3(0, 0.8, 0)).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mount(flask, cylinder(0.1, 0.09, 0.14, 8), solid(Color("8a6a43"), 0.0, 0.9), Vector3(0, 1.0, 0))
	var halo := OmniLight3D.new()
	halo.light_color = color
	halo.light_energy = 0.8
	halo.omni_range = 2.2
	halo.position = Vector3(0, 0.4, 0)
	flask.add_child(halo)
	return flask


## Adoquín horneado en textura (tools/art/hornear_adoquin.py): mismo dibujo que
## cobble.gdshader pero varias veces más barato de pintar, para suelos que ocupan
## toda la pantalla. Una tesela = 10 adoquines; `repeats` = teselas por lado de la malla.
static func cobble_baked(repeats := Vector2.ONE) -> StandardMaterial3D:
	var key := "cobble_baked_%s" % repeats
	if _materials.has(key):
		return _materials[key]
	var material := StandardMaterial3D.new()
	material.albedo_texture = preload("res://assets/pg/cobble_albedo.png")
	material.normal_enabled = true
	material.normal_texture = preload("res://assets/pg/cobble_normal.png")
	material.roughness = 0.88
	# UV de la malla repetidas `repeats` veces por eje (un PlaneMesh de 24 m con 6 = teselas de 4 m).
	material.uv1_scale = Vector3(repeats.x, repeats.y, 1.0)
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_materials[key] = material
	return material


## Pilar de roca modelado (tools/art/build_pilares.py): contorno irregular con cornisas
## donde el sombreado de roca pone el musgo. Mismos parámetros que pillar(); `variant`
## elige uno de los tres modelos. El modelo mide 1 m de radio arriba y 6 m de alto.
const ROCK_PILLARS := [
	preload("res://assets/nethergate/pilar_roca_a.glb"),
	preload("res://assets/nethergate/pilar_roca_b.glb"),
	preload("res://assets/nethergate/pilar_roca_c.glb"),
]

static func rock_pillar(parent: Node3D, at: Vector3, top: float, depth: float, radius: float, material: Material, variant := 0) -> MeshInstance3D:
	var key := "rock_pillar|%d" % (variant % ROCK_PILLARS.size())
	if not _meshes.has(key):
		var source: Node = ROCK_PILLARS[variant % ROCK_PILLARS.size()].instantiate()
		var found := source.find_children("*", "MeshInstance3D", true, false)
		_meshes[key] = (found[0] as MeshInstance3D).mesh
		source.free()
	var piece := mount(parent, _meshes[key], material, Vector3(at.x, top, at.z))
	piece.scale = Vector3(radius, depth / 6.0, radius)
	return piece
