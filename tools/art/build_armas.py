"""Armas del jinete (diseño original): Martillo astral, Ascua y Tridente de marea, con Blender 5.3 (bpy).

Uso: python3 build_armas.py   (módulo bpy 5.3)  o  blender -b --python build_armas.py
Ejes: X derecha, Y a lo largo del arma (hacia la cabeza), Z hacia el frente.
Origen = empuñadura, como la guitarra, para colgarlas igual a la espalda de la jinete.
Salidas: martillo.glb, ascua.glb, tridente.glb, armas.blend. No usa recursos de terceros.
"""
import math
import os
from pathlib import Path

import bpy  # bpy primero: habilita bmesh y mathutils
import bmesh
import numpy as np
from mathutils import Matrix, Vector

OUT = Path(os.environ.get("OUT_DIR", Path(__file__).resolve().parent))
np.random.seed(23)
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


MAT = {
    # martillo astral: piedra azul noche con runas que brillan y bandas de plata
    "HammerStone": material("HammerStone", (46, 54, 92), 0.55, var=0.08, grad=0.25),
    "HammerSilver": material("HammerSilver", (196, 204, 222), 0.25, 0.9),
    "HammerRune": material("HammerRune", (120, 200, 255), 0.3, emit=3.0),
    "Grip": material("Grip", (72, 44, 30), 0.75, var=0.06),
    # ascua: vara de madera oscura, garras de bronce y brasa encendida
    "StaffWood": material("StaffWood", (58, 36, 26), 0.7, var=0.06, grad=0.2),
    "Bronze": material("Bronze", (196, 132, 64), 0.3, 0.85),
    "Ember": material("Ember", (255, 120, 30), 0.3, emit=4.0),
    "EmberCore": material("EmberCore", (255, 214, 120), 0.2, emit=6.0),
}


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


# ======================================================================= MARTILLO ASTRAL
H = []
hc = collection("Martillo")
# mango con empuñadura de cuero y pomo de plata (largo similar a la guitarra)
H.append(tube("HShaft", [(0, -0.42, 0), (0, 0.40, 0)], [0.026, 0.024], "Grip", hc, sub=0))
for k in range(6):
    H.append(tube(f"HWrap{k}", [(0, -0.30 + k * 0.06, 0), (0, -0.27 + k * 0.06, 0)], [0.031, 0.031], "Grip", hc, sub=0))
H.append(sphere("HPommel", (0, -0.45, 0), 0.042, "HammerSilver", hc))
# cabeza: bloque de piedra con caras biseladas y anillos de plata
H.append(box("HHead", (0, 0.46, 0), (0.36, 0.17, 0.17), "HammerStone", hc, bevel=0.03))
for s in (-1, 1):
    H.append(cylinder(f"HBand{s}", (s * 0.13, 0.46, 0), 0.098, 0.03, (1, 0, 0), "HammerSilver", hc, 16))
    H.append(cylinder(f"HFace{s}", (s * 0.19, 0.46, 0), 0.07, 0.03, (1, 0, 0), "HammerSilver", hc, 16))
    # estrella de cuatro puntas tallada en cada cara del golpe
    for a in range(4):
        ang = a * math.pi / 2
        tip = (s * 0.207, 0.46 + 0.055 * math.cos(ang), 0.055 * math.sin(ang))
        H.append(cone(f"HStar{s}{a}", (s * 0.207, 0.46, 0), tip, 0.014, "HammerRune", hc, 4))
# runas brillantes en el frente y la espalda de la cabeza
for z in (-1, 1):
    for x in (-0.05, 0.0, 0.05):
        H.append(box(f"HRune{z}{x}", (x, 0.46 + (0.03 if x == 0 else -0.02), z * 0.087), (0.012, 0.07 if x == 0 else 0.045, 0.006), "HammerRune", hc, bevel=0))
H.append(sphere("HCrown", (0, 0.56, 0), 0.035, "HammerRune", hc))
hammer = finish(H, "MartilloAstral", hc)

# ======================================================================= ASCUA
A = []
ac = collection("Ascua")
# vara de madera algo curvada con anillos de bronce
A.append(tube("AStaff", [(0, -0.62, 0), (0.01, -0.2, 0.0), (0, 0.2, 0.01), (0, 0.44, 0)], [0.020, 0.024, 0.024, 0.028], "StaffWood", ac, sub=1))
for y in (-0.58, -0.10, 0.12, 0.40):
    A.append(tube(f"ARing{y}", [(0, y, 0), (0, y + 0.025, 0)], [0.034, 0.034], "Bronze", ac, sub=0))
