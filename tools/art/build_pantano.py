"""Pantano de Mire Bog (diseño original): árboles retorcidos, juncos, choza y anciano.

Uso: python3 build_pantano.py   (módulo bpy 5.3)  o  blender -b --python build_pantano.py
Ejes de Blender: Z arriba. Origen de cada pieza en su base, sobre el suelo.
Salidas: arbol_pantano_a.glb, arbol_pantano_b.glb, juncos.glb, choza.glb, anciano.glb y
pantano.blend. Mire Bog es una misión del prototipo (no existe en el original): todo el
diseño es del proyecto y no usa recursos de terceros.
"""
import math
import os
from pathlib import Path

import bpy  # bpy primero: habilita bmesh y mathutils
import bmesh
import numpy as np
from mathutils import Matrix, Vector

OUT = Path(os.environ.get("OUT_DIR", Path(__file__).resolve().parent))
np.random.seed(31)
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
    "Bark": material("Bark", (62, 50, 40), 0.9, var=0.1, grad=0.25),
    "Moss": material("Moss", (74, 96, 52), 0.85, var=0.12, grad=0.2),
    "MossDark": material("MossDark", (48, 70, 44), 0.9, var=0.1),
    "Hanging": material("Hanging", (98, 112, 70), 0.9, var=0.1),
    "Reed": material("Reed", (120, 122, 70), 0.8, var=0.12, grad=0.3),
    "ReedTip": material("ReedTip", (92, 62, 40), 0.85),
    "Thatch": material("Thatch", (150, 122, 74), 0.9, var=0.14, grad=0.2),
    "Plank": material("Plank", (96, 72, 50), 0.85, var=0.1, grad=0.2),
    "Robe": material("Robe", (120, 96, 70), 0.85, var=0.08, grad=0.2),
    "Hood": material("Hood", (82, 64, 48), 0.85, var=0.06),
    "Skin": material("Skin", (206, 164, 132), 0.6),
    "Beard": material("Beard", (226, 222, 210), 0.8, var=0.05),
    "Lantern": material("Lantern", (255, 196, 110), 0.3, emit=3.0),
    "Iron": material("Iron", (60, 58, 56), 0.5, 0.7),
}
rand = np.random.default_rng(5)


def jitter(v, amount):
    return tuple(c + rand.uniform(-amount, amount) for c in v)


# ======================================================================= ÁRBOLES
def swamp_tree(tag, height, lean, branches):
    coll = collection(f"Arbol{tag}")
    parts = []
    # tronco retorcido con raíces en zanco
    trunk = [(0, 0, 0)]
    for k in range(1, 6):
        t = k / 5
        trunk.append((lean * t * t + math.sin(t * 5.0) * 0.15, math.cos(t * 4.0) * 0.12, height * t))
    radii = [0.42, 0.34, 0.27, 0.22, 0.17, 0.12]
    parts.append(tube(f"Trunk{tag}", trunk, radii, "Bark", coll, sub=1))
    for r in range(5):
        ang = r / 5 * math.tau + rand.uniform(-0.3, 0.3)
        reach = rand.uniform(0.8, 1.2)
        parts.append(tube(f"Root{tag}{r}", [(0, 0, 0.7), (math.cos(ang) * reach * 0.6, math.sin(ang) * reach * 0.6, 0.35), (math.cos(ang) * reach, math.sin(ang) * reach, -0.1)],
                          [0.16, 0.12, 0.07], "Bark", coll, sub=1))
    crowns = []
    for b in range(branches):
        base = trunk[2 + b % 3]
        ang = b / branches * math.tau + rand.uniform(-0.4, 0.4)
        length = rand.uniform(1.2, 1.9)
        mid = (base[0] + math.cos(ang) * length * 0.5, base[1] + math.sin(ang) * length * 0.5, base[2] + 0.5)
        end = (base[0] + math.cos(ang) * length, base[1] + math.sin(ang) * length, base[2] + 0.35 + rand.uniform(0, 0.4))
        parts.append(tube(f"Branch{tag}{b}", [base, mid, end], [0.12, 0.08, 0.04], "Bark", coll, sub=1))
        crowns.append(end)
    crowns.append(trunk[-1])
    # copas bajas y aplastadas con musgo que cuelga
    for c, at in enumerate(crowns):
        size = rand.uniform(0.75, 1.05)
        parts.append(sphere(f"Crown{tag}{c}", jitter(at, 0.1), size, "Moss" if c % 2 else "MossDark", coll, scale=(1.25, 1.15, 0.6), seg=10, rings=6))
        for s in range(4):
            a = s / 4 * math.tau + rand.uniform(-0.4, 0.4)
            top = (at[0] + math.cos(a) * size * 0.9, at[1] + math.sin(a) * size * 0.9, at[2] - 0.1)
            drop = rand.uniform(0.6, 1.2)
            parts.append(tube(f"Moss{tag}{c}{s}", [top, (top[0], top[1], top[2] - drop * 0.5), (top[0] + 0.05, top[1], top[2] - drop)], [0.05, 0.035, 0.015], "Hanging", coll, sub=0))
    return finish(parts, f"ArbolPantano{tag}", coll)


tree_a = swamp_tree("A", 3.4, 0.7, 4)
tree_b = swamp_tree("B", 2.7, -0.5, 3)

