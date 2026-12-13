"""Tesoro (Hoard) de Proving Grounds, MOBA y Halvalas (diseño propio a partir del video A).

En el video A (5:05-5:20), el tesoro es un estanque de oro rodeado por un borde octogonal
de bloques de piedra parda, con cuatro colmillos de cristal cian que lanzan haces de luz
hacia fuera, y monedas desparramadas por el empedrado alrededor. Aquí:
- «Borde»: zócalo octogonal y 16 bloques biselados algo irregulares encima.
- «Cristal»: cuatro colmillos curvos que nacen del borde y se abren hacia fuera.
- «Moneda»: montones de monedas fuera del borde y algunas sueltas.
El estanque, los haces y la luz los pone Godot (scripts/pg_props.gd, hoard()).
Medidas en metros, con el origen en el suelo y el centro del estanque; +Z arriba en Blender.

Uso: python3 build_tesoro.py   (módulo bpy 5.3)
Salida: game/assets/pg/modelos/tesoro.glb. Sin recursos de terceros.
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
rng = np.random.default_rng(2051)


def material(name, rgb, metal=0.0, rough=0.8, emit=None):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes["Principled BSDF"]
    bsdf.inputs["Base Color"].default_value = (*rgb, 1.0)
    bsdf.inputs["Metallic"].default_value = metal
    bsdf.inputs["Roughness"].default_value = rough
    if emit is not None:
        bsdf.inputs["Emission Color"].default_value = (*emit, 1.0)
        bsdf.inputs["Emission Strength"].default_value = 2.0
    return mat


MATS = [material("Borde", (0.2, 0.14, 0.08)),
        material("Cristal", (0.4, 0.85, 1.0), rough=0.2, emit=(0.3, 0.85, 1.0)),
        material("Moneda", (1.0, 0.75, 0.15), metal=1.0, rough=0.3)]


def add_box(bm, center, size, yaw, bevel, mat):
    """Bloque biselado. Se arma en un bmesh aparte (el bisel borra vértices) y se añade."""
    sub = bmesh.new()
    bmesh.ops.create_cube(sub, size=1.0)
    bmesh.ops.scale(sub, vec=size, verts=sub.verts)
    bmesh.ops.bevel(sub, geom=list(sub.edges), offset=bevel, segments=2, affect="EDGES", profile=0.6)
    bmesh.ops.rotate(sub, cent=Vector(), matrix=Matrix.Rotation(yaw, 3, "Z"), verts=sub.verts)
    bmesh.ops.translate(sub, vec=Vector(center), verts=sub.verts)
    for f in sub.faces:
        f.material_index = mat
        f.smooth = True
    tmp = bpy.data.meshes.new("tmp")
    sub.to_mesh(tmp)
    sub.free()
    bm.from_mesh(tmp)
    bpy.data.meshes.remove(tmp)


def octagon_plinth(bm, radius, height, mat):
    top, bottom = [], []
    for k in range(8):
        a = math.pi / 8 + k * math.tau / 8
        top.append(bm.verts.new((math.cos(a) * radius, math.sin(a) * radius, height)))
        bottom.append(bm.verts.new((math.cos(a) * radius * 1.04, math.sin(a) * radius * 1.04, 0.0)))
    faces = [bm.faces.new(top), bm.faces.new(list(reversed(bottom)))]
    for k in range(8):
        faces.append(bm.faces.new((bottom[k], bottom[(k + 1) % 8], top[(k + 1) % 8], top[k])))
    for f in faces:
        f.material_index = mat


def tusk(bm, base, outward, mat, sides=7, rings=9):
    """Colmillo de cristal: cono que sube y se curva hacia fuera, con la punta afilada."""
    out = Vector((outward.x, outward.y, 0)).normalized()
    side = Vector((0, 0, 1)).cross(out).normalized()
    rows = []
    for r in range(rings + 1):
        t = r / rings
        # Eje curvo: sube 1,5 m y se abre 0,7 m hacia fuera.
        center = Vector(base) + out * (0.7 * t * t) + Vector((0, 0, 1.5 * t))
        tangent = (out * (1.4 * t) + Vector((0, 0, 1.5))).normalized()
        n1 = side
        n2 = tangent.cross(n1).normalized()
        radius = 0.2 * (1 - t) ** 0.8 + 0.006
        rows.append([bm.verts.new(center + (n1 * math.cos(a) + n2 * math.sin(a)) * radius)
                     for a in np.linspace(0, math.tau, sides, endpoint=False)])
    faces = []
    for a, b in zip(rows, rows[1:]):
        for s in range(sides):
            faces.append(bm.faces.new((a[s], a[(s + 1) % sides], b[(s + 1) % sides], b[s])))
    faces.append(bm.faces.new(list(reversed(rows[0]))))
    for f in faces:
        f.material_index = mat
        f.smooth = True


def coin(bm, center, tilt, yaw, mat, radius=0.085, thick=0.018, sides=8):
    top, bottom = [], []
    for a in np.linspace(0, math.tau, sides, endpoint=False):
        top.append(Vector((math.cos(a) * radius, math.sin(a) * radius, thick / 2)))
        bottom.append(Vector((math.cos(a) * radius, math.sin(a) * radius, -thick / 2)))
    rot = Matrix.Rotation(yaw, 3, "Z") @ Matrix.Rotation(tilt[0], 3, "X") @ Matrix.Rotation(tilt[1], 3, "Y")
    vt = [bm.verts.new(rot @ v + Vector(center)) for v in top]
    vb = [bm.verts.new(rot @ v + Vector(center)) for v in bottom]
    faces = [bm.faces.new(vt), bm.faces.new(list(reversed(vb)))]
    for s in range(sides):
        faces.append(bm.faces.new((vb[s], vb[(s + 1) % sides], vt[(s + 1) % sides], vt[s])))
    for f in faces:
        f.material_index = mat


def coin_heap(bm, center, radius, height, count):
    """Montón de monedas: capas sobre una loma gaussiana, más inclinadas en la ladera."""
    for _ in range(count):
        d = rng.normal(0, radius * 0.45, 2)
        r = float(np.linalg.norm(d))
        z = height * math.exp(-(r / (radius * 0.55)) ** 2) + rng.uniform(0, 0.02)
        slope = min(0.9, r / radius * 1.2)
        tilt = (rng.normal(0, 0.25) + slope * 0.5, rng.normal(0, 0.25))
        coin(bm, (center[0] + d[0], center[1] + d[1], z + 0.01), tilt, rng.uniform(0, math.tau), 2)


def build():
    bm = bmesh.new()
    octagon_plinth(bm, 2.95, 0.42, 0)
    # Bloques del borde: dos por lado del octógono, con la junta en medio del lado.
    for k in range(16):
        a = k * math.tau / 16 + math.tau / 32
        r = 2.62 + rng.uniform(-0.03, 0.03)
        size = (0.55 + rng.uniform(-0.04, 0.04), 1.0 + rng.uniform(-0.05, 0.05), 0.34 + rng.uniform(-0.03, 0.04))
        add_box(bm, (math.cos(a) * r, math.sin(a) * r, 0.42 + size[2] / 2 - 0.02), size, a + rng.normal(0, 0.03), 0.06, 0)
    for k in range(4):
        a = math.pi / 8 + k * math.tau / 4
        out = Vector((math.cos(a), math.sin(a), 0))
        tusk(bm, out * 2.62 + Vector((0, 0, 0.6)), out, 1)
    # Monedas desparramadas fuera del borde (como en 5:20): cuatro montones y sueltas.
    for k, (a, rad, h, n) in enumerate(((0.3, 0.9, 0.22, 70), (1.9, 0.7, 0.16, 45), (3.6, 1.0, 0.24, 80), (5.0, 0.6, 0.12, 35))):
        coin_heap(bm, (math.cos(a) * 3.3, math.sin(a) * 3.3), rad * 0.85, h, n)
    for _ in range(40):
        a = rng.uniform(0, math.tau)
        r = rng.uniform(3.05, 3.9)
        coin(bm, (math.cos(a) * r, math.sin(a) * r, 0.012), (rng.normal(0, 0.1), rng.normal(0, 0.1)), rng.uniform(0, math.tau), 2)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new("Tesoro")
    for mat in MATS:
        me.materials.append(mat)
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new("Tesoro", me)
    scene.collection.objects.link(ob)
    print("Tesoro:", sum(len(p.vertices) - 2 for p in me.polygons), "triángulos")
    return ob


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    ob = build()
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(OUT / "tesoro.glb"), export_format="GLB",
                              use_selection=True, export_yup=True)
