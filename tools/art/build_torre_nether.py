"""Torre de carril de Nethergate (diseño propio a partir del video B del original).

En el video B (0:05), las torres de la base son un dado de piedra oscura con gemas del color
del equipo en las esquinas y, encima, un cristal oscuro tallado en rombo que brilla por las
aristas. Aquí:
- torre_nether_base.glb: dado biselado con zócalo, marco elevado arriba y cuatro gemas
  en las esquinas («Piedra», «Gema»).
- torre_nether_cristal.glb: rombo alargado de ocho caras sobre un vástago corto
  («Cristal»). Va aparte para que el juego lo oculte cuando cae la torre.
Origen en el suelo, centrado; el dado mide 1,8 m de lado. +Z arriba en Blender.

Uso: python3 build_torre_nether.py   (módulo bpy 5.3)
Salidas en game/assets/nethergate/. Sin recursos de terceros.
"""
import math
import os
from pathlib import Path

import bpy  # bpy primero: habilita bmesh y mathutils
import bmesh
from mathutils import Matrix, Vector

OUT = Path(os.environ.get("OUT_DIR", Path(__file__).resolve().parents[2] / "game/assets/nethergate"))
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene


def material(name):
    return bpy.data.materials.new(name)


def merge(bm, sub, mat):
    for f in sub.faces:
        f.material_index = mat
        f.smooth = False
    tmp = bpy.data.meshes.new("tmp")
    sub.to_mesh(tmp)
    sub.free()
    bm.from_mesh(tmp)
    bpy.data.meshes.remove(tmp)


def block(center, size, bevel):
    sub = bmesh.new()
    bmesh.ops.create_cube(sub, size=1.0)
    bmesh.ops.scale(sub, vec=size, verts=sub.verts)
    bmesh.ops.bevel(sub, geom=list(sub.edges), offset=bevel, segments=1, affect="EDGES")
    bmesh.ops.translate(sub, vec=Vector(center), verts=sub.verts)
    return sub


def gem(center, radius, height):
    sub = bmesh.new()
    top = sub.verts.new(Vector(center) + Vector((0, 0, height)))
    bottom = sub.verts.new(Vector(center) - Vector((0, 0, height * 0.6)))
    ring = [sub.verts.new(Vector(center) + Vector((math.cos(a) * radius, math.sin(a) * radius, 0))) for a in (k * math.tau / 6 for k in range(6))]
    for k in range(6):
        sub.faces.new((ring[k], ring[(k + 1) % 6], top))
        sub.faces.new((ring[(k + 1) % 6], ring[k], bottom))
    return sub


def finish(bm, name, mats):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name)
    for m in mats:
        me.materials.append(m)
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(name, me)
    scene.collection.objects.link(ob)
    print(name, sum(len(p.vertices) - 2 for p in me.polygons), "triángulos")
    return ob


def base():
    bm = bmesh.new()
    merge(bm, block((0, 0, 0.12), (2.1, 2.1, 0.24), 0.04), 0)  # zócalo
    merge(bm, block((0, 0, 0.8), (1.8, 1.8, 1.15), 0.08), 0)  # dado
    # Marco elevado arriba: cuatro listones que dejan un hueco en medio.
    for sx, sy, w, d in ((0, 0.8, 1.9, 0.3), (0, -0.8, 1.9, 0.3), (0.8, 0, 0.3, 1.3), (-0.8, 0, 0.3, 1.3)):
        merge(bm, block((sx, sy, 1.47), (w, d, 0.2), 0.03), 0)
    merge(bm, block((0, 0, 1.4), (1.3, 1.3, 0.08), 0.01), 0)  # fondo del hueco
    for sx in (-1, 1):
        for sy in (-1, 1):
            merge(bm, gem((sx * 0.8, sy * 0.8, 1.62), 0.12, 0.16), 1)
    return finish(bm, "TorreNetherBase", [material("Piedra"), material("Gema")])


def crystal():
    bm = bmesh.new()
    merge(bm, block((0, 0, 1.55), (0.22, 0.22, 0.3), 0.02), 0)  # vástago
    sub = bmesh.new()
    top = sub.verts.new((0, 0, 3.05))
    bottom = sub.verts.new((0, 0, 1.62))
    ring = [sub.verts.new((math.cos(a) * 0.42, math.sin(a) * 0.32, 2.15)) for a in (k * math.tau / 8 for k in range(8))]
    for k in range(8):
        sub.faces.new((ring[k], ring[(k + 1) % 8], top))
        sub.faces.new((ring[(k + 1) % 8], ring[k], bottom))
    bmesh.ops.rotate(sub, cent=Vector((0, 0, 2.2)), matrix=Matrix.Rotation(0.12, 3, "X"), verts=sub.verts)
    merge(bm, sub, 0)
    return finish(bm, "TorreNetherCristal", [material("Cristal")])


def export(ob, fname):
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(OUT / fname), export_format="GLB", use_selection=True, export_yup=True)


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    export(base(), "torre_nether_base.glb")
    export(crystal(), "torre_nether_cristal.glb")
