"""Jinete por defecto (diseño original) y su guitarra, construidos con Blender 5.3.

Uso: python3 build_jinete.py   (módulo bpy 5.3)  o  blender -b --python build_jinete.py
Ejes: X derecha, Y frente, Z arriba. Origen de la jinete = punto de apoyo en la silla.
En Cobre v2 la silla está en Blender (0, 0.30, 0.535) -> Godot (0, 0.535, -0.30).
Origen de la guitarra = empuñadura (mitad del mástil).
Salidas: jinete.glb, guitarra.glb, jinete.blend
"""
import math
import os
from pathlib import Path

import bpy  # bpy primero: habilita bmesh y mathutils
import bmesh
import numpy as np
from mathutils import Matrix, Vector

OUT = Path(os.environ.get("OUT_DIR", Path(__file__).resolve().parent))
np.random.seed(11)
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene


def srgb(c):
    return (*[(v / 255) / 12.92 if v / 255 <= 0.04045 else ((v / 255 + 0.055) / 1.055) ** 2.4 for v in c], 1)


def tex(name, rgb, size=128, var=0.05, grad=0.0):
    y, _ = np.mgrid[0:size, 0:size] / size
    col = np.ones((size, size, 3)) * (np.array(rgb) / 255)
    col *= (1 - grad + grad * y)[..., None]
    col += np.random.rand(size, size, 1) * var - var / 2
    img = bpy.data.images.new(name, size, size, alpha=True)
    rgba = np.ones((size, size, 4), dtype=np.float32)
    rgba[..., :3] = np.clip(col, 0, 1)
    img.pixels.foreach_set(rgba.ravel())
    img.pack()
    return img


def material(name, rgb, rough=0.6, metal=0.0, emit=0.0, var=0.04, grad=0.0):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    p = m.node_tree.nodes.get("Principled BSDF")
    t = m.node_tree.nodes.new("ShaderNodeTexImage")
    t.image = tex(name.lower(), rgb, var=var, grad=grad)
    m.node_tree.links.new(t.outputs["Color"], p.inputs["Base Color"])
    p.inputs["Roughness"].default_value = rough
    p.inputs["Metallic"].default_value = metal
    if emit:
        p.inputs["Emission Color"].default_value = srgb(rgb)
        p.inputs["Emission Strength"].default_value = emit
    return m


MAT = {
    "SkinTone": material("SkinTone", (241, 208, 184), 0.7),
    "Hair": material("Hair", (30, 44, 98), 0.5, grad=0.35),
    "Jacket": material("Jacket", (52, 34, 30), 0.55),
    "Trim": material("Trim", (205, 62, 34), 0.5),
    "Scarf": material("Scarf", (226, 104, 30), 0.8, grad=0.25),
    "Pants": material("Pants", (38, 40, 56), 0.7),
    "Boots": material("Boots", (66, 38, 26), 0.45),
    "Phones": material("Phones", (32, 32, 38), 0.35, 0.3),
    "PhonesGlow": material("PhonesGlow", (255, 150, 46), 0.4, emit=2.0),
    "Eyes": material("Eyes", (40, 70, 140), 0.3),
    # guitarra
    "GuitarBody": material("GuitarBody", (172, 32, 30), 0.35, grad=0.3),
    "GuitarFlame": material("GuitarFlame", (244, 150, 40), 0.4, emit=0.6),
    "GuitarWood": material("GuitarWood", (70, 40, 26), 0.6),
    "GuitarMetal": material("GuitarMetal", (205, 170, 90), 0.25, 0.9),
    "GuitarHorn": material("GuitarHorn", (118, 26, 28), 0.4),
}


def new_obj(name, me, coll):
    ob = bpy.data.objects.new(name, me)
    coll.objects.link(ob)
    return ob


def apply_all(ob):
    bpy.context.view_layer.objects.active = ob
    for o in bpy.context.selected_objects:
        o.select_set(False)
    ob.select_set(True)
    for mod in list(ob.modifiers):
        bpy.ops.object.modifier_apply(modifier=mod.name)


def tube(name, pts, radii, mat, coll, edges=None, sub=1):
    me = bpy.data.meshes.new(name)
    edges = edges or [(i, i + 1) for i in range(len(pts) - 1)]
    me.from_pydata([Vector(p) for p in pts], edges, [])
    ob = new_obj(name, me, coll)
    ob.modifiers.new("Skin", "SKIN")
    for i, r in enumerate(radii):
        me.skin_vertices[0].data[i].radius = r if isinstance(r, tuple) else (r, r)
    me.skin_vertices[0].data[0].use_root = True
    if sub:
        s = ob.modifiers.new("Sub", "SUBSURF")
        s.levels = sub
    apply_all(ob)
    ob.data.materials.append(MAT[mat])
    for p in ob.data.polygons:
        p.use_smooth = True
    return ob


