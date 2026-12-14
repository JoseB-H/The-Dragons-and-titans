"""Balista de Halvalas y su saeta, diseño propio.

En Halvalas (ARAM), cada base tiene una ballesta gigante que dispara cuando el equipo junta
oro (wiki «Getting Started», verificado). Antes era una caja, dos cilindros y un listón.
Aquí, con el frente hacia −X de Godot (por donde sale la saeta):
- balista.glb:
  - «Piedra»: zócalo octogonal ataludado con moldura.
  - «Madera»: plataforma giratoria, dos montantes en A, culata larga con canal, arco
    recurvado de dos brazos y torno trasero con dos ruedas de cuatro radios.
  - «Hierro»: aro de la plataforma, abrazaderas de la culata, puntas del arco y ejes.
  - «Cuerda»: la cuerda tensa, de las puntas del arco al disparador.
- saeta.glb: astil de madera, punta de hierro en hoja con collar y tres plumas
  («Madera», «Hierro», «Pluma»; Godot tiñe la pluma del color del equipo). Mira a +X.
Medidas en metros; +Z arriba en Blender (export_yup: Godot Y = Blender Z, Godot Z = −Blender Y).

Uso: python3 build_balista.py   (módulo bpy 5.3)
Salida: game/assets/pg/modelos/balista.glb y saeta.glb. Sin recursos de terceros.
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


class Builder:
    def __init__(self, names):
        self.bm = bmesh.new()
        self.uv = self.bm.loops.layers.uv.new("UVMap")
        self.names = names

    def mat(self, name):
        return self.names.index(name)

    def merge(self, sub, mat):
        for f in sub.faces:
            f.material_index = mat
        tmp = bpy.data.meshes.new("tmp")
        sub.to_mesh(tmp)
        sub.free()
        self.bm.from_mesh(tmp)
        bpy.data.meshes.remove(tmp)

    def box(self, center, size, mat, rot=Matrix.Identity(4), bevel=0.03):
        sub = bmesh.new()
        bmesh.ops.create_cube(sub, size=1.0)
        bmesh.ops.scale(sub, vec=Vector(size), verts=sub.verts)
        if bevel > 0:
            bmesh.ops.bevel(sub, geom=list(sub.edges), offset=bevel, segments=1, affect="EDGES")
        bmesh.ops.transform(sub, matrix=Matrix.Translation(Vector(center)) @ rot, verts=sub.verts)
        self.merge(sub, self.mat(mat))

    def revolve(self, profile, mat, seg=8, center=(0, 0, 0), axis_rot=Matrix.Identity(4)):
        sub = bmesh.new()
        rows = [[sub.verts.new((math.cos(a) * r, math.sin(a) * r, z)) for a in (k * math.tau / seg + math.pi / seg for k in range(seg))]
                for r, z in profile]
        for a, b in zip(rows, rows[1:]):
            for s in range(seg):
                sub.faces.new((a[s], a[(s + 1) % seg], b[(s + 1) % seg], b[s]))
        if profile[0][0] > 0.001:
            sub.faces.new(rows[0][::-1])
        if profile[-1][0] > 0.001:
            sub.faces.new(rows[-1])
        bmesh.ops.transform(sub, matrix=Matrix.Translation(Vector(center)) @ axis_rot, verts=sub.verts)
        self.merge(sub, self.mat(mat))

    def tube(self, points, radii, mat, sides=8):
        sub = bmesh.new()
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
            rows.append([sub.verts.new(p + (normal * math.cos(k * math.tau / sides) + binormal * math.sin(k * math.tau / sides)) * r)
                         for k in range(sides)])
        for a, b in zip(rows, rows[1:]):
            for s in range(sides):
                f = sub.faces.new((a[s], a[(s + 1) % sides], b[(s + 1) % sides], b[s]))
                f.smooth = True
        sub.faces.new(rows[0][::-1])
        sub.faces.new(rows[-1])
        self.merge(sub, self.mat(mat))

    def finish(self, name):
        bmesh.ops.recalc_face_normals(self.bm, faces=self.bm.faces)
        me = bpy.data.meshes.new(name)
        for mat_name in self.names:
            me.materials.append(material(mat_name, COLORS[mat_name]))
        self.bm.to_mesh(me)
        self.bm.free()
        ob = bpy.data.objects.new(name, me)
        scene.collection.objects.link(ob)
        print(name, sum(len(p.vertices) - 2 for p in me.polygons), "triángulos")
        return ob


COLORS = {"Piedra": (0.55, 0.52, 0.44), "Madera": (0.35, 0.24, 0.14), "Hierro": (0.18, 0.17, 0.16),
          "Cuerda": (0.75, 0.68, 0.5), "Pluma": (0.9, 0.9, 0.9)}
ALONG_X = Matrix.Rotation(math.pi / 2, 4, "Y")
ALONG_Y = Matrix.Rotation(math.pi / 2, 4, "X")


def build_ballista():
    b = Builder(["Piedra", "Madera", "Hierro", "Cuerda"])
    # Zócalo octogonal ataludado (de −2,5 a −0,1) con moldura arriba.
    b.revolve([(1.45, -2.5), (1.2, -0.35), (1.32, -0.3), (1.32, -0.12), (1.1, -0.1)], "Piedra", seg=8)
    # Plataforma giratoria con aro de hierro.
    b.revolve([(0.95, -0.1), (0.95, 0.05)], "Madera", seg=16)
    b.revolve([(1.0, -0.12), (1.0, -0.02), (0.96, -0.02), (0.96, -0.12)], "Hierro", seg=16)
    # Montantes en A que sostienen la culata.
    for y in (-0.35, 0.35):
        for x0, x1 in ((-0.6, 0.0), (0.6, 0.0)):
            b.tube([(x0, y, 0.05), (x1, y, 0.5)], [0.07, 0.06], "Madera", sides=6)
        b.box((0.0, y, 0.52), (0.18, 0.1, 0.12), "Hierro")
    # Culata con canal (dos largueros) y abrazaderas.
    for y in (-0.13, 0.13):
        b.box((-0.4, y, 0.55), (3.6, 0.12, 0.22), "Madera")
    b.box((-0.4, 0.0, 0.47), (3.6, 0.38, 0.08), "Madera")
    for x in (-1.7, -0.4, 0.9):
        b.box((x, 0.0, 0.55), (0.1, 0.44, 0.3), "Hierro", bevel=0.015)
    # Arco recurvado: dos brazos que se abren desde la cabeza y se curvan hacia atrás.
    head = Vector((-1.75, 0.0, 0.6))
    b.box(tuple(head), (0.36, 0.5, 0.36), "Hierro")
    tips = []
    for side in (-1.0, 1.0):
        pts = []
        for i in range(10):
            t = i / 9
            pts.append(head + Vector((0.55 * t ** 2 - 0.15 * math.sin(t * math.pi), side * (0.2 + 1.95 * t), 0.05 * math.sin(t * math.pi))))
        b.tube(pts, [0.12 * (1 - 0.55 * i / 9) for i in range(10)], "Madera", sides=7)
        tip = pts[-1]
        b.revolve([(0.0, 0.0), (0.1, 0.06), (0.08, 0.22), (0.0, 0.28)], "Hierro", seg=6, center=tuple(tip),
                  axis_rot=Matrix.Rotation(-side * math.pi / 2, 4, "X"))
        tips.append(tip)
    # Cuerda tensa hasta el disparador.
    trigger = Vector((-0.55, 0.0, 0.68))
    for tip in tips:
        b.tube([tip, trigger], [0.022, 0.022], "Cuerda", sides=4)
    b.box(tuple(trigger), (0.16, 0.12, 0.1), "Hierro", bevel=0.01)
    # Torno trasero: eje y dos ruedas de cuatro radios.
    axle = Vector((1.25, 0.0, 0.62))
    b.revolve([(0.06, -0.62), (0.06, 0.62)], "Hierro", seg=8, center=tuple(axle), axis_rot=ALONG_Y)
    for y in (-0.5, 0.5):
        center = axle + Vector((0, y, 0))
        b.revolve([(0.34, -0.04), (0.34, 0.04), (0.28, 0.04), (0.28, -0.04)], "Madera", seg=12, center=tuple(center), axis_rot=ALONG_Y)
        for k in range(4):
            a = k * math.pi / 4
            d = Vector((math.cos(a), 0, math.sin(a))) * 0.3
            b.tube([center - d, center + d], [0.03, 0.03], "Madera", sides=5)
    return b.finish("Balista")


def build_bolt():
    b = Builder(["Madera", "Hierro", "Pluma"])
    b.revolve([(0.065, -1.3), (0.07, 0.0), (0.065, 1.2)], "Madera", seg=8, axis_rot=ALONG_X)
    b.revolve([(0.11, 1.12), (0.12, 1.2), (0.11, 1.28)], "Hierro", seg=8, axis_rot=ALONG_X)
    # Punta en hoja: rombo afilado.
    b.revolve([(0.08, 1.28), (0.21, 1.5), (0.0, 1.9)], "Hierro", seg=4, axis_rot=ALONG_X)
    for k in range(3):
        a = k * math.tau / 3
        sub = bmesh.new()
        quad = [sub.verts.new(v) for v in ((-1.3, 0, 0.06), (-0.75, 0, 0.06), (-0.85, 0, 0.3), (-1.32, 0, 0.36))]
        sub.faces.new(quad)
        bmesh.ops.solidify(sub, geom=list(sub.faces), thickness=0.02)
        bmesh.ops.transform(sub, matrix=Matrix.Rotation(a, 4, "X"), verts=sub.verts)
        b.merge(sub, b.mat("Pluma"))
    return b.finish("Saeta")


def export(ob, filename):
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(OUT / filename), export_format="GLB", use_selection=True, export_yup=True)


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    export(build_ballista(), "balista.glb")
    export(build_bolt(), "saeta.glb")
