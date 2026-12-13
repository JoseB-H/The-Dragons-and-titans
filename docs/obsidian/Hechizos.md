---
title: Hechizos
date: 2026-12-10
tags: [hechizos, habilidades]
aliases: [Blink, Rejuvenate]
---
# Hechizos

PR #20 · rama `feat/hechizos` · base `feat/mejoras-capture` (apilado sobre el #19).

## Qué es verificado

Según el Códice del proyecto, sacado de la wiki, hay 13 hechizos (Snare, Minion Hunter, Recall, Elemental, Totem, Reveal, Rejuvenate, Iron Hide, Dragon Roar, Mana Strike, Immunity, Immobilize y Blink). Cada uno tiene coste de maná y recarga propios, y en la sala se eligen dos. En el original van en las teclas D y F.

## Qué es provisional

- **Blink** (D): salto de 8 m hacia el cursor; 12 s de recarga y 20 de maná.
- **Rejuvenate** (F): cura 40 de vida en 4 s; 20 s de recarga y 25 de maná.
- Solo con el esquema de controles original (en WASD la D mueve).

## Código

- `game/scripts/spell.gd`: `setup(kind)`, `try_cast(direction)`, `cooldown_remaining` y `is_healing()`.
- `game/scripts/dragon_controller.gd`: crea `SpellD` y `SpellF` con el esquema original y escucha D y F.
- `game/scripts/siege_hud.gd` y `hud_kit.gd`: iconos `blink` y `heal` en las ranuras D y F, con su recarga.
- Prueba `game/tests/test_hechizos.gd`, con 10 comprobaciones.

## Selector, Iron Hide e Immunity (PR #21)

- **Iron Hide:** −40 % de daño recibido durante 4 s; 18 s de recarga y 20 de maná.
- **Immunity:** quita el aturdimiento y protege de él 2,5 s, y se puede lanzar aturdido; 24 s de recarga y 25 de maná. Ambos provisionales.
- `combat_actor.gd` gana `damage_taken_multiplier` y `cleanse()`.
- En «Dragones y equipo», los desplegables D y F van en la fila de las armas y solo se ven con el esquema original. Su lógica está en `DragonRoster.select_spell()` y `selected_spells`.

## Recall y hechizos por defecto (PR #75)

- **Recall** (F por defecto, como en la captura del original): abre un portal y, tras 2 s, devuelve al jinete a su base; 30 s de recarga y 15 de maná. Provisional.
- La base es el punto de aparición del modo (`spawns`), la jaula aliada de Proving Grounds (`BASE`) o, si no hay ninguno, el lugar donde empezó (`spell.home_of()`).
- Por defecto: D = Rejuvenate (cura) y F = Recall (portal), en lugar de Blink y Rejuvenate.
- El esquema de controles original pasa a ser el predeterminado, así que los hechizos se ven desde el principio.

## Portal de Recall (PR #80)

- Mientras se canaliza, bajo el dragón se abre un portal morado: aro aditivo de 4,6 m, remolino de cuatro brazos que gira, chispas que suben y una columna de luz que se desvanece hacia arriba. Texturas generadas por código.
- **Una herida interrumpe el portal**, como ya pasa con la vuelta con T de Capture Points. Las curas no lo interrumpen. La recarga se gasta igualmente. Provisional.
- `spell.cancel_recall()`, `_open_portal()`, `_animate_portal()` y `_close_portal()`.
- `test_hechizos`: 31 comprobaciones.

## Efectos de los hechizos (PR #89)

- **Rejuvenate:** chispas verdes que suben alrededor del dragón durante los 4 s de cura.
- **Iron Hide** (acero) e **Immunity** (oro): chispas que giran pegadas al cuerpo mientras dura el efecto.
- **Blink:** una nube morada al salir y otra al llegar.
- Partículas aditivas propias (`spell._aura()`, `_puff()`), en el grupo `spell_fx`.
- `test_hechizos`: 36 comprobaciones.

## Pendiente

- Los otros 9 hechizos, cuando el usuario defina sus efectos.

Related: [Controles y HUD original](Controles%20y%20HUD%20original.md) · [Registro de fallos y mejoras](Registro%20de%20fallos%20y%20mejoras.md)