def sphere(name, center, r, mat, coll, scale=(1, 1, 1), seg=16, rings=10):
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=seg, v_segments=rings, radius=r)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    ob = new_obj(name, me, coll)
    ob.location = center
    ob.scale = scale
    ob.data.materials.append(MAT[mat])
    for p in ob.data.polygons:
        p.use_smooth = True
    return ob


def cone(name, base, tip, r, mat, coll, seg=8):
    base, tip = Vector(base), Vector(tip)
    d = tip - base
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, segments=seg, radius1=r, radius2=0.0, depth=d.length)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    ob = new_obj(name, me, coll)
    q = Vector((0, 0, 1)).rotation_difference(d.normalized())
    ob.matrix_world = Matrix.Translation((base + tip) / 2) @ q.to_matrix().to_4x4()
    ob.data.materials.append(MAT[mat])
    for p in ob.data.polygons:
        p.use_smooth = True
    return ob


def cylinder(name, center, r, depth, axis, mat, coll, seg=16):
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, segments=seg, radius1=r, radius2=r, depth=depth)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    ob = new_obj(name, me, coll)
    q = Vector((0, 0, 1)).rotation_difference(Vector(axis).normalized())
    ob.matrix_world = Matrix.Translation(Vector(center)) @ q.to_matrix().to_4x4()
    ob.data.materials.append(MAT[mat])
    return ob


def finish(objs, name, coll):
    """UV automático, unir y dejar transformaciones aplicadas."""
    for ob in objs:
        bpy.context.view_layer.objects.active = ob
        for o in bpy.context.selected_objects:
            o.select_set(False)
        ob.select_set(True)
        bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="SELECT")
        bpy.ops.uv.smart_project(angle_limit=math.radians(66), island_margin=0.01)
        bpy.ops.object.mode_set(mode="OBJECT")
    bpy.ops.object.select_all(action="DESELECT")
    for ob in objs:
        ob.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.object.join()
    ob = objs[0]
    ob.name = name
    ob.data.name = name
    return ob


# ======================================================================= JINETE
rider_coll = bpy.data.collections.new("Jinete")
scene.collection.children.link(rider_coll)
R = []
HEAD = Vector((0, 0.04, 0.70))

# torso con chaqueta (pelvis -> cintura -> pecho -> cuello)
R.append(tube("Torso", [(0, 0, 0.09), (0, 0.0, 0.25), (0, 0.02, 0.42), (0, 0.03, 0.52)],
              [(0.13, 0.09), (0.105, 0.075), (0.13, 0.085), (0.09, 0.07)], "Jacket", rider_coll))
R.append(tube("Neck", [(0, 0.03, 0.52), (0, 0.04, 0.62)], [0.042, 0.04], "SkinTone", rider_coll))
# piernas a horcajadas sobre la silla, pantalón y botas
for s in (-1, 1):
    R.append(tube(f"Leg{s}", [(s * 0.09, 0.0, 0.07), (s * 0.24, 0.20, -0.04), (s * 0.27, 0.12, -0.30)],
                  [0.07, 0.052, 0.046], "Pants", rider_coll))
    R.append(tube(f"Boot{s}", [(s * 0.27, 0.12, -0.27), (s * 0.275, 0.12, -0.40), (s * 0.28, 0.25, -0.44)],
                  [0.052, 0.056, 0.042], "Boots", rider_coll))
    # brazos al frente sujetando las riendas
    R.append(tube(f"Arm{s}", [(s * 0.15, 0.02, 0.49), (s * 0.21, 0.17, 0.36), (s * 0.10, 0.34, 0.33)],
                  [0.045, 0.038, 0.033], "Jacket", rider_coll))
    R.append(tube(f"Cuff{s}", [(s * 0.115, 0.30, 0.334), (s * 0.105, 0.325, 0.332)], [0.04, 0.04],
                  "Trim", rider_coll, sub=0))
    R.append(sphere(f"Hand{s}", (s * 0.095, 0.36, 0.33), 0.034, "SkinTone", rider_coll, seg=10, rings=6))
    # hombreras rojas para leer la silueta desde arriba
    R.append(sphere(f"Shoulder{s}", (s * 0.16, 0.01, 0.50), 0.06, "Trim", rider_coll, (1, 1, 0.6), 12, 8))

# cabeza estilo anime (algo grande) y ojos
R.append(sphere("Head", HEAD, 0.115, "SkinTone", rider_coll, (0.95, 1.0, 1.05), 18, 12))
for s in (-1, 1):
    R.append(sphere(f"Eye{s}", HEAD + Vector((s * 0.045, 0.098, 0.0)), 0.022, "Eyes", rider_coll,
                    (1.0, 0.4, 1.25), 10, 6))

