"""Frasco de poción del ARAM (diseño propio).

En el ARAM, los jugadores que caen sueltan pociones de salud (verde) o de maná (azul). Antes
eran una esfera, dos cilindros y una caja. Aquí es un modelo, `pocion.glb`, con cuatro
materiales que Godot sustituye (pg_props.gd, potion_flask):
- «Vidrio»: frasco redondo torneado, con cuello estrecho y labio vuelto.
- «Liquido»: el líquido, de superficie plana, que llena dos tercios del frasco.
- «Corcho»: tapón algo cónico que asoma del cuello.
- «Cordel»: dos vueltas de cordel atadas bajo el labio, con un lazo colgando.
Origen: la base del frasco; mide 1,1 m de alto, como el de primitivas. +Z arriba en Blender.

Uso: python3 build_pocion.py   (módulo bpy 5.3)
Salida: game/assets/pg/modelos/pocion.glb. Sin recursos de terceros.
"""
import math
import os
from pathlib import Path

import bpy  # bpy primero: habilita bmesh y mathutils
import bmesh
from mathutils import Matrix, Vector

OUT = Path(os.environ.get("OUT_DIR", Path(__file__).resolve().parents[2] / "game/assets/pg/modelos"))
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
SIDES = 20

# Perfil del frasco (radio, altura), de la base al labio.
GLASS = [(0.0, 0.0), (0.2, 0.0), (0.3, 0.04), (0.36, 0.14), (0.38, 0.3), (0.36, 0.46), (0.3, 0.58),
         (0.18, 0.66), (0.1, 0.72), (0.09, 0.84), (0.09, 0.92), (0.13, 0.95), (0.13, 0.99), (0.08, 1.0)]
# Líquido: el mismo perfil un poco hacia dentro, cortado en 0,46 m con una tapa plana.
LIQUID = [(0.0, 0.03), (0.18, 0.03), (0.27, 0.07), (0.33, 0.16), (0.35, 0.3), (0.335, 0.46), (0.0, 0.46)]
CORK = [(0.0, 0.88), (0.07, 0.88), (0.08, 1.0), (0.1, 1.1), (0.085, 1.14), (0.0, 1.15)]


def material(name, rgb):
    mat = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    mat.use_nodes = True
    mat.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (*rgb, 1.0)
    return mat


def lathe(profile, sides=SIDES, index=0):
    """Gira el perfil (radio, altura) alrededor de Z; los puntos de radio 0 cierran el sólido."""
    sub = bmesh.new()
    rings = []
    for radius, height in profile:
        if radius == 0.0:
            rings.append([sub.verts.new((0, 0, height))])
        else:
            rings.append([sub.verts.new((math.cos(k * math.tau / sides) * radius, math.sin(k * math.tau / sides) * radius, height))
                          for k in range(sides)])
    for a, b in zip(rings, rings[1:]):
        for k in range(sides):
            n = (k + 1) % sides
            if len(a) == 1:
                sub.faces.new((a[0], b[n], b[k]))
            elif len(b) == 1:
                sub.faces.new((a[k], a[n], b[0]))
            else:
                sub.faces.new((a[k], a[n], b[n], b[k]))
    for face in sub.faces:
        face.material_index = index
        face.smooth = True
    return sub


def torus(major, minor, height, index, segments=18, ring=6, tilt=0.0):
    sub = bmesh.new()
    rows = []
    for i in range(segments):
        u = i * math.tau / segments
        row = []
        for j in range(ring):
            v = j * math.tau / ring
            r = major + math.cos(v) * minor
            row.append(sub.verts.new((math.cos(u) * r, math.sin(u) * r, math.sin(v) * minor)))
        rows.append(row)
    for i in range(segments):
        for j in range(ring):
            a, b = rows[i], rows[(i + 1) % segments]
            sub.faces.new((a[j], b[j], b[(j + 1) % ring], a[(j + 1) % ring]))
    bmesh.ops.transform(sub, matrix=Matrix.Translation((0, 0, height)) @ Matrix.Rotation(tilt, 4, "X"), verts=sub.verts)
    for face in sub.faces:
        face.material_index = index
        face.smooth = True
    return sub


def tail(start, end, radius, index):
    """Cabo de cordel colgante: tubo de 5 lados entre dos puntos con una leve curva."""
    sub = bmesh.new()
    rows = []
    steps = 4
    for s in range(steps + 1):
        t = s / steps
        p = start.lerp(end, t) + Vector((0.025 * math.sin(t * math.pi), 0, 0))
        rows.append([sub.verts.new(p + Vector((math.cos(k * math.tau / 5) * radius, math.sin(k * math.tau / 5) * radius, 0))) for k in range(5)])
    for a, b in zip(rows, rows[1:]):
        for k in range(5):
            sub.faces.new((a[k], a[(k + 1) % 5], b[(k + 1) % 5], b[k]))
    for face in sub.faces:
        face.material_index = index
        face.smooth = True
    return sub


def merge(bm, sub):
    tmp = bpy.data.meshes.new("tmp")
    sub.to_mesh(tmp)
    sub.free()
    bm.from_mesh(tmp)
    bpy.data.meshes.remove(tmp)


def build():
    bm = bmesh.new()
    merge(bm, lathe(GLASS, index=0))
    merge(bm, lathe(LIQUID, index=1))
    merge(bm, lathe(CORK, sides=12, index=2))
    merge(bm, torus(0.1, 0.018, 0.8, 3, tilt=0.06))
    merge(bm, torus(0.1, 0.018, 0.85, 3, tilt=-0.05))
    knot = Vector((0.11, 0, 0.82))
    merge(bm, tail(knot, Vector((0.16, -0.02, 0.64)), 0.014, 3))
    merge(bm, tail(knot, Vector((0.14, 0.04, 0.68)), 0.014, 3))
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new("Pocion")
    for name, rgb in (("Vidrio", (0.85, 0.95, 1.0)), ("Liquido", (0.4, 0.9, 0.5)), ("Corcho", (0.54, 0.42, 0.26)), ("Cordel", (0.78, 0.7, 0.52))):
        me.materials.append(material(name, rgb))
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new("Pocion", me)
    scene.collection.objects.link(ob)
    print("Pocion", sum(len(p.vertices) - 2 for p in me.polygons), "triángulos")
    return ob


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    ob = build()
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(OUT / "pocion.glb"), export_format="GLB", use_selection=True, export_yup=True)
