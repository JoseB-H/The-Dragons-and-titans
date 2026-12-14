class_name DragonData
extends Resource
## Identidad y balance provisional del prototipo, no del juego original.
## Recursos de solo lectura durante la partida: las recargas viven en cada actor.

@export var id: StringName
@export var display_name: String
@export_multiline var description: String
@export var max_health: int
@export var movement_speed: float
@export var basic_damage: int
@export var basic_cooldown: float
@export var basic_projectile_speed: float
@export var basic_projectile_lifetime: float
@export var basic_spawn_distance: float
@export var power_damage: int
@export var power_cooldown: float
@export var power_projectile_speed: float
@export var power_projectile_lifetime: float
@export var power_spawn_distance: float
@export var pulse_damage: int
@export var pulse_radius: float
@export var pulse_cooldown: float
@export var pulse_effect_duration: float
@export var body_color: Color
@export var accent_color: Color
@export var wing_color: Color
## Alcance de los ataques en metros (0 = usar la vida del proyectil tal cual). El usuario
## confirma que en el original cada ataque tiene alcance limitado; cifras provisionales.
@export var basic_range := 0.0
@export var power_range := 0.0
## Aliento buscador: grados por segundo que gira hacia el objetivo (0 = recto).
@export var basic_homing_turn := 0.0
## Color del aliento (ataque principal). En el original el ataque principal es del dragón
## y las habilidades E y R son del arma (wiki «Getting Started»); por eso el color del
## proyectil sale del dragón y no del arma. Blanco = usar el color del arma.
@export var breath_color := Color.WHITE
## Ataque secundario (W) propio del dragón: &"explosion" (daño de área) o &"enredo" (aturde).
@export var power_kind: StringName = &""
@export var power_splash_radius := 3.0
@export var power_stun_seconds := 1.2
