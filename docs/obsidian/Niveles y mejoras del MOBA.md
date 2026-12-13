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

## Halvalas (ARAM) (PR #79)

- **Antes:** Halvalas no tenía niveles.
- **Ahora** sigue la misma regla verificada: 1 punto por nivel y nivel máximo 15.
- Como en ARAM el oro se deposita solo (wiki), no hay depósito en el tesoro. Cada esbirro abatido (10) o dragón abatido (25) da esa experiencia al aliado más cercano, a menos de 14 m (`aram._grant`, provisional).
- El jugador gasta con el árbol de cinco «+» o con las teclas 1 a 5; los bots gastan solos.
- En el HUD, la barra de oro muestra el banco del equipo hacia la balista (x/75).
- **Prueba:** `test_aram_niveles`, con 8 comprobaciones.

## Nethergate y código común (PR #83)

- La progresión por bajas cercanas pasa de `aram.gd` a `game/scripts/frontier_levels.gd`, que extiende `frontier.gd`. Ahora la usan Halvalas y Nethergate:
  - experiencia por esbirro (10) o dragón (25) abatido cerca;
  - puntos, `spend()`, árbol de mejoras y bots que gastan solos.
- El MOBA y Capture Points siguen con su progresión por depósito de oro.
- `frontier_hud.gd` muestra nivel, experiencia y rangos cuando el modo tiene `level_of()`. Halvalas solo añade la barra de la balista.
- **Prueba:** `test_nethergate_niveles`, con 6 comprobaciones.

## Subida de nivel (PR #85)

- Al subir de nivel, bajo el dragón se abre un anillo dorado con destellos (`game/scripts/level_up_fx.gd`). Funciona en el MOBA, Capture Points, Halvalas y Nethergate.
- Si es el jugador, la banda de anuncios dice «¡Has subido a nivel N!» y suena un arpegio propio (`nivel.wav`).
- Dibujo y sonido propios.
- **Prueba:** `test_subida_nivel`, con 5 comprobaciones.

## Pendiente

- Cifras originales de cada mejora (las actuales son provisionales).

Related: [Fidelidad MOBA](Fidelidad%20MOBA.md) · [Registro de fallos y mejoras](Registro%20de%20fallos%20y%20mejoras.md)
