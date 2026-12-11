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

## Pilares de roca modelados (PR #39)

Las paredes del cañón, los pilares sueltos, la meseta y los pilares de los pedestales usan tres modelos de Blender (`tools/art/build_pilares.py`, `pg_props.rock_pillar()`). Tienen contorno irregular, cornisas horizontales y ensanche hacia el fondo. El sombreado de roca del kit pone el musgo en las cornisas, como las paredes con musgo del video B. Bajo la meseta y los pedestales va una roca casi sin relieve, para que no asome por el empedrado.

## Muros con runas (PR #45)

En el arco trasero de cada meseta (lejos de la boca hacia el centro) hay 7 tramos de muro de sillares oscuros, de 1,4 m de alto, con un glifo del color del equipo en la cara interior: un hexágono con una barra vertical. Así se recrean los «muros con runas» del interior de la base del video B. Quedan por debajo del plano de vuelo.

Related: [Fidelidad Proving Grounds](Fidelidad%20Proving%20Grounds.md) · [Controles y HUD original](Controles%20y%20HUD%20original.md)
