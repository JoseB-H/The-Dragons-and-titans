---
title: Fidelidad Proving Grounds
date: 2026-12-08
tags: [fidelidad, proving-grounds, arte]
---
# Fidelidad Proving Grounds

PR #3 · rama `feat/fidelidad-proving-grounds` · commit `942876c` · base `main`.

## Qué cambió

- **Paisaje** (`game/scripts/proving_landscape.gd`, sustituye a `frontier_landscape` en `proving_grounds.tscn`):
  - plaza de adoquín con agua, losas y fachadas de arenisca;
  - mar de nubes debajo;
  - 34 rocas flotantes;
  - isla del santuario y meseta de lava;
  - nombres de zona tendidos en el suelo con la fuente Cinzel.
- **Kit de piezas** (`game/scripts/pg_props.gd`): pilares, medallones, tesoro, torres de cúpula, titanes (demonio y serafín), aspectos de estructura, rayos de enlace y entorno.
- **Shaders procedurales** (`game/assets/pg/`): adoquín, piedra, agua, nubes, roca con desplazamiento, lava con costra, cúpula, pozo de oro y energía aditiva.
- **Estructuras con aspecto** (`skin` en `siege_core.gd` y `siege_tower.gd`):
  - obelisco dorado y santuario de obsidiana con cúpula de energía;
  - jaulas de rayos con titán dentro;
  - torres elementales con rayo hacia el santuario, que se apaga al caer.

  Con `skin` vacío, los demás modos no cambian.
- **Cámara en perspectiva** (FOV 40); la rueda cambia el FOV entre 30 y 56.
- **Referencia del original:** `docs/referencia/REFERENCIA_ORIGINAL.md`, con fuentes, reglas, colores medidos por zona, distribución del HUD y diferencias.

## Cómo verlo

Atlas → Proving Grounds. Las comparaciones con el original son privadas y no están en el repo.

## Pendiente

- Texturas pintadas a mano.
- Titanes con modelo propio (hoy son primitivas).

Fallos encontrados: ver [Registro de fallos y mejoras](Registro%20de%20fallos%20y%20mejoras.md).

Related: [Fidelidad Nethergate](Fidelidad%20Nethergate.md) · [Controles y HUD original](Controles%20y%20HUD%20original.md) · [Bitácora de validación](Bit%C3%A1cora%20de%20validaci%C3%B3n.md)
