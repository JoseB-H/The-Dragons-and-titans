class_name WeaponData
extends Resource
## Balance propio provisional; no mutar recursos del catálogo.
@export var id: StringName
@export var display_name: String
@export var damage_multiplier: float = 1.0
@export var cooldown_multiplier: float = 1.0
@export var tint: Color = Color(1, 0.65, 0.2)
@export var visual_scale: float = 1.0
## Habilidad de la tecla E que aporta el arma. Vacío: el pulso del dragón.
@export var ability: StringName = &""
## Segunda habilidad del arma (tecla R). En el original, E y R son las dos habilidades del
## arma (wiki «Getting Started»). Diseño propio, provisional:
##   &"llamarada" (Ascua): estallido de fuego con más daño;
##   &"sismo" (Martillo astral): estallido que aturde a los alcanzados;
##   &"acorde" (Guitarra): estallido dorado de mayor radio;
##   &"marea" (Tridente): ola ancha y más débil, la de mayor radio.
@export var r_ability: StringName = &"acorde"

func damage_for(dragon: Resource) -> int:
	return maxi(1, roundi(dragon.basic_damage * damage_multiplier))

func cooldown_for(dragon: Resource) -> float:
	return maxf(0.01, dragon.basic_cooldown * cooldown_multiplier)
