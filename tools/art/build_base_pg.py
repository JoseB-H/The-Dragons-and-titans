"""Base aliada de Proving Grounds: torre con cúpula verde nervada y fachada de arenisca.

Diseño propio a partir de la descripción del video A del original (base aliada: fachada
de piedra arenisca con ventanas; cúpula verde nervada sobre un tambor de piedra); colores
medidos en docs/referencia/REFERENCIA_ORIGINAL.md. No usa recursos del original.
Uso: python3 build_base_pg.py   (módulo bpy 5.3)  o  blender -b --python build_base_pg.py
Salidas: torre_cupula.glb (radio 3 m, origen en la base) y fachada.glb (22 × 5 m, origen
en el centro de la base). Ejes de Blender: Z arriba.
"""
import math
import os
from pathlib import Path

import bpy  # bpy primero: habilita bmesh y mathutils
import bmesh
import numpy as np
from mathutils import Matrix, Vector

OUT = Path(os.environ.get("OUT_DIR", Path(__file__).resolve().parent))
np.random.seed(17)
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


def collection(name):
    coll = bpy.data.collections.new(name)
    scene.collection.children.link(coll)
    return coll


def box(name, center, size, mat, coll, bevel=0.01):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    ob = new_obj(name, me, coll)
    ob.location = center
    ob.scale = size
    bpy.context.view_layer.objects.active = ob
    for o in bpy.context.selected_objects:
        o.select_set(False)
    ob.select_set(True)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    if bevel:
        b = ob.modifiers.new("Bevel", "BEVEL")
        b.width = bevel
        b.segments = 2
        apply_all(ob)
    ob.data.materials.append(MAT[mat])
    return ob


MAT = {
    "Sand": material("Sand", (196, 180, 138), 0.85, var=0.08, grad=0.2),
    "SandDark": material("SandDark", (150, 136, 102), 0.85, var=0.06),
    "Trim": material("Trim", (178, 173, 153), 0.8, var=0.05),
    "Window": material("Window", (34, 28, 22), 0.9),
    "Dome": material("Dome", (52, 72, 55), 0.55, 0.2, var=0.1, grad=0.35),
    "Rib": material("Rib", (99, 116, 100), 0.5, 0.3),
    "Gold": material("Gold", (214, 182, 88), 0.3, 0.9),
}

# ======================================================================= TORRE CON CÚPULA
R = 3.0
DRUM = 3.2
tc = collection("Torre")
tower = []
tower.append(cylinder("Plinth", (0, 0, 0.25), R * 1.18, 0.5, (0, 0, 1), "SandDark", tc, 32))
tower.append(cylinder("Drum", (0, 0, DRUM / 2), R * 1.05, DRUM, (0, 0, 1), "Sand", tc, 32))
tower.append(cylinder("Cornice", (0, 0, DRUM + 0.12), R * 1.14, 0.24, (0, 0, 1), "Trim", tc, 32))
tower.append(cylinder("Attic", (0, 0, DRUM + 0.42), R * 1.02, 0.36, (0, 0, 1), "SandDark", tc, 32))
# Ventanas con arco y pilastras alrededor del tambor.
for k in range(8):
    a = k / 8 * math.tau
    c, s = math.cos(a), math.sin(a)
    rr = R * 1.05
    win = box(f"Win{k}", (c * (rr - 0.02), s * (rr - 0.02), 1.55), (0.12, 0.62, 1.2), "Window", tc, bevel=0.0)
    win.rotation_euler = (0, 0, a)
    tower.append(win)
    arch = cylinder(f"Arch{k}", (c * (rr - 0.01), s * (rr - 0.01), 2.15), 0.31, 0.12, (c, s, 0), "Window", tc, 12)
    tower.append(arch)
    b = (k + 0.5) / 8 * math.tau
    pil = box(f"Pil{k}", (math.cos(b) * (rr + 0.06), math.sin(b) * (rr + 0.06), DRUM / 2), (0.22, 0.34, DRUM), "Trim", tc, bevel=0.02)
    pil.rotation_euler = (0, 0, b)
    tower.append(pil)
# Cúpula nervada: casquete con 12 nervios y linterna.
base_z = DRUM + 0.6
tower.append(sphere("Dome", (0, 0, base_z), R, "Dome", tc, scale=(1, 1, 1.05), seg=32, rings=16))
for k in range(12):
    a = k / 12 * math.tau
    pts = []
    for t in np.linspace(0, math.pi / 2 * 0.96, 9):
        pts.append((math.cos(a) * math.cos(t) * R * 1.01, math.sin(a) * math.cos(t) * R * 1.01, base_z + math.sin(t) * R * 1.06))
    tower.append(tube(f"Rib{k}", pts, [0.07] * len(pts), "Rib", tc, sub=0))
