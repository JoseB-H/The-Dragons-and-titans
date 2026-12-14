"""Santuario (Shrine) del MOBA y de Proving Grounds, diseño propio.

Referencias del proyecto (sin recursos del original): el santuario enemigo es «negro y rojo
con púas» (video A, ver docs/obsidian/Fidelidad MOBA.md) y el de Proving Grounds es de
obsidiana con un corazón de energía. Aquí:
- «Obsidiana»: zócalo heptagonal de dos alturas con moldura, siete cuernos curvos y
  estriados que salen del borde, se abren y se cierran sobre el corazón como garras, y una
  aguja retorcida encima.
- «Brasa»: vetas al rojo por la cara interior de cada cuerno, una grieta en anillo sobre el
  zócalo y la copa que sostiene el corazón.
- «Roca»: cuenco de piedra bajo el corazón.
El corazón brillante (lo que se apaga al caer) lo pone Godot (pg_props.gd, aspecto «shrine»).
Medidas en metros; origen en el suelo, en el centro; +Z arriba en Blender.

Uso: python3 build_santuario.py   (módulo bpy 5.3)
Salida: game/assets/pg/modelos/santuario.glb. Sin recursos de terceros.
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
rng = np.random.default_rng(714)
HORNS = 7
RIM = 1.45
HEART_Z = 2.0


def material(name, rgb):
    mat = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    mat.use_nodes = True
    mat.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (*rgb, 1.0)
    return mat


MATS = [material("Obsidiana", (0.08, 0.06, 0.06)), material("Brasa", (1.0, 0.25, 0.1)), material("Roca", (0.2, 0.13, 0.13))]
OBSIDIAN, EMBER, ROCK = 0, 1, 2


class Builder:
    def __init__(self):
        self.bm = bmesh.new()
        self.uv = self.bm.loops.layers.uv.new("UVMap")

    def revolve(self, profile, mat, seg=7, phase=0.0, smooth=False):
        rows = [[self.bm.verts.new((math.cos(a) * r, math.sin(a) * r, z))
                 for a in (phase + k * math.tau / seg for k in range(seg))] for r, z in profile]
        for a, b in zip(rows, rows[1:]):
            for s in range(seg):
                f = self.bm.faces.new((a[s], a[(s + 1) % seg], b[(s + 1) % seg], b[s]))
                f.material_index = mat
                f.smooth = smooth
        if profile[-1][0] > 0.001:
            cap = self.bm.faces.new(rows[-1][::-1] if profile[-1][1] > profile[0][1] else rows[-1])
            cap.material_index = mat
        return rows

    def tube(self, points, radii, mat, sides=8, flutes=0.0, twist=0.0):
        rows = []
        n = len(points)
        normal_prev = None
        for i, (p, r) in enumerate(zip(points, radii)):
            p = Vector(p)
            tangent = (Vector(points[min(i + 1, n - 1)]) - Vector(points[max(i - 1, 0)])).normalized()
            if normal_prev is None:
                normal_prev = tangent.cross(Vector((0, 0, 1)))
                if normal_prev.length < 0.1:
                    normal_prev = Vector((1, 0, 0))
            normal = (normal_prev - tangent * normal_prev.dot(tangent)).normalized()
            normal_prev = normal
            binormal = tangent.cross(normal).normalized()
            ring = []
            for k in range(sides):
                a = k * math.tau / sides + twist * i / max(n - 1, 1)
                rr = r * (1.0 + flutes * math.cos(a * 3))
                ring.append(self.bm.verts.new(p + (normal * math.cos(a) + binormal * math.sin(a)) * rr))
            rows.append(ring)
        for i, (a, b) in enumerate(zip(rows, rows[1:])):
            for s in range(sides):
                f = self.bm.faces.new((a[s], a[(s + 1) % sides], b[(s + 1) % sides], b[s]))
                f.material_index = mat
                f.smooth = True
                for loop, (u, v) in zip(f.loops, ((s / sides, i / (n - 1)), ((s + 1) / sides, i / (n - 1)),
                                                 ((s + 1) / sides, (i + 1) / (n - 1)), (s / sides, (i + 1) / (n - 1)))):
                    loop[self.uv].uv = (u, v)
        tip = self.bm.faces.new(rows[-1])
        tip.material_index = mat


def horn_path(angle, steps=16):
    """Cuerno: nace en el borde del zócalo, se abre hacia fuera, sube y se cierra sobre el
    corazón con la punta torcida, como una garra."""
    out = Vector((math.cos(angle), math.sin(angle), 0))
    side = Vector((-out.y, out.x, 0))
    pts = []
    for i in range(steps):
        t = i / (steps - 1)
        r = RIM + 0.75 * math.sin(t * math.pi * 0.85) - 1.55 * t ** 2.4
        z = 0.7 + 3.4 * t - 0.4 * t ** 3
        pts.append(out * r + side * (0.25 * t ** 2) + Vector((0, 0, z)))
    return pts


def build():
    b = Builder()
    # Zócalo heptagonal: dos alturas con moldura (perfil de abajo arriba).
    b.revolve([(2.05, 0.0), (2.1, 0.12), (1.95, 0.2), (1.95, 0.5), (1.72, 0.58), (1.6, 0.62),
               (1.6, 0.78), (1.45, 0.86), (0.0, 0.86)], OBSIDIAN)
    # Grieta al rojo en anillo sobre el zócalo (ligeramente por encima para no parpadear).
    b.revolve([(1.18, 0.865), (1.28, 0.875), (1.36, 0.865)], EMBER, seg=21, smooth=True)
    # Cuenco de piedra y copa al rojo bajo el corazón.
    b.revolve([(0.95, 0.86), (1.05, 1.05), (0.85, 1.25), (0.7, 1.32), (0.0, 1.2)], ROCK, seg=14, smooth=True)
    b.revolve([(0.62, 1.31), (0.55, 1.36), (0.0, 1.34)], EMBER, seg=14, smooth=True)
    for k in range(HORNS):
        a = (k + 0.5) * math.tau / HORNS
        pts = horn_path(a)
        n = len(pts)
        radii = [0.32 * (1 - i / (n - 1)) ** 0.75 + 0.02 for i in range(n)]
        b.tube(pts, radii, OBSIDIAN, sides=10, flutes=0.1)
        # Veta al rojo por la cara interior del cuerno.
        inner = []
        for i, p in enumerate(pts[1:11], start=1):
            radial = Vector((p.x, p.y, 0)).normalized()
            inner.append(p - radial * radii[i] * 0.9)
        b.tube(inner, [0.045 * (1 - i / 12) + 0.015 for i in range(len(inner))], EMBER, sides=5)
    # Aguja retorcida sobre el corazón.
    spire = [Vector((0.04 * math.sin(i), 0.04 * math.cos(i), 3.0 + 0.24 * i)) for i in range(14)]
    b.tube(spire, [0.42 * (1 - i / 13) ** 1.2 + 0.015 for i in range(14)], OBSIDIAN, sides=7, flutes=0.18, twist=2.4)
    # Siete costillas que bajan de la aguja hacia los cuernos (sostienen la corona).
    for k in range(HORNS):
        a = k * math.tau / HORNS
        out = Vector((math.cos(a), math.sin(a), 0))
        rib = [Vector((0, 0, 3.15)) + out * 0.25, Vector((0, 0, 3.05)) + out * 0.7, Vector((0, 0, 2.8)) + out * 1.0]
        b.tube(rib, [0.09, 0.06, 0.03], OBSIDIAN, sides=5)
    bmesh.ops.recalc_face_normals(b.bm, faces=b.bm.faces)
    me = bpy.data.meshes.new("Santuario")
    for mat in MATS:
        me.materials.append(mat)
    b.bm.to_mesh(me)
    b.bm.free()
    ob = bpy.data.objects.new("Santuario", me)
    scene.collection.objects.link(ob)
    print("Santuario:", sum(len(p.vertices) - 2 for p in me.polygons), "triángulos")
    return ob


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    ob = build()
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(OUT / "santuario.glb"), export_format="GLB",
                              use_selection=True, export_yup=True)