# pelo: casco que deja libre la cara y cae largo por la espalda
bm = bmesh.new()
bmesh.ops.create_uvsphere(bm, u_segments=24, v_segments=16, radius=0.128)
for v in list(bm.verts):
    p = v.co
    if p.y > 0.03 and p.z < 0.04:          # hueco de la cara (deja flequillo arriba)
        bm.verts.remove(v)
for v in bm.verts:
    p = v.co
    if p.z < 0.0 and p.y < 0.05:           # melena larga hacia la espalda
        k = min(1.0, -p.z / 0.128)
        v.co.z -= 0.30 * k
        v.co.y -= 0.06 * k
        v.co.x *= 1.0 + 0.25 * k
me = bpy.data.meshes.new("Hair")
bm.to_mesh(me)
bm.free()
hair = new_obj("Hair", me, rider_coll)
hair.location = HEAD + Vector((0, -0.01, 0.01))
sol = hair.modifiers.new("Thick", "SOLIDIFY")
sol.thickness = 0.012
hair.data.materials.append(MAT["Hair"])
for p in hair.data.polygons:
    p.use_smooth = True
apply_all(hair)
R.append(hair)
# flequillo que tapa un poco los ojos (introvertida) y mechones que ondean atrás
for k, x in enumerate((-0.06, -0.02, 0.025, 0.065)):
    R.append(cone(f"Bang{k}", HEAD + Vector((x, 0.085, 0.10)), HEAD + Vector((x * 1.1, 0.125, 0.0)),
                  0.03, "Hair", rider_coll, 6))
for k, x in enumerate((-0.07, 0.0, 0.07)):
    R.append(cone(f"Strand{k}", HEAD + Vector((x, -0.08, -0.05)), HEAD + Vector((x * 1.6, -0.36, -0.20)),
                  0.045, "Hair", rider_coll, 6))

# audífonos: diadema y orejeras con aro luminoso naranja
bm = bmesh.new()
pts = []
for k in range(17):
    a = math.pi * k / 16
    pts.append(bm.verts.new((0.138 * math.cos(a), 0.0, 0.138 * math.sin(a))))
for a, b in zip(pts[:-1], pts[1:]):
    bm.edges.new((a, b))
me = bpy.data.meshes.new("Band")
bm.to_mesh(me)
bm.free()
band = new_obj("Band", me, rider_coll)
band.modifiers.new("Skin", "SKIN")
for d in me.skin_vertices[0].data:
    d.radius = (0.012, 0.012)
me.skin_vertices[0].data[0].use_root = True
apply_all(band)
band.location = HEAD + Vector((0, 0.0, 0.005))
band.data.materials.append(MAT["Phones"])
R.append(band)
for s in (-1, 1):
    R.append(cylinder(f"Cup{s}", HEAD + Vector((s * 0.13, 0.0, -0.005)), 0.052, 0.04, (1, 0, 0), "Phones", rider_coll))
    R.append(cylinder(f"CupGlow{s}", HEAD + Vector((s * 0.153, 0.0, -0.005)), 0.036, 0.008, (1, 0, 0),
                      "PhonesGlow", rider_coll))

# bufanda naranja que ondea hacia atrás (se lee desde la cámara aérea)
bm = bmesh.new()
ring = []
for k in range(16):
    a = 2 * math.pi * k / 16
    ring.append((0.075 * math.cos(a), 0.03 + 0.065 * math.sin(a)))
top = [bm.verts.new((x, y, 0.58)) for x, y in ring]
bot = [bm.verts.new((x * 1.1, y * 1.05, 0.535)) for x, y in ring]
for k in range(16):
    n = (k + 1) % 16
    bm.faces.new((bot[k], bot[n], top[n], top[k]))
# cola de la bufanda: tira ondulada
prev = None
for k in range(11):
    t = k / 10
    y = -0.04 - 0.55 * t
    z = 0.555 - 0.05 * t + 0.03 * math.sin(t * 6)
    w = 0.042 * (1 - 0.6 * t)
    sway = 0.05 * math.sin(t * 7)
    pair = (bm.verts.new((-w + sway, y, z + 0.015 * math.sin(t * 9))), bm.verts.new((w + sway, y, z - 0.015 * math.sin(t * 9))))
    if prev:
        bm.faces.new((prev[0], prev[1], pair[1], pair[0]))
    prev = pair
me = bpy.data.meshes.new("Scarf")
bm.to_mesh(me)
bm.free()
scarf = new_obj("Scarf", me, rider_coll)
scarf.modifiers.new("Thick", "SOLIDIFY").thickness = 0.008
scarf.data.materials.append(MAT["Scarf"])
apply_all(scarf)
R.append(scarf)

