---
title: Titán con modelo propio
date: 2026-12-09
tags: [modelos, titanes]
aliases: [Titán del Nether, Titán del Caos]
---
# Titán con modelo propio

PR #10 · rama `feat/titan-modelo` · base `feat/fidelidad-capture-aram` (apilado sobre el #9).

## Qué cambió

- `game/assets/titans/titan.glb`, generado por `tools/art/build_titan.py`: gólem de piedra con grietas de runa, 11 huesos con piezas rígidas y los clips Idle, Walk y Attack.
- `game/scripts/nether_effigy.gd` reescrito:
  - `sculpt(side)` carga el modelo y tiñe el material `Rune` (cian aliado, rojo rival);
  - `play(clip)` reproduce la animación;
  - Attack vuelve después a Walk.
- Usos: `nether_titan.gd` (camina y golpea la puerta), el Titán del Caos de `classic_moba.gd` (camina) y el titán liberado en `nethergate.gd` (golpea al emerger).
- Prueba `game/tests/test_titan.gd`, con 11 comprobaciones.

## Notas

- **Provisional:** no hay referencia del aspecto de estos titanes en el original.
- Antes de este cambio, `nether_titan.gd` movía a mano los brazos de la efigie (`arms`); ese campo ya no existe.
- Titanes de las jaulas: hechos en el PR #11 (`feat/titanes-jaula`). `pg_props.titan()` usa `titan_demon.glb` y `titan_seraph.glb`, con runas teñidas, Idle en bucle y la mirada hacia el campo rival.

- Galería 3D: desde el PR #24, la fila «Titanes» muestra los tres modelos con sus clips (Caminar, Golpe y Reposo).

Related: [Equipo por defecto](Equipo%20por%20defecto.md) · [Fidelidad Nethergate](Fidelidad%20Nethergate.md) · [Fidelidad MOBA](Fidelidad%20MOBA.md)
