"""Campo de cristales de las bases de Nethergate (diseño propio a partir del video B).

En el video B (2:50), junto a cada base hay un macizo de cientos de púas de cristal azul
claro que salen en abanico de un montículo, alrededor de una roca oscura. Aquí:
- «Cristal»: unas 230 púas hexagonales con punta, más largas en el centro y tumbadas hacia
  fuera en el borde. El color de vértice R va de 0 en la base a 1 en la punta (el
  sombreador de Godot aclara la punta).
- «Roca»: roca facetada en el centro.
Origen en el suelo, en el centro del macizo; radio de unos 3,2 m. +Z arriba en Blender.

Uso: python3 build_cristales.py   (módulo bpy 5.3)
Salida: game/assets/nethergate/campo_cristales.glb. Sin recursos de terceros.
"""
import math
import os
from pathlib import Path

import bpy  # bpy primero: habilita bmesh y mathutils
import bmesh
import numpy as np
from mathutils import Matrix, Vector

OUT = Path(os.environ.get("OUT_DIR", Path(__file__).resolve().parents[2] / "game/assets/nethergate"))
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
rng = np.random.default_rng(250)
SPIKES = 230
RADIUS = 3.2


def material(name, rgb):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    mat.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (*rgb, 1.0)
    return mat


def spike(bm, color, base, direction, length, radius, sides=6):
    direction = direction.normalized()
    side = direction.cross(Vector((0, 0, 1)))
    if side.length < 0.1:
        side = Vector((1, 0, 0))
    side.normalize()
    up = direction.cross(side).normalized()
    spin = rng.uniform(0, math.tau)
    rings = []
    for t, r in ((0.0, radius), (0.78, radius * 0.92)):
        center = base + direction * length * t
        rings.append([bm.verts.new(center + (side * math.cos(spin + a) + up * math.sin(spin + a)) * r)
                      for a in (k * math.tau / sides for k in range(sides))])
    tip = bm.verts.new(base + direction * length)
    faces = []
    for s in range(sides):
        faces.append((bm.faces.new((rings[0][s], rings[0][(s + 1) % sides], rings[1][(s + 1) % sides], rings[1][s])), (0.0, 0.0, 0.78, 0.78)))
        faces.append((bm.faces.new((rings[1][s], rings[1][(s + 1) % sides], tip)), (0.78, 0.78, 1.0)))
    for face, heights in faces:
        face.material_index = 0
        for loop, h in zip(face.loops, heights):
            loop[color] = (h, h, h, 1.0)


def rock(bm, color):
    sub = bmesh.new()
    bmesh.ops.create_icosphere(sub, subdivisions=2, radius=0.9)
    for v in sub.verts:
        v.co = Vector((v.co.x * 1.1, v.co.y * 0.95, max(v.co.z, -0.2) * 0.8)) + Vector(rng.normal(0, 0.08, 3))
    tmp = bpy.data.meshes.new("tmp")
    sub.to_mesh(tmp)
    sub.free()
    for poly in tmp.polygons:
        poly.material_index = 1
    bm.from_mesh(tmp)
    bpy.data.meshes.remove(tmp)


def build():
    bm = bmesh.new()
    color = bm.loops.layers.color.new("Col")
    for _ in range(SPIKES):
        # Más púas cerca del centro; la base sigue un montículo bajo.
        r = RADIUS * math.sqrt(rng.uniform(0.04, 1.0))
        a = rng.uniform(0, math.tau)
        out = Vector((math.cos(a), math.sin(a), 0))
        mound = 0.55 * (1 - (r / RADIUS) ** 2)
        base = out * r + Vector((0, 0, mound - 0.15))
        lean = 0.15 + 1.05 * (r / RADIUS) + rng.normal(0, 0.15)
        direction = Vector((0, 0, 1)) * math.cos(lean) + out * math.sin(lean)
        direction += Vector(rng.normal(0, 0.12, 3))
        length = rng.uniform(0.6, 1.5) * (1.25 - 0.55 * r / RADIUS)
        spike(bm, color, base, direction, length, rng.uniform(0.05, 0.11))
    rock(bm, color)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    for f in bm.faces:
        f.smooth = False
    me = bpy.data.meshes.new("CampoCristales")
    me.materials.append(material("Cristal", (0.5, 0.7, 1.0)))
    me.materials.append(material("Roca", (0.15, 0.14, 0.13)))
    bm.to_mesh(me)
    bm.free()
    me.color_attributes.active_color = me.color_attributes["Col"]
    ob = bpy.data.objects.new("CampoCristales", me)
    scene.collection.objects.link(ob)
    print("CampoCristales:", sum(len(p.vertices) - 2 for p in me.polygons), "triángulos")
    return ob


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    ob = build()
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(OUT / "campo_cristales.glb"), export_format="GLB", use_selection=True,
                              export_yup=True, export_vertex_color="NAME", export_vertex_color_name="Col",
                              export_all_vertex_colors=False)
