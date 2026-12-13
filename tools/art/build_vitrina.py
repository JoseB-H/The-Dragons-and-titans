"""Estrado de la vitrina de dragones (diseño propio a partir del video A del original).

En el video A (2:00), el dragón elegido se muestra sobre un estrado de losas de piedra
rodeado de menhires con anillos de luz morada, en un bosque oscuro. Aquí:
- estrado.glb: plataforma redonda y baja de losas biseladas en anillos («Losa»), con un
  zócalo de roca («Roca») y cascotes sueltos alrededor.
- menhir.glb: piedra alta, facetada y algo inclinada («Roca»), de unos 3 m.
- pino.glb: silueta de conífera de tres pisos para el fondo («Copa», «Tronco»).
Origen en el suelo y en el centro de cada pieza. +Z arriba en Blender.

Uso: python3 build_vitrina.py   (módulo bpy 5.3)
Salidas en game/assets/menu/vitrina/. Sin recursos de terceros.
"""
import math
import os
from pathlib import Path

import bpy  # bpy primero: habilita bmesh y mathutils
import bmesh
import numpy as np
from mathutils import Matrix, Vector

OUT = Path(os.environ.get("OUT_DIR", Path(__file__).resolve().parents[2] / "game/assets/menu/vitrina"))
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
rng = np.random.default_rng(200)


def merge(bm, sub, mat, smooth=False):
    for f in sub.faces:
        f.material_index = mat
        f.smooth = smooth
    tmp = bpy.data.meshes.new("tmp")
    sub.to_mesh(tmp)
    sub.free()
    bm.from_mesh(tmp)
    bpy.data.meshes.remove(tmp)


def slab(center, size, yaw, bevel):
    sub = bmesh.new()
    bmesh.ops.create_cube(sub, size=1.0)
    for v in sub.verts:
        v.co.x *= size[0]
        v.co.y *= size[1]
        v.co.z *= size[2]
        v.co += Vector(rng.normal(0, 0.015, 3))
    bmesh.ops.bevel(sub, geom=list(sub.edges), offset=bevel, segments=1, affect="EDGES")
    bmesh.ops.rotate(sub, cent=Vector(), matrix=Matrix.Rotation(yaw, 3, "Z"), verts=sub.verts)
    bmesh.ops.translate(sub, vec=Vector(center), verts=sub.verts)
    return sub


def rock(center, radius, squash):
    sub = bmesh.new()
    bmesh.ops.create_icosphere(sub, subdivisions=1, radius=radius)
    for v in sub.verts:
        v.co = Vector((v.co.x, v.co.y, v.co.z * squash)) + Vector(rng.normal(0, radius * 0.15, 3))
    bmesh.ops.translate(sub, vec=Vector(center), verts=sub.verts)
    return sub


def finish(bm, name, mats):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name)
    for m in mats:
        # Reutiliza el material si ya existe: Blender renombraría el nuevo a «Roca.001».
        me.materials.append(bpy.data.materials.get(m) or bpy.data.materials.new(m))
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(name, me)
    scene.collection.objects.link(ob)
    print(name, sum(len(p.vertices) - 2 for p in me.polygons), "triángulos")
    return ob


def dais():
    bm = bmesh.new()
    # Zócalo de roca bajo las losas.
    base = bmesh.new()
    rows = []
    for r, z in ((2.7, -0.35), (2.75, -0.05), (2.55, 0.08)):
        rows.append([base.verts.new((math.cos(a) * r * rng.uniform(0.96, 1.04), math.sin(a) * r * rng.uniform(0.96, 1.04), z))
                     for a in (k * math.tau / 20 for k in range(20))])
    for a, b in zip(rows, rows[1:]):
        for s in range(20):
            base.faces.new((a[s], a[(s + 1) % 20], b[(s + 1) % 20], b[s]))
    hub = base.verts.new((0, 0, 0.08))
    for s in range(20):
        base.faces.new((rows[-1][s], rows[-1][(s + 1) % 20], hub))
    merge(bm, base, 1)
    # Losas: una central y anillos de losas trapeciales algo desordenadas.
    bm_center = slab((0, 0, 0.14), (0.75, 0.75, 0.14), rng.uniform(0, 1), 0.04)
    merge(bm, bm_center, 0)
    for ring, (radius, count) in enumerate(((0.95, 7), (1.65, 11), (2.3, 15))):
        for k in range(count):
            a = (k + 0.5 * (ring % 2)) * math.tau / count + rng.normal(0, 0.03)
            width = radius * math.tau / count * 0.86
            center = (math.cos(a) * radius, math.sin(a) * radius, 0.12 + rng.uniform(-0.02, 0.03))
            merge(bm, slab(center, (0.6, width, 0.13), a + rng.normal(0, 0.05), 0.035), 0)
    # Cascotes alrededor del borde.
    for k in range(14):
        a = rng.uniform(0, math.tau)
        r = rng.uniform(2.7, 3.3)
        merge(bm, rock((math.cos(a) * r, math.sin(a) * r, 0.0), rng.uniform(0.18, 0.4), 0.7), 1)
    return finish(bm, "Estrado", ["Losa", "Roca"])


def menhir():
    bm = bmesh.new()
    sub = bmesh.new()
    rows = []
    sides = 7
    for i, (z, r) in enumerate(((0.0, 0.62), (0.8, 0.58), (1.7, 0.52), (2.5, 0.45), (3.0, 0.32))):
        lean = Vector((0.08 * z, 0.02 * z, 0))
        rows.append([sub.verts.new(lean + Vector((math.cos(a) * r * rng.uniform(0.85, 1.15), math.sin(a) * r * 0.75 * rng.uniform(0.85, 1.15), z + rng.normal(0, 0.05))))
                     for a in (k * math.tau / sides + rng.normal(0, 0.1) for k in range(sides))])
    for a, b in zip(rows, rows[1:]):
        for s in range(sides):
            sub.faces.new((a[s], a[(s + 1) % sides], b[(s + 1) % sides], b[s]))
    top = sub.verts.new(Vector((0.26, 0.06, 3.25)))
    for s in range(sides):
        sub.faces.new((rows[-1][s], rows[-1][(s + 1) % sides], top))
    sub.faces.new(list(reversed(rows[0])))
    merge(bm, sub, 0)
    return finish(bm, "Menhir", ["Roca"])


def pine():
    bm = bmesh.new()
    trunk = bmesh.new()
    bmesh.ops.create_cone(trunk, cap_ends=True, segments=6, radius1=0.18, radius2=0.12, depth=1.2)
    bmesh.ops.translate(trunk, vec=Vector((0, 0, 0.6)), verts=trunk.verts)
    merge(bm, trunk, 1)
    for k, (z, r, h) in enumerate(((0.9, 1.4, 1.8), (2.0, 1.1, 1.6), (3.0, 0.75, 1.5))):
        cone = bmesh.new()
        bmesh.ops.create_cone(cone, cap_ends=True, segments=8, radius1=r, radius2=0.02, depth=h)
        for v in cone.verts:
            v.co += Vector(rng.normal(0, 0.05, 3))
        bmesh.ops.translate(cone, vec=Vector((0, 0, z + h / 2)), verts=cone.verts)
        merge(bm, cone, 0)
    return finish(bm, "Pino", ["Copa", "Tronco"])


def export(ob, fname):
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(OUT / fname), export_format="GLB", use_selection=True, export_yup=True)


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    export(dais(), "estrado.glb")
    export(menhir(), "menhir.glb")
    export(pine(), "pino.glb")
