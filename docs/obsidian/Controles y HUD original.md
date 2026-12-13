---
title: Controles y HUD original
date: 2026-12-08
tags: [fidelidad, controles, hud]
---
# Controles y HUD original

PR #5 · rama `feat/controles-hud-original` · commit `629421b` · base `feat/fidelidad-nethergate` (apilado sobre el #4).

## Controles

- El vuelo al cursor ya existía: clic derecho o Shift avanza y espacio retrocede (acciones `fly_to_cursor` y `fly_from_cursor`).
- El botón **Controles** del atlas alterna entre:
  - **WASD + ratón** (por defecto): WASD mueve y el ratón también.
  - **Original**: WASD no mueve; solo se vuela con el ratón, Shift y espacio.
- Se guarda en `user://ajustes.cfg` con `DragonRoster.set_control_scheme()` y `uses_original_controls()`. `dragon_controller.gd` lo lee al aparecer (`original_controls`).

## HUD

- **Kit** `game/scripts/hud_kit.gd`: orbes, ranuras con tecla y recarga, estandartes, escudo de nivel, barras con punta, cinta, marco tallado, gemas, placas y panel. Todo se dibuja con código; los polígonos pasan por `poly()`.
- **Base** `game/scripts/siege_hud.gd`: sirve a Asedio, Frontera, Nethergate, MOBA, Capture Points y ARAM. Cada modo sobrescribe:

  | Método | Para qué |
  |---|---|
  | `_mode_title` | Título en la cinta |
  | `_mode_objective` | Texto del panel de objetivo |
  | `_banner_title` / `_banner_actor` | Estandartes de arriba |
  | `_center_gems` | Gemas entre estandartes (runas, puntos) |
  | `_titan_bars` | Carga del titán |
  | `_allies` / `_team_counts` | Lista de aliados, bajas y muertes |
  | `_player_level` / `_player_xp_fraction` / `_player_score` | Bloque del jugador |
  | `_extra_lines` | Líneas extra del panel |
  | `_playing` / `_elapsed` | Estado de la partida y reloj |

- **Proving Grounds** usa `game/scripts/pg_hud.gd`, que hereda del base y añade el aviso de bolsa llena, el punto de mejora y el botón `upgrade`, que sigue existiendo porque lo usa la prueba.

## Decisiones provisionales

- La cinta muestra el modo en lugar de los menús «Help / Options / Score», que no existen en el proyecto.
- En Proving Grounds, la barra amarilla es la bolsa de oro.
- Las ranuras D y F solo aparecen con el esquema original. Desde el PR #20 llevan Blink y Rejuvenate (ver [Hechizos](Hechizos.md)).

## Pruebas

`game/tests/test_control_scheme.gd`, con 11 comprobaciones. Necesita ventana.

## Anuncios de partida (PR #67)

En el video B (2:00), al tomar un punto de captura cruza la pantalla, bajo los estandartes, una banda verde con «We have taken a capture point». Al invocar al titán sale otra con «Summoned a Nether Titan». Ahora `siege_hud.announce(texto, aliado)` dibuja esa banda:

- ocupa todo el ancho y se desvanece hacia los lados;
- lleva el texto centrado en la fuente del HUD y dura 3,5 s de partida, con fundidos.

Nethergate la usa al tomar un punto («Hemos tomado un punto de captura») y al invocar al titán («Hemos invocado un Titán del Nether»).

| Dato | Estado |
|---|---|
| Banda verde y texto aliado | **Verificado** (video B) |
| Texto y color rojo de los anuncios del rival | **Provisional** |
| Duración de 3,5 s | **Provisional** |

**Prueba:** `test_anuncios` (5 comprobaciones).

## Emblema de fin de partida (PR #69)

En el video A (11:10), al ganar aparece un gran emblema: placa azul con borde dorado y «Victory!», cresta con una gema, cuernos curvos y dos abanicos de cuchillas doradas. Ahora `hud_kit.outcome_emblem()` lo dibuja en vectores:

- placa de doce lados con degradado;
- borde dorado doble;
- cresta y gemas en rombo;
- cuatro cuchillas curvas por lado;
- cuernos;
- halo oscuro detrás.

En derrota, la placa es granate y el metal, bronce oscuro. Lo usan Proving Grounds (en su HUD) y Frontera y Nethergate (`outcome_emblem.gd`, un Label que conserva «VICTORIA»/«DERROTA» para la lógica y las pruebas).

| Dato | Estado |
|---|---|
| Forma y colores de la victoria | **Verificado** a ojo (video A) |
| Aspecto de la derrota | **Provisional**: no hay derrota en las fuentes |

**Prueba:** `test_emblema` (5 comprobaciones).

Related: [Fidelidad Nethergate](Fidelidad%20Nethergate.md) · [Equipo por defecto](Equipo%20por%20defecto.md) · [Registro de fallos y mejoras](Registro%20de%20fallos%20y%20mejoras.md)