tower.append(cylinder("Lantern", (0, 0, base_z + R * 1.05 + 0.2), 0.42, 0.5, (0, 0, 1), "Trim", tc, 12))
tower.append(cone("Spire", (0, 0, base_z + R * 1.05 + 0.45), (0, 0, base_z + R * 1.05 + 1.5), 0.3, "Gold", tc, 12))
# El hemisferio inferior de la esfera queda dentro del tambor; recortarlo no hace falta.
tower_ob = finish(tower, "TorreCupula", tc)

# ======================================================================= FACHADA
def build_facade(tag):
    fc = collection("Fachada" + tag)
    fac = []
    W, H, D = 22.0, 5.0, 5.0
    fac.append(box("Wall", (0, 0, H / 2), (W, D, H), "Sand", fc, bevel=0.04))
    fac.append(box("Base", (0, 0, 0.3), (W + 0.4, D + 0.4, 0.6), "SandDark", fc, bevel=0.03))
    fac.append(box("Cornice", (0, 0, H + 0.12), (W + 0.6, D + 0.6, 0.24), "Trim", fc, bevel=0.03))
    # Almenas.
    for k in range(12):
        x = -W / 2 + 0.9 + k * (W - 1.8) / 11
        for side in (-1, 1):
            fac.append(box(f"Merlon{k}{side}", (x, side * (D / 2 + 0.1), H + 0.6), (0.9, 0.5, 0.8), "Sand", fc, bevel=0.02))
    # Ventanas con arco en ambas caras largas y contrafuertes.
    for k in range(6):
        x = -W / 2 + 2.2 + k * (W - 4.4) / 5
        for side in (-1, 1):
            y = side * (D / 2 + 0.01)
            fac.append(box(f"FWin{k}{side}", (x, y, 2.2), (0.9, 0.06, 1.6), "Window", fc, bevel=0.0))
            fac.append(cylinder(f"FArch{k}{side}", (x, y, 3.0), 0.45, 0.06, (0, 1, 0), "Window", fc, 14))
            fac.append(box(f"FSill{k}{side}", (x, y + side * 0.06, 1.35), (1.2, 0.18, 0.12), "Trim", fc, bevel=0.01))
    for k in range(7):
        x = -W / 2 + 0.6 + k * (W - 1.2) / 6
        for side in (-1, 1):
            fac.append(box(f"Butt{k}{side}", (x, side * (D / 2 + 0.25), 1.6), (0.5, 0.5, 3.2), "SandDark", fc, bevel=0.03))
    return finish(fac, "Fachada" + tag, fc)


facade_ob = build_facade("")

# ======================================================================= BASE RIVAL (basalto)
# Misma fachada con basalto y ventanas al rojo, y torre de basalto con corona de púas,
# como el santuario enemigo del video A («negro y rojo con púas»).
MAT["Sand"] = material("Basalt", (59, 44, 42), 0.85, var=0.08, grad=0.2)
MAT["SandDark"] = material("BasaltDark", (36, 26, 25), 0.9, var=0.06)
MAT["Trim"] = material("BasaltTrim", (74, 54, 50), 0.8, var=0.05)
MAT["Window"] = material("Ember", (255, 70, 30), 0.5, emit=2.2)
facade_dark = build_facade("Basalto")
sc = collection("TorrePuas")
spiky = []
spiky.append(cylinder("SPlinth", (0, 0, 0.25), R * 1.15, 0.5, (0, 0, 1), "SandDark", sc, 24))
spiky.append(cylinder("SDrum", (0, 0, DRUM / 2 + 0.5), R * 0.95, DRUM + 1.0, (0, 0, 1), "Sand", sc, 24))
spiky.append(cylinder("SCornice", (0, 0, DRUM + 1.1), R * 1.08, 0.3, (0, 0, 1), "Trim", sc, 24))
for k in range(8):
    a = k / 8 * math.tau
    c, s_ = math.cos(a), math.sin(a)
    spiky.append(box(f"SWin{k}", (c * R * 0.95, s_ * R * 0.95, 2.0), (0.1, 0.45, 1.0), "Window", sc, bevel=0.0))
    tip = (c * R * 1.25, s_ * R * 1.25, DRUM + 3.4 + (k % 2) * 0.9)
    spiky.append(cone(f"Spike{k}", (c * R * 0.8, s_ * R * 0.8, DRUM + 1.2), tip, 0.38, "SandDark", sc, 6))
spiky.append(cone("SCore", (0, 0, DRUM + 1.2), (0, 0, DRUM + 4.6), 0.6, "Window", sc, 8))
spiky_ob = finish(spiky, "TorrePuas", sc)

for ob, fname in ((tower_ob, "torre_cupula.glb"), (facade_ob, "fachada.glb"), (facade_dark, "fachada_basalto.glb"), (spiky_ob, "torre_puas.glb")):
    tris = sum(len(p.vertices) - 2 for p in ob.data.polygons)
    print(f"{ob.name}: TRIANGULOS {tris}")
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(OUT / fname), export_format="GLB", use_selection=True, export_yup=True)
    print("EXPORTADO", fname)
