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

Related: [Fidelidad Nethergate](Fidelidad%20Nethergate.md) · [Equipo por defecto](Equipo%20por%20defecto.md) · [Registro de fallos y mejoras](Registro%20de%20fallos%20y%20mejoras.md)
