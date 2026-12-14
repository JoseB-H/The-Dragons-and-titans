"""Núcleo de la Caldera y de la Frontera de Ceniza (diseño propio).

El núcleo es lo que cada equipo defiende al final del carril. Antes era un cilindro de ocho
lados, un prisma, cuatro cajas y un toro. Ahora son dos modelos:
- nucleo_base.glb:
  - «Marco»: zócalo octogonal de dos gradas con borde biselado y cuatro garras curvas de metal
    oscuro que se abren desde las esquinas y se cierran sobre la gema;
  - «Runa»: dieciséis runas incrustadas en la grada alta del zócalo, que brillan con el color
    del equipo.
- nucleo_gema.glb, «Cristal»: gema tallada (bipirámide de ocho caras con cintura y facetas
  inclinadas). Es la pieza que se oculta y estalla al caer el núcleo.
Origen: el centro del núcleo (la gema queda a +0,15 m, como antes). +Z arriba en Blender.
Godot pone los materiales (siege_core.gd).

Uso: python3 build_nucleo.py   (módulo bpy 5.3)
Salida: game/assets/pg/modelos/nucleo_base.glb y nucleo_gema.glb. Sin recursos de terceros.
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


def material(name, rgb):
    mat = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    mat.use_nodes = True
    mat.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (*rgb, 1.0)
    return mat


def merge(bm, sub, index=0):
    for face in sub.faces:
        face.material_index = index
    tmp = bpy.data.meshes.new("tmp")
    sub.to_mesh(tmp)
    sub.free()
    bm.from_mesh(tmp)
    bpy.data.meshes.remove(tmp)


def prism(radius_bottom, radius_top, z0, z1, sides=8, turn=math.pi / 8):
    sub = bmesh.new()
    low = [sub.verts.new((math.cos(turn + k * math.tau / sides) * radius_bottom, math.sin(turn + k * math.tau / sides) * radius_bottom, z0)) for k in range(sides)]
    high = [sub.verts.new((math.cos(turn + k * math.tau / sides) * radius_top, math.sin(turn + k * math.tau / sides) * radius_top, z1)) for k in range(sides)]
    for k in range(sides):
        n = (k + 1) % sides
        sub.faces.new((low[k], low[n], high[n], high[k]))
    sub.faces.new(low[::-1])
    sub.faces.new(high)
    return sub


def claw(angle):
    """Garra: tubo de sección rómbica que se abre hacia fuera y se cierra sobre la gema
    (curva de Bézier en el plano radial), afilándose hasta la punta."""
    sub = bmesh.new()
    rows = []
    steps = 12
    start, bend, tip = Vector((1.2, -0.8)), Vector((1.65, 0.55)), Vector((0.42, 1.5))
    radial = Vector((math.cos(angle), math.sin(angle), 0))
    side = Vector((-math.sin(angle), math.cos(angle), 0))
    for s in range(steps + 1):
        t = s / steps
        reach, height = (1 - t) ** 2 * start + 2 * (1 - t) * t * bend + t ** 2 * tip
        centre = radial * reach + Vector((0, 0, height))
        width = 0.15 * (1.0 - t) ** 0.8 + 0.012
        depth = 0.19 * (1.0 - t) ** 0.8 + 0.012
        rows.append([sub.verts.new(centre + radial * depth), sub.verts.new(centre + side * width),
                     sub.verts.new(centre - radial * depth * 0.6), sub.verts.new(centre - side * width)])
    for a, b in zip(rows, rows[1:]):
        for k in range(4):
            sub.faces.new((a[k], a[(k + 1) % 4], b[(k + 1) % 4], b[k]))
    sub.faces.new(rows[0][::-1])
    sub.faces.new(rows[-1])
    return sub


def rune(angle, radius, z):
    """Runa incrustada en la cara de la grada alta: un trazo vertical y dos diagonales, finos
    y casi a ras de la piedra."""
    sub = bmesh.new()
    place = Matrix.Translation((math.cos(angle) * radius, math.sin(angle) * radius, z)) @ Matrix.Rotation(angle, 4, "Z")
    # En el espacio de la runa, X sale de la piedra e Y es tangente.
    strokes = [((0, 0, 0), (0.03, 0.025, 0.09), 0.0), ((0, 0.045, 0.03), (0.03, 0.02, 0.055), 0.75), ((0, -0.045, 0.03), (0.03, 0.02, 0.055), -0.75)]
    for at, half, lean in strokes:
        piece = bmesh.new()
        bmesh.ops.create_cube(piece, size=1.0)
        bmesh.ops.scale(piece, vec=Vector(half) * 2, verts=piece.verts)
        bmesh.ops.transform(piece, matrix=place @ Matrix.Translation(at) @ Matrix.Rotation(lean, 4, "X"), verts=piece.verts)
        tmp = bpy.data.meshes.new("tmp")
        piece.to_mesh(tmp)
        piece.free()
        sub.from_mesh(tmp)
        bpy.data.meshes.remove(tmp)
    return sub


def build_base():
    bm = bmesh.new()
    # Zócalo: grada baja ancha, bisel, grada alta y corona fina (antes, cilindro de 1,65 a 1,05 m).
    merge(bm, prism(1.75, 1.7, -1.45, -1.2))
    merge(bm, prism(1.7, 1.45, -1.2, -1.05))
    merge(bm, prism(1.3, 1.22, -1.05, -0.82))
    merge(bm, prism(1.1, 0.98, -0.82, -0.74))
    for k in range(4):
        merge(bm, claw(math.pi / 4 + k * math.pi / 2))
    # Anillo de runas incrustadas en las caras de la grada alta (una o dos por cara).
    for k in range(16):
        angle = k * math.tau / 16 + math.pi / 16
        # Radio de la cara del octógono en ese ángulo (apotema / cos del desvío).
        offset = (angle - math.pi / 8) % (math.pi / 4) - math.pi / 8
        apothem = 1.26 * math.cos(math.pi / 8)
        merge(bm, rune(angle, apothem / math.cos(offset), -0.94), 1)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return finish(bm, "NucleoBase", [material("Marco", (0.27, 0.23, 0.25)), material("Runa", (1.0, 0.6, 0.3))])


def build_gem():
    """Bipirámide de ocho caras con cintura: corona baja facetada y pabellón alto."""
    bm = bmesh.new()
    sides = 8
    waist = [bm.verts.new((math.cos(k * math.tau / sides) * 0.5, math.sin(k * math.tau / sides) * 0.5, 0.0)) for k in range(sides)]
    upper = [bm.verts.new((math.cos((k + 0.5) * math.tau / sides) * 0.36, math.sin((k + 0.5) * math.tau / sides) * 0.36, 0.55)) for k in range(sides)]
    top = bm.verts.new((0, 0, 1.15))
    bottom = bm.verts.new((0, 0, -0.85))
    for k in range(sides):
        n = (k + 1) % sides
        bm.faces.new((waist[k], waist[n], upper[k]))
        bm.faces.new((upper[k], waist[n], upper[n]))
        bm.faces.new((upper[k], upper[n], top))
        bm.faces.new((waist[n], waist[k], bottom))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return finish(bm, "NucleoGema", [material("Cristal", (1.0, 0.6, 0.3))])


def finish(bm, name, mats):
    me = bpy.data.meshes.new(name)
    for mat in mats:
        me.materials.append(mat)
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(name, me)
    scene.collection.objects.link(ob)
    print(name, sum(len(p.vertices) - 2 for p in me.polygons), "triángulos")
    return ob


def export(ob, filename):
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(OUT / filename), export_format="GLB", use_selection=True, export_yup=True)


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    export(build_base(), "nucleo_base.glb")
    export(build_gem(), "nucleo_gema.glb")
