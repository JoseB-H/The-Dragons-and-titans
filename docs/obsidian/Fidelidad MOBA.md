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

## Escudo de la jaula (PR #28)

Sigue la regla de la wiki: cada obelisco quita 25 de golpe y cada santuario desgasta 1,5 por segundo, sobre un escudo de 100 (cifras provisionales). El estandarte muestra el escudo mientras existe. Código en `classic_moba.gd` (`cage_shield`, `_on_structure_down`, `shrines_down`); prueba `test_moba_escudo`.

## Torres en otros modos (PR #38)

Asedio de la Caldera y Frontera de Ceniza usan ya la torre de obsidiana con cristal del color del equipo (`skin = "elemental"`), en lugar del cono con esfera del prototipo.

## Bases modeladas (PR #46)

Las bases del MOBA y de Capture Points usan los modelos de `tools/art/build_base_pg.py`:

- **Aliada:** fachada de arenisca y torres con cúpula verde nervada, como el tutorial.
- **Rival:** fachada de basalto con ventanas al rojo y torres de basalto con corona de púas, por el santuario enemigo «negro y rojo con púas» del video A.

## Pendiente

- Material de referencia de una partida MOBA real para afinar colores y escenografía.
- Titán del Caos con modelo propio.

Related: [Fidelidad Proving Grounds](Fidelidad%20Proving%20Grounds.md) · [Registro de fallos y mejoras](Registro%20de%20fallos%20y%20mejoras.md)