# cinturón y ribete rojo de la chaqueta
R.append(tube("Belt", [(0, 0.0, 0.17), (0, 0.0, 0.20)], [(0.118, 0.085), (0.116, 0.084)], "Trim", rider_coll, sub=0))

rider = finish(R, "Jinete", rider_coll)

# ======================================================================= GUITARRA
gtr_coll = bpy.data.collections.new("Guitarra")
scene.collection.children.link(gtr_coll)
G = []
# cuerpo: silueta de guitarra con cintura y dos cuernos (diseño propio)
half = [(0.0, -0.64), (0.08, -0.625), (0.14, -0.58), (0.17, -0.50), (0.165, -0.42), (0.14, -0.35),
        (0.11, -0.29), (0.115, -0.23), (0.14, -0.17), (0.135, -0.10), (0.11, -0.03), (0.085, -0.07),
        (0.055, -0.12), (0.025, -0.14)]
outline = half + [(-x, y) for x, y in reversed(half[1:])]
bm = bmesh.new()
vs = [bm.verts.new((x, y, 0.0)) for x, y in outline]
face = bm.faces.new(vs)
ext = bmesh.ops.extrude_face_region(bm, geom=[face])
bmesh.ops.translate(bm, vec=(0, 0, 0.05), verts=[g for g in ext["geom"] if isinstance(g, bmesh.types.BMVert)])
me = bpy.data.meshes.new("GBody")
bm.to_mesh(me)
bm.free()
gb = new_obj("GBody", me, gtr_coll)
gb.location.z = -0.025
bev = gb.modifiers.new("Bevel", "BEVEL")
bev.width = 0.008
bev.segments = 1
gb.data.materials.append(MAT["GuitarBody"])
apply_all(gb)
G.append(gb)
# llama naranja simétrica sobre la tapa
bm = bmesh.new()
flame = [(0, -0.34), (0.03, -0.41), (0.07, -0.39), (0.05, -0.47), (0.085, -0.54), (0, -0.60),
         (-0.085, -0.54), (-0.05, -0.47), (-0.07, -0.39), (-0.03, -0.41)]
vs = [bm.verts.new((x, y, 0.0265)) for x, y in flame]
bm.faces.new(vs)
me = bpy.data.meshes.new("GFlame")
bm.to_mesh(me)
bm.free()
gf = new_obj("GFlame", me, gtr_coll)
gf.data.materials.append(MAT["GuitarFlame"])
G.append(gf)
# mástil, clavijero con cuernos de dragón, puente y cuerdas
G.append(tube("GNeck", [(0, -0.20, 0.0), (0, 0.32, 0.0)], [(0.025, 0.014), (0.022, 0.013)], "GuitarWood", gtr_coll, sub=0))
G.append(tube("GHead", [(0, 0.32, 0.0), (0, 0.44, 0.0)], [(0.04, 0.016), (0.03, 0.014)], "GuitarWood", gtr_coll, sub=0))
for s in (-1, 1):
    G.append(cone(f"GHorn{s}", (s * 0.03, 0.42, 0.0), (s * 0.10, 0.52, 0.0), 0.016, "GuitarHorn", gtr_coll, 6))
    for k in range(3):
        G.append(cylinder(f"GPeg{s}{k}", (s * 0.045, 0.34 + k * 0.03, 0.0), 0.007, 0.03, (1, 0, 0), "GuitarMetal", gtr_coll, 8))
G.append(cylinder("GBridge", (0, -0.30, 0.03), 0.01, 0.10, (1, 0, 0), "GuitarMetal", gtr_coll, 8))
for k in range(4):
    x = -0.009 + k * 0.006
    G.append(tube(f"GString{k}", [(x, -0.30, 0.035), (x * 0.7, 0.34, 0.016)], [0.0015, 0.0015], "GuitarMetal", gtr_coll, sub=0))
guitar = finish(G, "Guitarra", gtr_coll)

# ======================================================================= informe y exportación
for ob in (rider, guitar):
    tris = sum(len(p.vertices) - 2 for p in ob.data.polygons)
    bb = [ob.matrix_world @ Vector(c) for c in ob.bound_box]
    mn = [round(min(v[i] for v in bb), 2) for i in range(3)]
    mx = [round(max(v[i] for v in bb), 2) for i in range(3)]
    print(f"{ob.name}: TRIANGULOS {tris} CAJA {mn} {mx}")

bpy.ops.wm.save_as_mainfile(filepath=str(OUT / "jinete.blend"))
for ob, fname in ((rider, "jinete.glb"), (guitar, "guitarra.glb")):
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(OUT / fname), export_format="GLB", use_selection=True, export_yup=True)
    print("EXPORTADO", fname)
