---
title: Fidelidad MOBA
date: 2026-12-09
tags: [fidelidad, moba, arte]
aliases: [El Pacto]
---
# Fidelidad MOBA

PR #8 · rama `feat/fidelidad-moba` · base `feat/jinete-toca-guitarra` (apilado sobre el #7).

## Fuente

No hay fotogramas de una partida MOBA del original. Proving Grounds es el tutorial del MOBA y comparte sus piezas (obelisco, santuario, torres elementales, jaula y tesoro), así que se reutilizó el kit de [Fidelidad Proving Grounds](Fidelidad%20Proving%20Grounds.md). La distribución está verificada en la wiki; la escenografía concreta es provisional.

## Qué cambió

- `game/scripts/moba_landscape.gd`:
  - nubes, dos plazas de base, pasarelas por carril y medallones;
  - tesoros, fachadas y etiquetas en el suelo;
  - islas flotantes bajo los carriles;
  - base aliada de arenisca con agua; base rival de basalto con agua oscura y lava.
- `game/scripts/classic_moba.gd`:
  - aspectos `shrine` y `obelisk`;
  - rayos de enlace torre → estructura (`links`);
  - velos de energía (`_veil`);
  - cámara en perspectiva;
  - jaulas en x = ±45 (`CAGE_X`);
  - `_tower_skin()` → `elemental` y `_make_landscape()` → el escenario nuevo.
- `game/scenes/classic_moba.tscn`: aspectos de las jaulas y de las torres del carril central.

## Pendiente

- Material de referencia de una partida MOBA real para afinar colores y escenografía.
- Titán del Caos con modelo propio.

Related: [Fidelidad Proving Grounds](Fidelidad%20Proving%20Grounds.md) · [Registro de fallos y mejoras](Registro%20de%20fallos%20y%20mejoras.md)
