"""Torreta de tambor (Capture Points y plazas de Proving Grounds) (diseño propio).

Antes eran dos cilindros, una semiesfera de energía y un cilindro de metal. Ahora el tambor y
el remate son un modelo, `torreta.glb`. La cúpula de energía sigue siendo de Godot, porque es
un efecto (shader ENERGY con el color del equipo).
Materiales que Godot sustituye (pg_props.gd, turret_drum):
- «Piedra»: tambor de tres hiladas de sillares biselados y algo desiguales, con zócalo ancho.
- «Metal»: cornisa con ménsulas bajo el borde, aro que sujeta la cúpula y emisor central:
  vástago con tres aletas y punta.
Origen: el pie del tambor; la cornisa queda a 1,32 m y la cúpula empieza a 1,4 m, como antes.
+Z arriba en Blender.

Uso: python3 build_torreta.py   (módulo bpy 5.3)
Salida: game/assets/pg/modelos/torreta.glb. Sin recursos de terceros.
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
rng = np.random.default_rng(1305)


def material(name, rgb):
    mat = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    mat.use_nodes = True
    mat.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (*rgb, 1.0)
    return mat


def merge(bm, sub, index):
    for face in sub.faces:
        face.material_index = index
    tmp = bpy.data.meshes.new("tmp")
    sub.to_mesh(tmp)
    sub.free()
    bm.from_mesh(tmp)
    bpy.data.meshes.remove(tmp)


def ring_block(r_in, r_out, a0, a1, z0, z1, bevel=0.03):
    """Sillar curvo: sector de anillo entre dos ángulos, con bisel."""
    sub = bmesh.new()
    segs = 3
    rows = []
    for k in range(segs + 1):
        a = a0 + (a1 - a0) * k / segs
        c, s = math.cos(a), math.sin(a)
        rows.append([sub.verts.new((c * r_in, s * r_in, z0)), sub.verts.new((c * r_out, s * r_out, z0)),
                     sub.verts.new((c * r_out, s * r_out, z1)), sub.verts.new((c * r_in, s * r_in, z1))])
    for a, b in zip(rows, rows[1:]):
        for q in range(4):
            sub.faces.new((a[q], b[q], b[(q + 1) % 4], a[(q + 1) % 4]))
    sub.faces.new(rows[0])
    sub.faces.new(rows[-1][::-1])
    bmesh.ops.recalc_face_normals(sub, faces=sub.faces)
    bmesh.ops.bevel(sub, geom=list(sub.edges), offset=bevel, segments=1, affect="EDGES")
    return sub


def cylinder(radius_bottom, radius_top, z0, z1, sides=20):
    sub = bmesh.new()
    low = [sub.verts.new((math.cos(k * math.tau / sides) * radius_bottom, math.sin(k * math.tau / sides) * radius_bottom, z0)) for k in range(sides)]
    high = [sub.verts.new((math.cos(k * math.tau / sides) * radius_top, math.sin(k * math.tau / sides) * radius_top, z1)) for k in range(sides)]
    for k in range(sides):
        n = (k + 1) % sides
        sub.faces.new((low[k], low[n], high[n], high[k]))
    sub.faces.new(low[::-1])
    sub.faces.new(high)
    return sub


def box(size, transform, bevel=0.02):
    sub = bmesh.new()
    bmesh.ops.create_cube(sub, size=1.0)
    bmesh.ops.scale(sub, vec=Vector(size), verts=sub.verts)
    if bevel:
        bmesh.ops.bevel(sub, geom=list(sub.edges), offset=bevel, segments=1, affect="EDGES")
    bmesh.ops.transform(sub, matrix=transform, verts=sub.verts)
    return sub


def build():
    bm = bmesh.new()
    # Zócalo ancho y tres hiladas de sillares a matajunta (antes: cilindro de 1,15 a 1,0 m).
    merge(bm, cylinder(1.24, 1.2, 0.0, 0.16, 24), 0)
    courses = [(0.16, 0.56, 1.14, 1.1), (0.56, 0.94, 1.1, 1.06), (0.94, 1.26, 1.06, 1.02)]
    for row, (z0, z1, r0, r1) in enumerate(courses):
        count = 10
        shift = (row % 2) * math.pi / count
        for k in range(count):
            a0 = shift + k * math.tau / count + 0.012
            a1 = shift + (k + 1) * math.tau / count - 0.012
            out = (r0 + r1) / 2 + float(rng.normal(0, 0.012))
            merge(bm, ring_block(0.75, out, a0, a1, z0 + 0.008, z1 - 0.008), 0)
    # Cornisa con ménsulas y aro de la cúpula.
    merge(bm, cylinder(1.08, 1.16, 1.24, 1.32, 24), 1)
    merge(bm, cylinder(1.16, 1.12, 1.32, 1.41, 24), 1)
    for k in range(12):
        a = k * math.tau / 12
        place = Matrix.Translation((math.cos(a) * 1.06, math.sin(a) * 1.06, 1.16)) @ Matrix.Rotation(a, 4, "Z")
        merge(bm, box((0.14, 0.1, 0.16), place @ Matrix.Rotation(-0.35, 4, "Y"), 0.015), 1)
    # Emisor: vástago, collarín, tres aletas y punta (antes, un cilindro de 0,9 m).
    merge(bm, cylinder(0.26, 0.2, 1.38, 1.5, 12), 1)
    merge(bm, cylinder(0.12, 0.09, 1.5, 2.1, 10), 1)
    merge(bm, cylinder(0.17, 0.17, 1.78, 1.85, 12), 1)
    for k in range(3):
        a = k * math.tau / 3
        fin = bmesh.new()
        pts = [(0.08, 0, 1.52), (0.34, 0, 1.56), (0.1, 0, 2.0)]
        vs = []
        for x, y, z in pts:
            for side in (-0.02, 0.02):
                vs.append(fin.verts.new((x, side, z)))
        a0, a1, b0, b1, c0, c1 = vs
        fin.faces.new((a0, b0, c0))
        fin.faces.new((a1, c1, b1))
        fin.faces.new((a0, a1, b1, b0))
        fin.faces.new((b0, b1, c1, c0))
        fin.faces.new((c0, c1, a1, a0))
        bmesh.ops.transform(fin, matrix=Matrix.Rotation(a, 4, "Z"), verts=fin.verts)
        merge(bm, fin, 1)
    tip = bmesh.new()
    base = [tip.verts.new((math.cos(k * math.tau / 8) * 0.09, math.sin(k * math.tau / 8) * 0.09, 2.1)) for k in range(8)]
    top = tip.verts.new((0, 0, 2.36))
    for k in range(8):
        tip.faces.new((base[k], base[(k + 1) % 8], top))
    tip.faces.new(base[::-1])
    merge(bm, tip, 1)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new("Torreta")
    me.materials.append(material("Piedra", (0.64, 0.62, 0.51)))
    me.materials.append(material("Metal", (0.18, 0.17, 0.15)))
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new("Torreta", me)
    scene.collection.objects.link(ob)
    print("Torreta", sum(len(p.vertices) - 2 for p in me.polygons), "triángulos")
    return ob


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    ob = build()
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(OUT / "torreta.glb"), export_format="GLB", use_selection=True, export_yup=True)
