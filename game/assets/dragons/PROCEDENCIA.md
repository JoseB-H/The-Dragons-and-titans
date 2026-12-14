# Procedencia · dragones

- **Dragones v3** (diciembre de 2026): `cobre.glb`, `jade.glb` y `sentinela.glb` son modelos originales generados con código por `tools/art/build_dragon_v3.py` (Blender 5.3, `bpy`): `SPECIES=cobre|jade|sentinela`.
  - Esqueleto de 27 huesos: cuello y cola en cadena; ala con húmero, antebrazo, dedo guía y tres dedos de membrana.
  - Clips Flight, Attack, Hit y Death horneados fotograma a fotograma a 30 fps.
  - Texturas pintadas con `numpy`: escamas de 1024 px, membrana con manchas y sus mapas de normales.
- **Versiones anteriores:** Cobre v2 (`tools/art/build_cobre_v2.py`) y la primera versión de Jade y Sentinela (`tools/art/build_dragons.py`). Se conservan como historia.

Ningún modelo usa recursos del juego de referencia ni de terceros.

- **Sentinela con montura** (PR #102): `sentinela.glb` se regenera con la misma montura y correas que Cobre y Jade (`RIDER` incluye a `sentinela` en `build_dragon_v3.py`). Se añade la textura `sentinela_sentinela_v3_saddle.png`, extraída por Godot del GLB.

- **Ónix** (PR #105): `onix.glb` es otro modelo original del mismo generador (`SPECIES=onix`), con paleta negro violácea, corona de hueso y maza en la cola. Godot extrae sus texturas `onix_onix_v3_*.png` del GLB.

- **Tifón** (PR #110): `tifon.glb` es un modelo original generado por `tools/art/build_serpiente.py` (Blender 5.3, `bpy`): dragón serpiente con cuernos de ciervo, bigotes, melena y montura. Godot extrae sus texturas `tifon_tifon_*.png` del GLB.

- **Carpa** (PR #114): `carpa.glb` es un modelo original generado por `tools/art/build_koi.py` (Blender 5.3, `bpy`): dragón koi con aletas, bigotes, cuernos cortos, manchas pintadas por código y montura. Godot extrae sus texturas `carpa_carpa_*.png` del GLB.