# ======================================================================= JUNCOS
jc = collection("Juncos")
reeds = []
for k in range(14):
    x, y = rand.uniform(-0.6, 0.6), rand.uniform(-0.6, 0.6)
    h = rand.uniform(0.8, 1.5)
    bend = (x * 0.4 + rand.uniform(-0.15, 0.15), y * 0.4 + rand.uniform(-0.15, 0.15))
    reeds.append(tube(f"Reed{k}", [(x, y, 0), (x + bend[0] * 0.4, y + bend[1] * 0.4, h * 0.6), (x + bend[0], y + bend[1], h)], [0.025, 0.018, 0.008], "Reed", jc, sub=0))
    if k % 2 == 0:
        reeds.append(sphere(f"ReedTip{k}", (x + bend[0] * 0.85, y + bend[1] * 0.85, h * 0.88), 0.04, "ReedTip", jc, scale=(1, 1, 3.2), seg=6, rings=4))
reeds_ob = finish(reeds, "Juncos", jc)

# ======================================================================= CHOZA
hc = collection("Choza")
hut = []
for sx in (-1, 1):
    for sy in (-1, 1):
        hut.append(tube(f"Stilt{sx}{sy}", [(sx * 1.0, sy * 1.0, -0.2), (sx * 1.0, sy * 1.0, 0.9)], [0.09, 0.08], "Plank", hc, sub=0))
hut.append(box("Deck", (0, 0, 0.95), (2.6, 2.6, 0.12), "Plank", hc, bevel=0.02))
hut.append(cylinder("Walls", (0, 0, 1.55), 0.95, 1.1, (0, 0, 1), "Plank", hc, 12))
hut.append(cone("Roof", (0, 0, 2.0), (0, 0, 3.3), 1.45, "Thatch", hc, 12))
hut.append(box("Door", (0, -0.93, 1.4), (0.5, 0.08, 0.8), "Hood", hc, bevel=0.01))
hut.append(cylinder("Lamp", (0.55, -1.05, 1.85), 0.08, 0.16, (0, 0, 1), "Lantern", hc, 8))
for k in range(4):
    hut.append(box(f"Step{k}", (0, -1.45 - k * 0.22, 0.8 - k * 0.22), (0.6, 0.22, 0.06), "Plank", hc, bevel=0.0))
hut_ob = finish(hut, "Choza", hc)

# ======================================================================= ANCIANO
ec = collection("Anciano")
el = []
el.append(tube("Body", [(0, 0, 0.0), (0, 0, 0.6), (0, 0.03, 1.05)], [0.36, 0.27, 0.16], "Robe", ec, sub=1))
el.append(sphere("Head", (0, -0.02, 1.2), 0.15, "Skin", ec, scale=(1, 1, 1.1)))
el.append(sphere("HoodBack", (0, 0.04, 1.24), 0.19, "Hood", ec, scale=(1.05, 1.1, 1.05)))
el.append(cone("HoodTip", (0, 0.1, 1.36), (0, 0.32, 1.5), 0.1, "Hood", ec, 8))
el.append(cone("Beard", (0, -0.12, 1.16), (0, -0.16, 0.82), 0.1, "Beard", ec, 8))
for s in (-1, 1):
    el.append(tube(f"Sleeve{s}", [(s * 0.18, 0, 0.95), (s * 0.3, -0.12, 0.72), (s * 0.3, -0.22, 0.62)], [0.09, 0.08, 0.07], "Robe", ec, sub=0))
el.append(sphere("Hand", (0.3, -0.24, 0.62), 0.05, "Skin", ec))
el.append(tube("Staff", [(0.34, -0.26, -0.02), (0.33, -0.26, 0.8), (0.3, -0.24, 1.55)], [0.025, 0.025, 0.03], "Plank", ec, sub=0))
el.append(tube("Hook", [(0.3, -0.24, 1.55), (0.22, -0.3, 1.62), (0.16, -0.32, 1.55)], [0.02, 0.018, 0.015], "Iron", ec, sub=0))
el.append(sphere("Light", (0.16, -0.32, 1.42), 0.06, "Lantern", ec, scale=(1, 1, 1.3), seg=8, rings=6))
elder_ob = finish(el, "Anciano", ec)

# ======================================================================= informe y exportación
outputs = ((tree_a, "arbol_pantano_a.glb"), (tree_b, "arbol_pantano_b.glb"), (reeds_ob, "juncos.glb"), (hut_ob, "choza.glb"), (elder_ob, "anciano.glb"))
for ob, _ in outputs:
    tris = sum(len(p.vertices) - 2 for p in ob.data.polygons)
    bb = [ob.matrix_world @ Vector(c) for c in ob.bound_box]
    mn = [round(min(v[i] for v in bb), 2) for i in range(3)]
    mx = [round(max(v[i] for v in bb), 2) for i in range(3)]
    print(f"{ob.name}: TRIANGULOS {tris} CAJA {mn} {mx}")
bpy.ops.wm.save_as_mainfile(filepath=str(OUT / "pantano.blend"))
for ob, fname in outputs:
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(OUT / fname), export_format="GLB", use_selection=True, export_yup=True)
    print("EXPORTADO", fname)
