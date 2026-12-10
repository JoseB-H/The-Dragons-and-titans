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

## Pendiente

- Selector de hechizos en «Dragones y equipo».
- Los otros 11 hechizos, cuando el usuario defina sus efectos.

Related: [Controles y HUD original](Controles%20y%20HUD%20original.md) · [Registro de fallos y mejoras](Registro%20de%20fallos%20y%20mejoras.md)
