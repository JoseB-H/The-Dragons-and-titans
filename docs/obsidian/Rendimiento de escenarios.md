---
title: Rendimiento de escenarios
date: 2026-12-09
tags: [rendimiento, render]
---
# Rendimiento de escenarios

PR #12 · rama `perf/optimizar-escenarios` · base `feat/titanes-jaula` (apilado sobre el #11).

## Problema

Los mapas recreados con el kit (`game/scripts/pg_props.gd`) creaban una malla y un material por pieza, proyectaban sombras desde la decoración bajo el plano de vuelo y usaban la sombra del sol con 4 divisiones. Resultado: el MOBA tenía 1 563 llamadas de dibujo y 640 000 primitivas por fotograma.

## Solución

- **Materiales compartidos:** `shader()` y `solid()`. Usa `shader(..., unique = true)` si vas a cambiar el material de una sola pieza.
- **Mallas compartidas:** `cylinder()`, `boulder()` y `pillar()`. **No modifiques una malla devuelta por `cylinder()`**: haz `duplicate()`.
- **Sombras:** `mount()` las desactiva por debajo de `SHADOW_FLOOR` (−2,5), y el sol las limita a 60 m con 2 divisiones.

## Medición

Con `tools/perf/medir_escena.gd`, el MOBA baja de 1 563 a 945 llamadas de dibujo (−40 %) y de 640 000 a 303 000 primitivas (−53 %). La tabla completa de los siete modos está en `docs/ESTADO.md`.

## Medición tras los modelos de diciembre (PR #109)

Medido con `medir_escena`, llvmpipe y 1280×720. Ya incluye los modelos de Blender de los PR #100 a #108 (santuario, obelisco, ballesta, núcleo, torretas y pociones), Ónix y las estelas de las alas.

| Modo | Llamadas de dibujo | Primitivas | Mallas | Proceso |
|---|---|---|---|---|
| MOBA | 1111 | 397 000 | 726 | 261 ms |
| ARAM (Halvalas) | 941 | 304 000 | 562 | 261 ms |
| Capture Points | 808 | 243 000 | 639 | 237 ms |

El MOBA tenía 1084 llamadas en #100. Ahora tiene 27 más (+2,5 %), sobre todo por las cintas de las estelas de los dragones en movimiento. No hace falta actuar.

## Pendiente

- FPS reales en Windows con GPU.
- Si hiciera falta más: `MultiMesh` para las ventanas de Halvalas y las rocas del cielo.

Related: [Fidelidad MOBA](Fidelidad%20MOBA.md) · [Registro de fallos y mejoras](Registro%20de%20fallos%20y%20mejoras.md)
