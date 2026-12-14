extends RefCounted
## Mejoras de habilidad con los botones «+» y las teclas 1–5.
## Verificado (wiki «Getting Started»): las teclas numéricas 1–5 gastan un punto de mejora
## en la habilidad correspondiente. Correspondencia con la barra del HUD, como en la captura
## del usuario: 1 ataque principal (Q), 2 ataque secundario (W), 3 el dragón (retrato),
## 4 y 5 las dos habilidades del arma (E y R).
## Efectos y cifras: propios del proyecto, provisionales.

const KINDS: Array[String] = ["claws", "power", "scales", "weapon_e", "weapon_r"]
const NAMES := {
	"claws": "Ataque principal",
	"power": "Ataque secundario",
	"scales": "Dragón (vida)",
	"weapon_e": "Habilidad E del arma",
	"weapon_r": "Habilidad R del arma",
}
const POWER_DAMAGE := 8
const PULSE_DAMAGE := 6
const AURA_DPS := 3.0
const R_DAMAGE := 8


static func empty() -> Dictionary:
	var ranks := {}
	for kind in KINDS:
		ranks[kind] = 0
	return ranks


## Rangos en el orden de los cinco botones.
static func ranks_of(upgrades: Dictionary) -> Array:
	var ranks := []
	for kind in KINDS:
		ranks.append(int(upgrades.get(kind, 0)))
	return ranks


## Aplica las mejoras de W, E y R. Garras y escamas las aplica cada modo con sus cifras.
static func apply_ability(dragon: Node3D, kind: String) -> void:
	match kind:
		"power":
			dragon.power_weapon.damage += POWER_DAMAGE
		"weapon_e":
			var aura: Node = dragon.get_node_or_null("GuitarAura")
			if aura != null:
				aura.dps += AURA_DPS
			else:
				dragon.pulse_ability.damage += PULSE_DAMAGE
		"weapon_r":
			if dragon.get("weapon_r") != null:
				dragon.weapon_r.damage += R_DAMAGE
