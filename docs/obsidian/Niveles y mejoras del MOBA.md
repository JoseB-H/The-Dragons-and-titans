---
title: Niveles y mejoras del MOBA
date: 2026-12-10
tags: [moba, progresion]
---
# Niveles y mejoras del MOBA

PR #18 · rama `feat/mejoras-moba` · base `qa/resistencia` (apilado sobre el #17).

## Regla

Según la guía de runas del original (verificado), cada subida de nivel da 1 punto de mejora y el nivel máximo en partida es 15. Antes, el MOBA contaba la experiencia sin tope y sin puntos.

## Implementación (`game/scripts/classic_moba.gd`)

- `level_of()` usa `XP_PER_LEVEL` = 30 (provisional) y `MAX_LEVEL` = 15.
- Al depositar en el tesoro, cada nivel ganado suma 1 punto en `points[dragon]`.
- `spend(dragon, kind)`:
  - `claws` suma `CLAW_DAMAGE` (4) al daño del disparo;
  - `scales` suma `SCALE_HEALTH` (20) a la vida máxima.
  - Los bots gastan solos.
- `_build_upgrades()` y `_refresh_upgrades()` montan el panel con «Tienes N puntos de mejora» y dos botones.
- `classic_hud.gd`: nivel con tope y barra de experiencia llena en 15.
- Prueba `game/tests/test_moba_mejoras.gd`, con 10 comprobaciones.

## Capture Points

En el PR #19 (`feat/mejoras-capture`), la misma regla se aplica en Capture Points. El panel pasó a `game/scripts/upgrade_panel.gd`, compartido por ambos modos. Prueba: `game/tests/test_capture_mejoras.gd`, con 6 comprobaciones.

## Cinco mejoras (PR #75)

Verificado en la wiki: los puntos se gastan en cualquiera de las cuatro habilidades o en la mejora del dragón, con las teclas 1 a 5. `spend()` acepta ahora `claws`, `power`, `scales`, `weapon_e` y `weapon_r` (`game/scripts/ability_upgrades.gd`). El panel es un árbol de cinco «+» sobre la barra. Detalle en [Controles y HUD original](Controles%20y%20HUD%20original.md).

## Pendiente

- Cifras originales de cada mejora (las actuales son provisionales).

Related: [Fidelidad MOBA](Fidelidad%20MOBA.md) · [Registro de fallos y mejoras](Registro%20de%20fallos%20y%20mejoras.md)
