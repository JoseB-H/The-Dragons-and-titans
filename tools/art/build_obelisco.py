"""Corona de losas del obelisco de Proving Grounds (diseño propio a partir del video A).

En el video A (7:25), el obelisco es un haz de cristales amarillos encerrado por grandes
losas de piedra oscura, gruesas y angulosas, que se abren hacia fuera como los pétalos de
una flor. Aquí: seis losas facetadas, de alturas distintas, con el canto mellado y algo
torcidas, apoyadas en un anillo de piedra. Material «Losa» (Godot pone su roca).
Origen en la base del anillo; unos 4,6 m de alto. +Z arriba en Blender.

Uso: python3 build_obelisco.py   (módulo bpy 5.3)
Salida: game/assets/pg/modelos/obelisco_losas.glb. Sin recursos de terceros.
"""
import math
import os
from pathlib import Path

import bpy  # bpy primero: habilita bmesh y mathutils
import bmesh
import numpy as np
from mathutils import Matrix, Vector

OUT = Path(os.environ.get("OUT_DIR", Path(__file__).resolve().parents[2] / "game/assets/pg/modelos"))
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
rng = np.random.default_rng(725)
SLABS = 6


def merge(bm, sub):
    tmp = bpy.data.meshes.new("tmp")
    sub.to_mesh(tmp)
    sub.free()
    bm.from_mesh(tmp)
    bpy.data.meshes.remove(tmp)


def slab(height, width, thick):
    """Losa: prisma de cinco lados (punta arriba) con el canto mellado."""
    sub = bmesh.new()
    outline = [(-width / 2, 0), (width / 2, 0), (width / 2 * 0.8, height * 0.72), (width * rng.uniform(-0.1, 0.15), height),
               (-width / 2 * 0.85, height * 0.6)]
    # Mellas: puntos extra en los cantos con un poco de ruido.
    pts = []
    for i, a in enumerate(outline):
        b = outline[(i + 1) % len(outline)]
        for t in (0.0, 0.33, 0.66):
            x = a[0] + (b[0] - a[0]) * t
            z = a[1] + (b[1] - a[1]) * t
            if t > 0:
                x += rng.normal(0, 0.06)
                z += rng.normal(0, 0.08)
            pts.append((x, z))
    front = [sub.verts.new((x, -thick / 2 * rng.uniform(0.85, 1.1), z)) for x, z in pts]
    back = [sub.verts.new((x, thick / 2 * rng.uniform(0.85, 1.1), z)) for x, z in pts]
    sub.faces.new(front)
    sub.faces.new(list(reversed(back)))
    n = len(pts)
    for i in range(n):
        sub.faces.new((front[(i + 1) % n], front[i], back[i], back[(i + 1) % n]))
    bmesh.ops.triangulate(sub, faces=sub.faces)
    return sub


def build():
    bm = bmesh.new()
    # Anillo de piedra donde se apoyan las losas.
    ring = bmesh.new()
    rows = []
    for r, z in ((1.25, 0.0), (1.35, 0.25), (1.2, 0.5), (0.9, 0.5)):
        rows.append([ring.verts.new((math.cos(a) * r, math.sin(a) * r, z)) for a in (k * math.tau / 24 for k in range(24))])
    for a, b in zip(rows, rows[1:]):
        for s in range(24):
            ring.faces.new((a[s], a[(s + 1) % 24], b[(s + 1) % 24], b[s]))
    merge(bm, ring)
    for k in range(SLABS):
        angle = k * math.tau / SLABS + rng.normal(0, 0.1)
        height = rng.uniform(3.2, 4.6)
        sub = slab(height, rng.uniform(1.0, 1.4), rng.uniform(0.32, 0.45))
        # Se abre hacia fuera y se tuerce un poco, como un pétalo.
        lean = rng.uniform(0.28, 0.45)
        twist = rng.normal(0, 0.15)
        m = Matrix.Rotation(angle + math.pi / 2, 3, "Z") @ Matrix.Rotation(twist, 3, "Z") @ Matrix.Rotation(lean, 3, "X")
        bmesh.ops.rotate(sub, cent=Vector(), matrix=m, verts=sub.verts)
        bmesh.ops.translate(sub, vec=Vector((math.cos(angle) * 1.05, math.sin(angle) * 1.05, 0.3)), verts=sub.verts)
        merge(bm, sub)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    for f in bm.faces:
        f.smooth = False
    me = bpy.data.meshes.new("ObeliscoLosas")
    me.materials.append(bpy.data.materials.new("Losa"))
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new("ObeliscoLosas", me)
    scene.collection.objects.link(ob)
    print("ObeliscoLosas:", sum(len(p.vertices) - 2 for p in me.polygons), "triángulos")
    return ob


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    ob = build()
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(OUT / "obelisco_losas.glb"), export_format="GLB", use_selection=True, export_yup=True)
