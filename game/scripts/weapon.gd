extends Node3D
## Arma sin entrada: jugador e IA solicitan el mismo ataque direccional.
## Debe ser hija directa de un CombatActor; Arena asigna projectile_parent.

signal fired()

const PROJECTILE_SCENE := preload("res://scenes/projectile.tscn")
const PROJECTILE_SCRIPT := preload("res://scripts/projectile.gd")

@export var projectile_scene: PackedScene = PROJECTILE_SCENE
@export_range(1, 10000, 1, "or_greater") var damage: int = 20
@export_range(0.0, 1000.0, 0.1, "or_greater") var projectile_speed: float = 28.0
@export_range(0.0, 30.0, 0.01, "or_greater") var projectile_lifetime: float = 2.0
@export_range(0.0, 30.0, 0.01, "or_greater") var cooldown: float = 0.4
@export_range(0.0, 10.0, 0.1, "or_greater") var spawn_distance: float = 1.9
## Efecto de sonido al disparar (assets/audio); vacío = silencio (torres).
@export var sound: StringName = &"disparo"

var luminous_trail := false
var projectile_tint: Color = Color.WHITE
var projectile_scale: float = 1.0
## Giro máximo del proyectil buscador en grados por segundo; 0 = vuela recto.
var homing_turn := 0.0
## Efectos del ataque secundario propio del dragón (ver projectile.gd).
var splash_radius := 0.0
var stun_seconds := 0.0
var chain_count := 0
var lifesteal := 0.0
var pierce := false
## Proyectiles laterales a cada lado (W de Carpa) y su ángulo y parte del daño.
var spread := 0
const SPREAD_ANGLE := 0.26
const SPREAD_SHARE := 0.6
## Cono de búsqueda (grados a cada lado del disparo) para elegir objetivo al disparar.
var homing_cone := 70.0

var cooldown_remaining: float = 0.0
var projectile_parent: Node3D


func _physics_process(delta: float) -> void:
	cooldown_remaining = maxf(cooldown_remaining - delta, 0.0)


func try_fire(direction: Vector3) -> bool:
	if not is_inside_tree() or is_queued_for_deletion():
		return false
	var actor := get_parent() as CharacterBody3D
	if actor == null or not actor.has_method("can_act") or not actor.can_act() or (actor.has_method("is_stunned") and actor.is_stunned()):
		return false
	if not is_instance_valid(projectile_parent) or not projectile_parent.is_inside_tree() or projectile_parent.is_queued_for_deletion():
		return false
	var flat_direction := Vector3(direction.x, 0.0, direction.z)
	if flat_direction.is_zero_approx() or cooldown_remaining > 0.0:
		return false
	if projectile_scene == null or not projectile_scene.can_instantiate():
		return false
	flat_direction = flat_direction.normalized()
	if not _launch(actor, flat_direction, damage):
		return false
	# W de Carpa: abanico de proyectiles laterales, cada uno con el 60 % del daño.
	for k in range(1, spread + 1):
		for side in [-1.0, 1.0]:
			_launch(actor, flat_direction.rotated(Vector3.UP, side * SPREAD_ANGLE * k), ceili(damage * SPREAD_SHARE))
	cooldown_remaining = maxf(cooldown, 0.0)
	fired.emit()
	if sound != &"":
		preload("res://scripts/sfx.gd").play_at(actor, sound, -6.0 if sound == &"disparo" else -3.0)
	return true


## Crea y lanza un proyectil en `flat_direction` con `shot_damage`.
func _launch(actor: CharacterBody3D, flat_direction: Vector3, shot_damage: int) -> bool:
	var projectile := projectile_scene.instantiate()
	if not projectile is PROJECTILE_SCRIPT:
		projectile.free()
		return false
	projectile.luminous_trail = luminous_trail
	projectile.visual_tint = projectile_tint
	projectile.visual_scale = projectile_scale
	projectile.direction = flat_direction
	projectile.damage = shot_damage
	projectile.speed = projectile_speed
	projectile.lifetime = projectile_lifetime
	projectile.splash_radius = splash_radius
	projectile.stun_seconds = stun_seconds
	projectile.chain_count = chain_count
	projectile.lifesteal = lifesteal
	projectile.pierce = pierce
	projectile.bubble = spread > 0
	projectile.lifesteal_source = actor
	if homing_turn > 0.0:
		projectile.homing_turn = homing_turn
		projectile.homing_target = _seek(actor, flat_direction)
	projectile.source_faction = actor.faction
	projectile.source_rid = actor.get_rid()
	projectile.launch_origin = actor.global_position
	projectile_parent.add_child(projectile)
	projectile.global_position = actor.global_position + flat_direction * spawn_distance
	projectile.reset_physics_interpolation()
	return true


## Alcance del disparo: hasta donde llega el proyectil antes de desaparecer (m).
func max_range() -> float:
	return spawn_distance + projectile_speed * projectile_lifetime


## Ajusta la vida del proyectil para que alcance `meters` desde el actor.
func set_range(meters: float) -> void:
	projectile_lifetime = maxf(meters - spawn_distance, 0.1) / maxf(projectile_speed, 0.01)


## Hostil más cercano dentro del alcance y del cono del disparo (para proyectiles buscadores).
func _seek(actor: Node3D, aim: Vector3) -> Node3D:
	var best: Node3D
	var best_distance := max_range() * 1.15
	var cone := cos(deg_to_rad(homing_cone))
	for node in get_tree().get_nodes_in_group("combat_actors"):
		var other := node as Node3D
		if other == null or other == actor or not other.is_inside_tree() or not other.is_alive() or other.faction == actor.faction:
			continue
		if not other.visible:
			continue
		var offset := other.global_position - actor.global_position
		offset.y = 0.0
		var distance := offset.length()
		if distance < 0.01 or distance > best_distance or offset.normalized().dot(aim) < cone:
			continue
		best = other
		best_distance = distance
	return best
