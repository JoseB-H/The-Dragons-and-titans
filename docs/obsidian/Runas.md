---
title: Runas
date: 2026-12-13
tags: [runas, progresion, hud]
aliases: [Página de runas]
---
# Runas

PR #93 · rama `feat/runas` · base `feat/regeneracion-vida` (PR #92).

## Qué es verificado

- La página de runas tiene **30 espacios**, y se activan **2 por nivel** durante la partida, hasta el nivel 15 (guía de runas de Steam; ver `docs/referencia/REFERENCIA_ORIGINAL.md`).
- La wiki («Rune») describe 15 tipos con bonificaciones como daño, regeneración de vida o recargas, cada uno con 3 grados. También avisa de que, aun al completo, las runas son débiles.

## Qué es provisional

Hay cinco tipos y una página por defecto (`game/scripts/runes.gd`, `DEFAULT_PAGE`), que alterna tipos para que cada nivel dé dos bonificaciones distintas:

| Tipo | Efecto por runa | En la página |
|---|---|---|
| Ataque | +1 de daño del aliento | 9 |
| Vida | +3 de vida máxima | 8 |
| Regeneración | +0,2 % de la vida base por segundo | 4 |
| Maná | +3 de maná máximo | 5 |
| Recarga | −1 % de recarga de Q, W, E y R | 4 |

## Cómo funciona

- **Cuándo se activan:**
  - En los modos con niveles (MOBA, Capture Points, Halvalas y Nethergate), el dragón del jugador empieza con 2 runas activas.
  - Cada nivel ganado activa 2 más (`runes.on_level()`, junto al efecto de subida de nivel).
  - En el tutorial y en los modos sin niveles no hay runas.
- **HUD:** bajo la barra de experiencia se lee «Runas N/30», con un rombo del color de cada tipo por runa activa, en filas de 10.
- **Pendiente:** elegir la página en «Dragones y equipo», los otros 10 tipos y los grados.

## Pruebas

`test_runas`, con 10 comprobaciones:

- 30 espacios y 2 por nivel;
- sin runas en el tutorial;
- 2 runas a nivel 1 y 6 a nivel 3;
- los efectos se aplican;
- las runas no se activan dos veces y nunca pasan de 30;
- la página usa los cinco tipos;
- el depósito que sube de nivel activa las runas nuevas.

Related: [Niveles y mejoras del MOBA](Niveles%20y%20mejoras%20del%20MOBA.md) · [Controles y HUD original](Controles%20y%20HUD%20original.md)
