---
title: Fidelidad Nethergate
date: 2026-12-08
tags: [fidelidad, nethergate, arte]
---
# Fidelidad Nethergate

PR #4 · rama `feat/fidelidad-nethergate` · commit `d2f5db5` · base `feat/fidelidad-proving-grounds` (apilado sobre el #3).

## Qué cambió

- **Cañón** (`game/scripts/nether_landscape.gd`, reescrito con la misma interfaz: `points`, `lintels`, `show_rune`, `signs`): agua oscura a −24 m, bruma, paredes de 32 pilares con musgo y pilares sueltos lejos de las runas.
- **Pedestales:** pilar, tambor de piedra y disco de nudos tallados (`game/assets/pg/rune_disc.gdshader`). Brilla en verde en neutral (`#5f9c45`), y en azul o rojo al capturarse.
- **Mesetas de base** en x = ±41: losas, anillo de rocas, cristales azules, portal dorado (`portal.gdshader`), brasero y el dintel que cae al romperse la puerta.
- **Keep Gate:** muro de bloques redondeados con puerta, postes y runa (`skin = "keep_gate"` en `nethergate.tscn`).
- **Torres de cristal** en los carriles: `skin = "crystal"` mediante el método `_tower_skin()` de `frontier.gd`, que Nethergate sobrescribe. Frontera no cambia.
- **Cámara en perspectiva** (FOV 40).
- **Arreglo compartido:** `pg_props.apply_environment()` reutiliza el `WorldEnvironment` de `arena.tscn`. Ver [Registro de fallos y mejoras](Registro%20de%20fallos%20y%20mejoras.md).

## Pendiente

- Agua con reflejos.
- Titán del Nether con modelo propio.

Related: [Fidelidad Proving Grounds](Fidelidad%20Proving%20Grounds.md) · [Controles y HUD original](Controles%20y%20HUD%20original.md)
