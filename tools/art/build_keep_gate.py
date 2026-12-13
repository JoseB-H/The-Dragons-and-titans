"""Keep Gate de Nethergate (diseño propio a partir del video B del original).

En el video B (2:20 y 6:25), la Keep Gate es un muro de grandes bloques de piedra gris,
angulosos y de caras planas, con dos pilares a los lados de una puerta de tablones con
herrajes. Aquí:
- keep_muro.glb («Roca»): tres hileras de bloques facetados a lo largo del muro, con hueco
  para la puerta en las dos de abajo, y dos pilares que la flanquean.
- keep_puerta.glb («Madera», «Hierro»): siete tablones con dos bandas y clavos de hierro.
  Va aparte para que el juego la oculte cuando cae la puerta.
El muro corre a lo largo del eje Y de Blender (Z en Godot) y mira a ±X. Origen en el suelo.

Uso: python3 build_keep_gate.py   (módulo bpy 5.3)
Salidas: game/assets/nethergate/keep_muro.glb y keep_puerta.glb. Sin recursos de terceros.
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
rng = np.random.default_rng(4040)
OPENING = 2.1  # media anchura del hueco de la puerta


def material(name, rgb, metal=0.0):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes["Principled BSDF"]
    bsdf.inputs["Base Color"].default_value = (*rgb, 1.0)
    bsdf.inputs["Metallic"].default_value = metal
    return mat


def append(bm, sub, mat, smooth=False):
    """Añade un bmesh suelto al principal, con su material (vía malla temporal)."""
    for f in sub.faces:
        f.material_index = mat
        f.smooth = smooth
    tmp = bpy.data.meshes.new("tmp")
    sub.to_mesh(tmp)
    sub.free()
    bm.from_mesh(tmp)
    bpy.data.meshes.remove(tmp)


def faceted_block(center, size, yaw, jitter=0.12, taper=0.0):
    """Bloque anguloso: caja con los vértices movidos al azar y un bisel corto."""
    sub = bmesh.new()
    bmesh.ops.create_cube(sub, size=1.0)
    for v in sub.verts:
        v.co.x *= size[0] * (1.0 - taper * (v.co.z + 0.5))
        v.co.y *= size[1] * (1.0 - taper * (v.co.z + 0.5))
        v.co.z *= size[2]
        v.co += Vector(rng.normal(0, jitter, 3)) * min(size)
    bmesh.ops.bevel(sub, geom=list(sub.edges), offset=0.05 * min(size), segments=1, affect="EDGES")
    bmesh.ops.rotate(sub, cent=Vector(), matrix=Matrix.Rotation(yaw, 3, "Z"), verts=sub.verts)
    bmesh.ops.translate(sub, vec=Vector(center), verts=sub.verts)
    return sub


def box(center, size):
    sub = bmesh.new()
    bmesh.ops.create_cube(sub, size=1.0)
    bmesh.ops.scale(sub, vec=size, verts=sub.verts)
    bmesh.ops.translate(sub, vec=Vector(center), verts=sub.verts)
    return sub


def finish(bm, name, mats):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name)
    for mat in mats:
        me.materials.append(mat)
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(name, me)
    scene.collection.objects.link(ob)
    print(name, sum(len(p.vertices) - 2 for p in me.polygons), "triángulos")
    return ob


def wall():
    bm = bmesh.new()
    rock = material("Roca", (0.32, 0.31, 0.28))
    heights = (0.62, 1.78, 2.95)
    for row, z in enumerate(heights):
        y = -8.6 + (0.8 if row % 2 else 0.0)
        while y < 8.6:
            length = rng.uniform(1.35, 1.85)
            center_y = y + length / 2
            y += length + 0.04
            if row < 2 and abs(center_y) < OPENING + 0.55:
                continue
            size = (rng.uniform(1.2, 1.5), length, rng.uniform(1.05, 1.25))
            append(bm, faceted_block((rng.uniform(-0.15, 0.15), center_y, z), size, rng.normal(0, 0.05)), 0)
    # Pilares a los lados de la puerta: más altos, algo afilados hacia arriba.
    for side in (-1, 1):
        append(bm, faceted_block((0.0, side * (OPENING + 0.55), 2.1), (1.5, 1.2, 4.3), 0.0, jitter=0.07, taper=0.18), 0)
        append(bm, faceted_block((0.0, side * (OPENING + 0.55), 4.45), (1.1, 0.9, 0.5), 0.3, jitter=0.1), 0)
    return finish(bm, "KeepMuro", [rock])


def gate():
    bm = bmesh.new()
    wood = material("Madera", (0.24, 0.15, 0.08))
    iron = material("Hierro", (0.12, 0.12, 0.13), metal=0.8)
    planks = 7
    width = (2 * OPENING) / planks
    for k in range(planks):
        y = -OPENING + (k + 0.5) * width
        top = 3.25 + rng.uniform(-0.12, 0.08)
        append(bm, box((rng.uniform(-0.02, 0.02), y, top / 2), (0.16, width - 0.05, top)), 0)
        # Punta biselada de cada tablón.
        append(bm, faceted_block((0.0, y, top + 0.08), (0.16, width - 0.08, 0.16), 0.0, jitter=0.02), 0)
    for z in (0.75, 2.45):
        append(bm, box((0.0, 0.0, z), (0.24, 2 * OPENING, 0.16)), 1)
        for k in range(planks):
            y = -OPENING + (k + 0.5) * width
            for side in (-1, 1):
                stud = bmesh.new()
                bmesh.ops.create_uvsphere(stud, u_segments=6, v_segments=4, radius=0.045)
                bmesh.ops.translate(stud, vec=Vector((side * 0.13, y, z)), verts=stud.verts)
                append(bm, stud, 1, smooth=True)
    return finish(bm, "KeepPuerta", [wood, iron])


def export(ob, fname):
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(OUT / fname), export_format="GLB", use_selection=True, export_yup=True)


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    export(wall(), "keep_muro.glb")
    export(gate(), "keep_puerta.glb")
