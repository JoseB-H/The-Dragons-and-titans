"""Jaula del titán (Titan Cage), diseño propio a partir del video A del original.

En el video A (6:15), el titán aliado está encerrado en un anillo de grandes barrotes curvos,
como cuernos o costillas, que suben y se cierran hacia dentro, con rayos azules que
chisporrotean entre ellos. Aquí:
- «Piedra»: zócalo redondo con moldura y ocho dados donde nacen los barrotes.
- «Cuerno»: ocho barrotes curvos y estriados, que se afinan hasta la punta.
- «Rayo»: ocho arcos quebrados entre las bases de los barrotes y cuatro que suben por
  ellos. Su UV.y va de 0 a 1 a lo largo del arco (el sombreador de energía lo usa).
Godot pone los materiales (pg_props.gd, aspecto «cage_demon» / «cage_seraph»).
Medidas en metros; origen en el suelo, en el centro; +Z arriba en Blender.

Uso: python3 build_jaula.py   (módulo bpy 5.3)
Salida: game/assets/pg/modelos/jaula.glb. Sin recursos de terceros.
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
rng = np.random.default_rng(612)
BARS = 8
RADIUS = 2.35


def material(name, rgb):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    mat.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (*rgb, 1.0)
    return mat


MATS = [material("Piedra", (0.4, 0.38, 0.32)), material("Cuerno", (0.35, 0.16, 0.08)), material("Rayo", (0.5, 0.8, 1.0))]


class Builder:
    def __init__(self):
        self.bm = bmesh.new()
        self.uv = self.bm.loops.layers.uv.new("UVMap")

    def revolve(self, profile, mat, seg=48):
        rows = [[self.bm.verts.new((math.cos(a) * r, math.sin(a) * r, z)) for a in (k * math.tau / seg for k in range(seg))]
                for r, z in profile]
        for a, b in zip(rows, rows[1:]):
            for s in range(seg):
                f = self.bm.faces.new((a[s], a[(s + 1) % seg], b[(s + 1) % seg], b[s]))
                f.material_index = mat
                f.smooth = True
        cap = self.bm.faces.new(rows[-1][::-1] if profile[-1][1] > profile[0][1] else rows[-1])
        cap.material_index = mat

    def tube(self, points, radii, mat, sides=8, flutes=0.0):
        """Tubo por una polilínea; `flutes` marca estrías a lo largo (barrotes de cuerno)."""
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
                a = k * math.tau / sides
                rr = r * (1.0 + flutes * math.cos(a * 4))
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

    def block(self, center, size, yaw, mat):
        verts = []
        for dx, dy, dz in ((-1, -1, 0), (1, -1, 0), (1, 1, 0), (-1, 1, 0), (-1, -1, 1), (1, -1, 1), (1, 1, 1), (-1, 1, 1)):
            x, y = dx * size[0] / 2, dy * size[1] / 2
            ca, sa = math.cos(yaw), math.sin(yaw)
            verts.append(self.bm.verts.new((center[0] + x * ca - y * sa, center[1] + x * sa + y * ca, center[2] + dz * size[2])))
        for idx in ((0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)):
            f = self.bm.faces.new([verts[i] for i in idx])
            f.material_index = mat


def horn_path(angle):
    """Barrote: sale del zócalo hacia fuera, sube y se cierra hacia dentro, con la punta
    torcida hacia el centro (como una garra)."""
    out = Vector((math.cos(angle), math.sin(angle), 0))
    pts = []
    for i in range(14):
        t = i / 13
        r = RADIUS + 0.35 * math.sin(t * math.pi * 0.9) - 1.0 * t ** 2.2
        z = 0.55 + 4.6 * t - 0.5 * t ** 3
        twist = 0.18 * t ** 2  # se ladea un poco, como un cuerno
        side = Vector((-out.y, out.x, 0))
        pts.append(out * r + side * twist + Vector((0, 0, z)))
    return pts


def jagged(start, end, rng, steps=9, amp=0.16):
    pts = []
    for i in range(steps + 1):
        t = i / steps
        p = Vector(start).lerp(Vector(end), t)
        if 0 < i < steps:
            p += Vector(rng.normal(0, amp, 3)) * math.sin(t * math.pi)
        pts.append(p)
    return pts


def build():
    b = Builder()
    # Zócalo: disco con moldura (perfil de abajo arriba).
    b.revolve([(2.75, 0.0), (2.8, 0.18), (2.62, 0.24), (2.62, 0.5), (2.5, 0.58), (0.0, 0.58)], 0)
    for k in range(BARS):
        a = (k + 0.5) * math.tau / BARS
        b.block((math.cos(a) * RADIUS, math.sin(a) * RADIUS, 0.5), (0.7, 0.7, 0.32), a, 0)
        pts = horn_path(a)
        radii = [0.24 * (1 - i / 13) ** 0.7 + 0.02 for i in range(14)]
        b.tube(pts, radii, 1, sides=10, flutes=0.08)
    # Rayos: arcos entre bases vecinas y cuatro que suben por los barrotes.
    for k in range(BARS):
        a0 = (k + 0.5) * math.tau / BARS
        a1 = (k + 1.5) * math.tau / BARS
        start = Vector((math.cos(a0) * RADIUS, math.sin(a0) * RADIUS, 0.95))
        end = Vector((math.cos(a1) * RADIUS, math.sin(a1) * RADIUS, 0.95))
        mid = (start + end) / 2 * 0.86 + Vector((0, 0, 0.35))
        pts = jagged(start, mid, rng)[:-1] + jagged(mid, end, rng)
        b.tube(pts, [0.035] * len(pts), 2, sides=4)
    for k in range(0, BARS, 2):
        pts = horn_path((k + 0.5) * math.tau / BARS)
        inner = [p - Vector((p.x, p.y, 0)).normalized() * 0.3 for p in pts[2:11]]
        b.tube(jagged(inner[0], inner[-1], rng, steps=12, amp=0.12), [0.03] * 13, 2, sides=4)
    bmesh.ops.recalc_face_normals(b.bm, faces=b.bm.faces)
    me = bpy.data.meshes.new("Jaula")
    for mat in MATS:
        me.materials.append(mat)
    b.bm.to_mesh(me)
    b.bm.free()
    ob = bpy.data.objects.new("Jaula", me)
    scene.collection.objects.link(ob)
    print("Jaula:", sum(len(p.vertices) - 2 for p in me.polygons), "triángulos")
    return ob


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    ob = build()
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(OUT / "jaula.glb"), export_format="GLB",
                              use_selection=True, export_yup=True)
