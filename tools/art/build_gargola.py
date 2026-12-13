"""Gárgola con cabeza de dragón del borde de la plaza de Proving Grounds (diseño propio a
partir del video A del original).

En el video A (6:40), del borde de la plaza salen cabezas de dragón de piedra oscura que
echan un chorro de bruma blanca hacia el vacío. Aquí, una gárgola tallada:
- ménsula que se empotra en el muro;
- cuello que se estrecha;
- cráneo alargado con cejas, cuencas y dos cuernos curvos hacia atrás;
- hocico con fosas y mandíbula inferior abierta (la boca es la salida del chorro).
Facetada a propósito, como piedra tallada. Material «Piedra» (Godot pone el suyo).
Mira hacia +X de Blender (+X de Godot); origen en la cara del muro, a la altura de la boca.
Mide unos 2,2 m de largo. +Z arriba en Blender.

Uso: python3 build_gargola.py   (módulo bpy 5.3)
Salida: game/assets/pg/modelos/gargola.glb. Sin recursos de terceros.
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
rng = np.random.default_rng(640)


def merge(bm, sub):
    tmp = bpy.data.meshes.new("tmp")
    sub.to_mesh(tmp)
    sub.free()
    bm.from_mesh(tmp)
    bpy.data.meshes.remove(tmp)


def loft(bm, sections, sides=8, close_start=True, close_end=True):
    """Sólido por secciones elípticas: (centro, radio_y, radio_z, giro)."""
    sub = bmesh.new()
    rows = []
    for center, ry, rz in sections:
        row = []
        for k in range(sides):
            a = k * math.tau / sides
            jitter = 1.0 + rng.normal(0, 0.03)
            row.append(sub.verts.new(Vector(center) + Vector((0, math.cos(a) * ry * jitter, math.sin(a) * rz * jitter))))
        rows.append(row)
    for a, b in zip(rows, rows[1:]):
        for s in range(sides):
            sub.faces.new((a[s], a[(s + 1) % sides], b[(s + 1) % sides], b[s]))
    if close_start:
        sub.faces.new(list(reversed(rows[0])))
    if close_end:
        sub.faces.new(rows[-1])
    merge(bm, sub)


def box(bm, center, size, rot=None):
    sub = bmesh.new()
    bmesh.ops.create_cube(sub, size=1.0)
    bmesh.ops.scale(sub, vec=size, verts=sub.verts)
    if rot is not None:
        bmesh.ops.rotate(sub, cent=Vector(), matrix=rot, verts=sub.verts)
    bmesh.ops.translate(sub, vec=Vector(center), verts=sub.verts)
    merge(bm, sub)


def horn(bm, root, direction, length, radius):
    pts = []
    d = Vector(direction).normalized()
    for i in range(7):
        t = i / 6
        # Se curva hacia atrás y abajo, como un cuerno de carnero abierto.
        p = Vector(root) + d * length * t + Vector((-0.35 * t * t * length, 0, -0.25 * t ** 2.5 * length))
        pts.append((p, radius * (1 - t) + 0.01))
    sub = bmesh.new()
    rows = []
    sides = 6
    for i, (p, r) in enumerate(pts):
        nxt = pts[min(i + 1, len(pts) - 1)][0] - pts[max(i - 1, 0)][0]
        nxt.normalize()
        side = nxt.cross(Vector((0, 0, 1)))
        if side.length < 0.1:
            side = Vector((0, 1, 0))
        side.normalize()
        up = side.cross(nxt).normalized()
        rows.append([sub.verts.new(p + (side * math.cos(a) + up * math.sin(a)) * r) for a in (k * math.tau / sides for k in range(sides))])
    for a, b in zip(rows, rows[1:]):
        for s in range(sides):
            sub.faces.new((a[s], a[(s + 1) % sides], b[(s + 1) % sides], b[s]))
    sub.faces.new(list(reversed(rows[0])))
    sub.faces.new(rows[-1])
    merge(bm, sub)


def build():
    bm = bmesh.new()
    # Ménsula empotrada en el muro, con moldura.
    box(bm, (-0.25, 0, -0.1), (0.7, 1.15, 1.0))
    box(bm, (0.12, 0, -0.55), (0.35, 1.0, 0.22))
    # Cuello: sale del muro y baja un poco hacia la cabeza.
    loft(bm, [((0.0, 0, 0.05), 0.42, 0.38), ((0.45, 0, 0.12), 0.36, 0.34), ((0.85, 0, 0.18), 0.32, 0.32)], sides=9, close_start=False)
    # Cráneo y hocico: secciones que se afinan hacia la nariz.
    loft(bm, [((0.85, 0, 0.2), 0.36, 0.34), ((1.15, 0, 0.26), 0.38, 0.32), ((1.45, 0, 0.22), 0.3, 0.24),
              ((1.8, 0, 0.16), 0.22, 0.17), ((2.1, 0, 0.12), 0.17, 0.13), ((2.2, 0, 0.1), 0.12, 0.08)], sides=9)
    # Mandíbula inferior abierta, separada del hocico (la boca).
    loft(bm, [((1.05, 0, -0.08), 0.28, 0.12), ((1.45, 0, -0.2), 0.22, 0.09), ((1.85, 0, -0.32), 0.15, 0.07),
              ((2.05, 0, -0.38), 0.1, 0.05)], sides=7)
    # Cejas sobre las cuencas y fosas nasales.
    for side in (-1, 1):
        box(bm, (1.22, side * 0.22, 0.52), (0.42, 0.16, 0.1), Matrix.Rotation(side * 0.35, 3, "Z") @ Matrix.Rotation(-0.25, 3, "Y"))
        box(bm, (1.32, side * 0.3, 0.36), (0.12, 0.06, 0.1))  # cuenca (saliente bajo la ceja)
        box(bm, (2.12, side * 0.08, 0.2), (0.07, 0.05, 0.05))
        # Dientes en la mandíbula superior.
        for k in range(3):
            x = 1.55 + k * 0.18
            box(bm, (x, side * (0.16 - k * 0.03), 0.02), (0.05, 0.04, 0.14))
        # Cuernos que salen de detrás de las cejas.
        horn(bm, (1.0, side * 0.26, 0.5), (-0.5, side * 0.35, 0.55), 0.9, 0.11)
        # Cresta de púas a lo largo del cuello.
    for k in range(4):
        box(bm, (0.2 + k * 0.22, 0, 0.45 + k * 0.03), (0.1, 0.06, 0.2), Matrix.Rotation(-0.5, 3, "Y"))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    for f in bm.faces:
        f.smooth = False
    me = bpy.data.meshes.new("Gargola")
    mat = bpy.data.materials.new("Piedra")
    me.materials.append(mat)
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new("Gargola", me)
    scene.collection.objects.link(ob)
    print("Gargola:", sum(len(p.vertices) - 2 for p in me.polygons), "triángulos")
    return ob


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    ob = build()
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(OUT / "gargola.glb"), export_format="GLB", use_selection=True, export_yup=True)
