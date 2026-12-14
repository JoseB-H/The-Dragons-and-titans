extends RefCounted
## Runas del jinete. Verificado (guía de runas de Steam y wiki «Rune»): una página tiene 30
## espacios y se activan 2 por nivel durante la partida (15 niveles); hay 15 tipos, con
## bonificaciones como daño, regeneración de vida o recargas, y aun al completo son
## débiles. Aquí hay cinco tipos y una página por defecto; efectos y cifras provisionales.

const SLOTS := 30
const PER_LEVEL := 2
const TYPES := {
	&"ataque": {"name": "Ataque", "color": Color("#e2683c")},
	&"vida": {"name": "Vida", "color": Color("#5fbf4a")},
	&"regeneracion": {"name": "Regeneración", "color": Color("#9be37a")},
	&"mana": {"name": "Maná", "color": Color("#4a8cff")},
	&"recarga": {"name": "Recarga", "color": Color("#d8c25a")},
}
## Página por defecto: alterna tipos para que cada nivel dé dos mejoras distintas.
const DEFAULT_PAGE: Array[StringName] = [
	&"ataque", &"vida", &"ataque", &"mana", &"vida", &"recarga",
	&"ataque", &"regeneracion", &"vida", &"ataque", &"mana", &"recarga",
	&"ataque", &"vida", &"regeneracion", &"ataque", &"vida", &"mana",
	&"recarga", &"ataque", &"vida", &"regeneracion", &"ataque", &"mana",
	&"vida", &"recarga", &"ataque", &"vida", &"regeneracion", &"mana",
]
const ATTACK := 1
const HEALTH := 3
const REGEN := 0.002
const MANA := 3.0
const COOLDOWN := 0.01


## Activa las runas que corresponden al nivel (2 por nivel) en un dragón del jugador.
static func on_level(dragon: Node, level: int) -> void:
	if dragon == null or not "runes_active" in dragon:
		return
	var target := mini(SLOTS, PER_LEVEL * level)
	while dragon.runes_active < target:
		apply(dragon, DEFAULT_PAGE[dragon.runes_active])
		dragon.runes_active += 1


static func apply(dragon: Node, kind: StringName) -> void:
	match kind:
		&"ataque":
			dragon.weapon.damage += ATTACK
		&"vida":
			dragon.max_health += HEALTH
			dragon.current_health = mini(dragon.max_health, dragon.current_health + HEALTH)
			dragon.health_changed.emit(dragon.current_health, dragon.max_health)
		&"regeneracion":
			dragon.rune_regen += REGEN
		&"mana":
			dragon.max_mana += MANA
		&"recarga":
			dragon.rune_cooldown += COOLDOWN
			for node in [dragon.weapon, dragon.power_weapon, dragon.pulse_ability, dragon.weapon_r]:
				if node != null:
					node.cooldown *= 1.0 - COOLDOWN


## Cuántas runas de cada tipo hay activas (para el HUD y las pruebas).
static func count(dragon: Node) -> Dictionary:
	var totals := {}
	if dragon == null or not "runes_active" in dragon:
		return totals
	for index in dragon.runes_active:
		var kind: StringName = DEFAULT_PAGE[index]
		totals[kind] = int(totals.get(kind, 0)) + 1
	return totals
