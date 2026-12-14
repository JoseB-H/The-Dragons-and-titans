"""Peñascos flotantes de Proving Grounds (diseño propio a partir del video A del original).

En el video A (8:30), los peñascos que flotan entre las nubes son rocas oscuras y
angulosas, con la cara de arriba casi plana y la de abajo afilada hacia una punta, como
islas arrancadas del suelo. Aquí, tres variantes facetadas:
- cara superior irregular y algo abombada;
- cuerpo en anillos que se estrechan hacia abajo, con los vértices movidos al azar;
- punta inferior descentrada y, en dos variantes, una segunda punta más corta.
Radio 1 m arriba y unos 2,4 m de alto, con el origen en el centro de la cara superior;
Godot los escala. Sin materiales: el juego pone su roca. +Z arriba en Blender.

Uso: python3 build_rocas_flotantes.py   (módulo bpy 5.3)
Salidas: game/assets/pg/modelos/roca_flotante_a.glb, _b.glb y _c.glb. Sin recursos de terceros.
"""
import math
import os
from pathlib import Path

import bpy  # bpy primero: habilita bmesh y mathutils
import bmesh
import numpy as np
from mathutils import Vector

OUT = Path(os.environ.get("OUT_DIR", Path(__file__).resolve().parents[2] / "game/assets/pg/modelos"))
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
SIDES = 16


def spire(bm, rng, top_center, top_radius, rings, tip_depth, lean):
    """Cuerpo afilado: anillos de radio decreciente y una punta, unidos a la fila de arriba."""
    rows = []
    for k, (depth, scale) in enumerate(rings):
        center = top_center + Vector((lean.x * depth, lean.y * depth, -depth))
        row = []
        for s in range(SIDES):
            a = s * math.tau / SIDES + rng.normal(0, 0.08)
            r = top_radius * scale * rng.uniform(0.82, 1.12)
            row.append(bm.verts.new(center + Vector((math.cos(a) * r, math.sin(a) * r, rng.normal(0, 0.06)))))
        rows.append(row)
    tip = bm.verts.new(top_center + Vector((lean.x * tip_depth, lean.y * tip_depth, -tip_depth)))
    return rows, tip


def build(tag, seed):
    rng = np.random.default_rng(seed)
    bm = bmesh.new()
    # Cara superior: centro algo más alto y un borde irregular.
    top = bm.verts.new((0, 0, 0.12))
    edge = []
    for s in range(SIDES):
        a = s * math.tau / SIDES + rng.normal(0, 0.08)
        r = rng.uniform(0.85, 1.08)
        edge.append(bm.verts.new((math.cos(a) * r, math.sin(a) * r, rng.normal(0, 0.05))))
    for s in range(SIDES):
        bm.faces.new((top, edge[s], edge[(s + 1) % SIDES]))
    lean = Vector((rng.normal(0, 0.12), rng.normal(0, 0.12), 0))
    rings = [(0.15, 1.03), (0.4, 0.95), (0.7, 0.84), (1.0, 0.7), (1.3, 0.55), (1.6, 0.4), (1.9, 0.26), (2.15, 0.14)]
    rows, tip = spire(bm, rng, Vector((0, 0, 0)), 1.0, rings, rng.uniform(2.3, 2.6), lean)
    rows = [edge] + rows
    for a, b in zip(rows, rows[1:]):
        for s in range(SIDES):
            bm.faces.new((a[s], b[s], b[(s + 1) % SIDES], a[(s + 1) % SIDES]))
    for s in range(SIDES):
        bm.faces.new((rows[-1][s], tip, rows[-1][(s + 1) % SIDES]))
    # Segunda punta, más corta, que cuelga de un costado (variantes b y c).
    if tag != "a":
        a0 = rng.uniform(0, math.tau)
        side = Vector((math.cos(a0), math.sin(a0), 0)) * 0.55
        sub_rings = [(0.5, 0.38), (0.95, 0.24), (1.3, 0.12)]
        sub_rows, sub_tip = spire(bm, rng, side + Vector((0, 0, -0.35)), 1.0, sub_rings, 1.65, side * 0.3)
        for a, b in zip(sub_rows, sub_rows[1:]):
            for s in range(SIDES):
                bm.faces.new((a[s], b[s], b[(s + 1) % SIDES], a[(s + 1) % SIDES]))
        for s in range(SIDES):
            bm.faces.new((sub_rows[-1][s], sub_tip, sub_rows[-1][(s + 1) % SIDES]))
        cap = bm.faces.new(list(reversed(sub_rows[0])))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    for f in bm.faces:
        f.smooth = False
    me = bpy.data.meshes.new(f"RocaFlotante{tag}")
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(f"RocaFlotante{tag}", me)
    scene.collection.objects.link(ob)
    print(f"RocaFlotante{tag}:", sum(len(p.vertices) - 2 for p in me.polygons), "triángulos")
    return ob


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    for tag, seed in (("a", 801), ("b", 802), ("c", 803)):
        ob = build(tag, seed)
        bpy.ops.object.select_all(action="DESELECT")
        ob.select_set(True)
        bpy.ops.export_scene.gltf(filepath=str(OUT / f"roca_flotante_{tag}.glb"), export_format="GLB",
                                  use_selection=True, export_yup=True, export_materials="NONE")
