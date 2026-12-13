# Procedencia · titanes

`titan.glb` es un modelo original del proyecto: un gólem de piedra con grietas de runa, generado con código por `tools/art/build_titan.py` (Blender 5.3, `bpy`). Las texturas de roca y sus mapas de normales se pintan con `numpy`. No usa recursos de terceros ni del juego de referencia.

- Tiene 11 huesos (Hips, Chest, Head, ArmL/R, ForearmL/R, ThighL/R, ShinL/R) con piezas rígidas y los clips Idle, Walk y Attack.
- El material `Rune` se tiñe por equipo en `scripts/nether_effigy.gd`.