# garras de bronce que sujetan la brasa
for a in range(4):
    ang = a * math.pi / 2 + math.pi / 4
    dx, dz = math.cos(ang), math.sin(ang)
    A.append(tube(f"AClaw{a}", [(0, 0.44, 0), (dx * 0.07, 0.50, dz * 0.07), (dx * 0.075, 0.58, dz * 0.075), (dx * 0.03, 0.66, dz * 0.03)],
                  [0.014, 0.012, 0.010, 0.006], "Bronze", ac, sub=1))
# brasa: cristal incandescente con núcleo más claro
A.append(sphere("AEmber", (0, 0.57, 0), 0.062, "Ember", ac, scale=(1, 1.35, 1), seg=8, rings=6))
A.append(sphere("ACore", (0, 0.57, 0), 0.034, "EmberCore", ac, scale=(1, 1.3, 1)))
# contera de bronce
A.append(cone("AFerrule", (0, -0.62, 0), (0, -0.70, 0), 0.022, "Bronze", ac, 8))
ember = finish(A, "Ascua", ac)

# ======================================================================= TRIDENTE DE MAREA
# Materiales creados después de las otras armas: no alteran sus texturas aleatorias.
MAT["Driftwood"] = material("Driftwood", (92, 78, 62), 0.8, var=0.07, grad=0.2)
MAT["TideSteel"] = material("TideSteel", (168, 196, 200), 0.3, 0.85)
MAT["Pearl"] = material("Pearl", (90, 230, 235), 0.25, emit=3.0)
T = []
tc = collection("Tridente")
# asta de madera de deriva con tres vueltas de cuerda y contera de acero
T.append(tube("TShaft", [(0, -0.66, 0), (0, 0.0, 0.0), (0, 0.42, 0)], [0.019, 0.021, 0.022], "Driftwood", tc, sub=1))
for k in range(3):
    T.append(tube(f"TWrap{k}", [(0, -0.22 + k * 0.05, 0), (0, -0.195 + k * 0.05, 0)], [0.027, 0.027], "Grip", tc, sub=0))
T.append(cone("TFerrule", (0, -0.66, 0), (0, -0.74, 0), 0.02, "TideSteel", tc, 8))
# travesaño curvo, como una media luna, y perla de marea en el centro
T.append(tube("TCross", [(-0.13, 0.50, 0), (-0.06, 0.45, 0), (0.06, 0.45, 0), (0.13, 0.50, 0)], [0.014, 0.018, 0.018, 0.014], "TideSteel", tc, sub=1))
T.append(tube("TCollar", [(0, 0.41, 0), (0, 0.47, 0)], [0.03, 0.026], "TideSteel", tc, sub=0))
T.append(sphere("TPearl", (0, 0.47, 0.028), 0.026, "Pearl", tc))
# tres púas: la central más larga; las laterales nacen del travesaño y se abren un poco
for x, top, lean in ((0.0, 0.84, 0.0), (-0.13, 0.72, -0.03), (0.13, 0.72, 0.03)):
    base_y = 0.47 if x == 0 else 0.5
    T.append(tube(f"TProng{x}", [(x, base_y, 0), (x + lean * 0.5, (base_y + top) / 2, 0), (x + lean, top - 0.06, 0)], [0.013, 0.012, 0.011], "TideSteel", tc, sub=1))
    T.append(cone(f"TTip{x}", (x + lean, top - 0.07, 0), (x + lean, top, 0), 0.024, "TideSteel", tc, 4))
    # lengüeta: púa corta hacia atrás bajo la punta
    side = -1 if x <= 0 else 1
    T.append(cone(f"TBarb{x}", (x + lean, top - 0.065, 0), (x + lean + side * 0.03, top - 0.11, 0), 0.008, "TideSteel", tc, 4))
trident = finish(T, "TridenteMarea", tc)

# ======================================================================= informe y exportación
for ob in (hammer, ember, trident):
    tris = sum(len(p.vertices) - 2 for p in ob.data.polygons)
    bb = [ob.matrix_world @ Vector(c) for c in ob.bound_box]
    mn = [round(min(v[i] for v in bb), 2) for i in range(3)]
    mx = [round(max(v[i] for v in bb), 2) for i in range(3)]
    print(f"{ob.name}: TRIANGULOS {tris} CAJA {mn} {mx}")

bpy.ops.wm.save_as_mainfile(filepath=str(OUT / "armas.blend"))
for ob, fname in ((hammer, "martillo.glb"), (ember, "ascua.glb"), (trident, "tridente.glb")):
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(OUT / fname), export_format="GLB", use_selection=True, export_yup=True)
    print("EXPORTADO", fname)
