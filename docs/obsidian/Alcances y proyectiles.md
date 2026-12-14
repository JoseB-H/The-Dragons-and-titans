---
title: Alcances y proyectiles
date: 2026-12-13
tags: [combate, alcance, torres]
aliases: [Alcances, Proyectiles buscadores]
---
# Alcances y proyectiles

PR #76 · rama `feat/alcances` · base `feat/controles-hud-v2` (apilado sobre el #75).

Pedido del usuario: cada ataque de dragón tiene alcance limitado y no cruza el mapa. Los pilares y guardias que disparan orbes alcanzan lo mismo que el dragón o más. Algunos dragones lanzan ataques que persiguen al objetivo: si el objetivo retrocede, el ataque lo sigue, y si no lo alcanza, desaparece.

## Qué es verificado

En la wiki (ver `docs/referencia/REFERENCIA_ORIGINAL.md`):

- Hay tres torres elementales:
  - **Cannon:** proyectil de largo alcance en línea recta.
  - **Fireball:** bolas de fuego que persiguen al enemigo.
  - **Lightning:** ataca a varios enemigos a la vez dentro de su alcance.
- El **Fear Swarm** [Q] de Nightmare persigue a los enemigos, pero vive poco: si se lanza en dirección contraria, puede no llegar.
- Quetzalcoatl y Skyburst destacan porque atacan desde más lejos que la mayoría de dragones.

## Qué es provisional (cifras del proyecto)

| Qué | Antes | Ahora |
|---|---|---|
| Ataque principal (Q) de Cobre y Jade | 57,9 m (28 m/s × 2 s) | 11 m |
| Ataque secundario (W) | 73,9 m | 13 m |
| Torres (`siege_tower.attack_range`) | 4,8 m; 7,5 m en el MOBA y Frontera | 13 m, lo mismo que el W del dragón |
| Disparo de los bots | 57,9 m | 11 m |
| Aliento de Jade | recto | buscador, 200 °/s |
| Torres de fuego de Proving Grounds | rectas | buscadoras, 150 °/s |

Jade toma el mecanismo verificado del Fear Swarm. Es un dragón propio del proyecto, no del original.

## Código

- `weapon.gd`:
  - `max_range()` y `set_range(m)`: el alcance se traduce en vida del proyectil.
  - `homing_turn`: giro en grados por segundo; 0 = recto.
  - `_seek()`: elige al hostil más cercano dentro del alcance y de un cono de 70°.
- `projectile.gd`:
  - `homing_target` y `homing_turn`;
  - `_steer()` gira la dirección hacia el objetivo cada tick, y la estela gira con ella;
  - al acabarse la vida, el proyectil desaparece aunque no haya alcanzado a nadie.
- `dragon_profile.gd`:
  - `basic_range`, `power_range` y `basic_homing_turn`;
  - valores en `data/dragons/cobre.tres` y `jade.tres`.
- `siege_tower.gd`:
  - `attack_range` = 13 m y `seeking`;
  - antes de disparar ajusta el alcance del proyectil al de la torre: +1 m, o +3 m si persigue.
- `frontier.gd`: `TOWER_RANGE`.
- `enemy_controller.gd`: los bots usan `BOT_RANGE` = 11 m, y Jade persigue.

## Pruebas

Nueva `test_alcances`, con 12 comprobaciones:

- alcances de Cobre y Jade;
- un disparo recto desaparece al agotar su alcance;
- un buscador alcanza al rival que el recto falla;
- si el rival huye, el buscador lo sigue y desaparece sin alcanzarlo;
- elección de objetivo en el cono;
- torres y bots del MOBA.

`test_dragon_profiles` y `test_t04_window` comprueban ahora el alcance en lugar de los 2 s de vida. `test_siege_arena` detiene la torre aliada mientras mide que los impactos caducan.

## Aviso de alcance de las torres (PR #95)

- Cuando el dragón del jugador se acerca a una torre enemiga (hasta 1,35 veces su alcance), aparece en el suelo un anillo rojo aditivo con el radio exacto de esa torre (`reach()`, que incluye los 2 m extra del cañón). Es tenue al acercarse y se aviva y late dentro del alcance.
- Las torres aliadas, caídas o inactivas no lo muestran.
- Es un diseño propio, como ayuda para ver la regla «las torres alcanzan lo mismo que el dragón o más». No es un dato del original.
- `siege_tower._process()` y `_build_range_ring()`.
- **Prueba:** `test_anillo_alcance`, con 5 comprobaciones.

## Pendiente

- Hecho en el PR #77: torres Lightning de varios objetivos y un tipo de torre por carril en el MOBA (ver [Fidelidad MOBA](Fidelidad%20MOBA.md)).
- Alcances originales: la wiki da velocidades (100 unidades/s de vuelo, 300 del Fireball de Hellfire) pero no el alcance de cada aliento.

Related: [Controles y HUD original](Controles%20y%20HUD%20original.md) · [Fidelidad Proving Grounds](Fidelidad%20Proving%20Grounds.md) · [Fidelidad MOBA](Fidelidad%20MOBA.md) · [Registro de fallos y mejoras](Registro%20de%20fallos%20y%20mejoras.md)
