"""Haz de cristales y escalera en espiral del obelisco (diseño propio a partir del video A).

En el video A (7:25), el obelisco es un haz de cristales amarillos dentro de una corona de
losas oscuras (obelisco_losas.glb), sobre una roca alta rodeada por una escalera que baja en
espiral. Antes eran nueve cilindros de seis lados y veinte cajas sueltas. Aquí:
- obelisco_cristales.glb, material «Cristal»: nueve prismas hexagonales con punta facetada,
  de alturas e inclinaciones distintas, que nacen de un mismo punto (lo que se apaga y se
  rompe al caer el obelisco).
- obelisco_escalera.glb, material «Piedra»: veinte peldaños biselados en espiral, cada uno con
  su ménsula bajo el borde exterior, y una zanca continua por dentro que los une.
Origen: la base del haz y la parte alta de la escalera (el obelisco las coloca a la altura de
la corona). +Z arriba en Blender. Godot pone los materiales (pg_props.gd, aspecto «obelisk»).

Uso: python3 build_obelisco_cristales.py   (módulo bpy 5.3)
Salida: game/assets/pg/modelos/obelisco_cristales.glb y obelisco_escalera.glb.
Sin recursos de terceros.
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
rng = np.random.default_rng(726)

# Mismas inclinaciones que tenía el haz en pg_props.gd: (inclinación, giro) en radianes.
TILTS = [(0, 0), (0.35, 0.3), (-0.4, 1.2), (0.3, 2.0), (-0.3, 2.9), (0.5, 3.7), (-0.55, 4.5), (0.62, 5.3), (-0.2, 6.0)]
STEPS = 20


def material(name, rgb):
    mat = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    mat.use_nodes = True
    mat.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (*rgb, 1.0)
    return mat


def merge(bm, sub):
    tmp = bpy.data.meshes.new("tmp")
    sub.to_mesh(tmp)
    sub.free()
    bm.from_mesh(tmp)
    bpy.data.meshes.remove(tmp)


def crystal(height, radius, transform):
    """Prisma hexagonal con punta en pirámide algo descentrada (cristal tallado)."""
    sub = bmesh.new()
    sides = 6
    shaft = height * 0.78
    bottom = [sub.verts.new((math.cos(k * math.tau / sides) * radius * 0.85, math.sin(k * math.tau / sides) * radius * 0.85, 0))
              for k in range(sides)]
    top = [sub.verts.new((math.cos(k * math.tau / sides) * radius, math.sin(k * math.tau / sides) * radius, shaft))
           for k in range(sides)]
    tip = sub.verts.new((radius * 0.15, -radius * 0.1, height))
    for k in range(sides):
        n = (k + 1) % sides
        sub.faces.new((bottom[k], bottom[n], top[n], top[k]))
        sub.faces.new((top[k], top[n], tip))
    sub.faces.new(bottom[::-1])
    bmesh.ops.transform(sub, matrix=transform, verts=sub.verts)
    return sub


def build_crystals():
    bm = bmesh.new()
    for index, (lean, turn) in enumerate(TILTS):
        tall = 4.6 if index == 0 else 2.6 + 0.45 * (index % 3)
        radius = 0.42 if index == 0 else 0.26 + 0.04 * (index % 2)
        transform = Matrix.Rotation(turn, 4, "Z") @ Matrix.Rotation(lean, 4, "X")
        merge(bm, crystal(tall, radius, transform))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return finish(bm, "ObeliscoCristales", [material("Cristal", (1.0, 0.85, 0.3))])


def beveled_block(size, transform, bevel=0.05):
    sub = bmesh.new()
    bmesh.ops.create_cube(sub, size=1.0)
    bmesh.ops.scale(sub, vec=Vector(size), verts=sub.verts)
    bmesh.ops.bevel(sub, geom=list(sub.edges), offset=bevel, segments=1, affect="EDGES")
    bmesh.ops.transform(sub, matrix=transform, verts=sub.verts)
    return sub


def build_stairs():
    """Peldaños que bajan en espiral como en pg_props (ángulo 0,42 rad, 0,5 m por peldaño),
    con ménsula y una zanca interior continua."""
    bm = bmesh.new()
    rail = []
    for index in range(STEPS):
        angle = index * 0.42
        down = 1.0 + index * 0.5
        reach = 1.8 + down * 0.08
        center = Vector((math.cos(angle) * reach, math.sin(angle) * reach, 0.55 - down))
        # Godot: el lado largo (1,15 m) es tangente. Aquí X es radial e Y tangente.
        place = Matrix.Translation(center) @ Matrix.Rotation(angle, 4, "Z")
        jitter = Matrix.Rotation(float(rng.normal(0, 0.03)), 4, "Y")
        merge(bm, beveled_block((0.72, 1.18, 0.24), place @ jitter))
        bracket = Matrix.Translation(Vector((0.22, 0, -0.26))) @ Matrix.Rotation(0.5, 4, "Y")
        merge(bm, beveled_block((0.16, 0.5, 0.42), place @ bracket, 0.03))
        rail.append(Vector((math.cos(angle) * (reach - 0.32), math.sin(angle) * (reach - 0.32), 0.55 - down - 0.2)))
    # Zanca: viga continua de sección cuadrada por la cara interior.
    rows = []
    for i, p in enumerate(rail):
        tangent = (rail[min(i + 1, len(rail) - 1)] - rail[max(i - 1, 0)]).normalized()
        radial = Vector((p.x, p.y, 0)).normalized()
        up = tangent.cross(radial).normalized()
        ring = [bm.verts.new(p + radial * dx * 0.12 + up * dy * 0.14) for dx, dy in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        rows.append(ring)
    for a, b in zip(rows, rows[1:]):
        for s in range(4):
            bm.faces.new((a[s], a[(s + 1) % 4], b[(s + 1) % 4], b[s]))
    bm.faces.new(rows[0])
    bm.faces.new(rows[-1][::-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return finish(bm, "ObeliscoEscalera", [material("Piedra", (0.55, 0.48, 0.34))])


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
    export(build_crystals(), "obelisco_cristales.glb")
    export(build_stairs(), "obelisco_escalera.glb")
