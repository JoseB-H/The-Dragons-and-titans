"""Cobre v2 — dragón por defecto, construido por código con Blender 5.3.

Uso:  python3 build_cobre_v2.py  (con el módulo bpy 5.3)  o
      blender -b --python build_cobre_v2.py

Ejes de diseño en Blender: X derecha, Y frente (cabeza en +Y), Z arriba.
El exportador glTF convierte +Y de Blender en -Z, el "adelante" de Godot.
Medidas calcadas de Cobre v1: envergadura ~4,6 m, largo ~4,4 m.
Salida: cobre_v2.glb y cobre_v2.blend junto a este script (o en OUT_DIR).
"""
import math
import os
import random
from pathlib import Path

import bpy  # bpy primero: habilita bmesh y mathutils
import bmesh
import numpy as np
from mathutils import Matrix, Quaternion, Vector

OUT = Path(os.environ.get("OUT_DIR", Path(__file__).resolve().parent))
OUT.mkdir(parents=True, exist_ok=True)
random.seed(7)
np.random.seed(7)

# ---------------------------------------------------------------- escena
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.render.fps = 24


def srgb(c):
    """Color 0-255 sRGB -> lineal 0-1 para Principled."""
    out = []
    for v in c:
        v = v / 255
        out.append(v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4)
    return (*out, 1.0)


# ---------------------------------------------------------------- texturas
def make_image(name, rgb_array):
    h, w, _ = rgb_array.shape
    img = bpy.data.images.new(name, width=w, height=h, alpha=True)
    rgba = np.ones((h, w, 4), dtype=np.float32)
    rgba[..., :3] = np.clip(rgb_array, 0, 1)
    img.pixels.foreach_set(rgba.ravel())
    img.pack()
    return img


def tex_scales(size=512, base=(178, 36, 32), edge=(128, 22, 22), light=(214, 70, 50)):
    """Escamas superpuestas tipo teja, tileables."""
    y, x = np.mgrid[0:size, 0:size] / size
    rows = 18
    cell = 1 / rows
    ry = (y / cell)
    row = np.floor(ry)
    fx = (x / cell + 0.5 * (row % 2)) % 1.0
    fy = ry % 1.0
    # escama = semicírculo cuya base está arriba de la celda
    d = np.sqrt((fx - 0.5) ** 2 + (fy * 0.9) ** 2)
    inside = np.clip(1 - d / 0.66, 0, 1)
    shade = np.clip(inside * 1.6, 0, 1) ** 0.5
    b = np.array(base) / 255
    e = np.array(edge) / 255
    l = np.array(light) / 255
    col = e[None, None] * (1 - shade[..., None]) + b[None, None] * shade[..., None]
    hi = np.clip((0.35 - np.abs(fy - 0.35)) * 3, 0, 1) * inside
    col = col + (l - b)[None, None] * (hi[..., None] * 0.45)
    noise = np.random.rand(size, size, 1) * 0.04 - 0.02
    return col + noise


def tex_ventral(size=256, base=(232, 196, 142), line=(170, 120, 78)):
    y, x = np.mgrid[0:size, 0:size] / size
    bands = (y * 8) % 1.0
    edge = np.clip(1 - bands / 0.12, 0, 1)
    b = np.array(base) / 255
    l = np.array(line) / 255
    col = b[None, None] * (1 - edge[..., None]) + l[None, None] * edge[..., None]
    return col + np.random.rand(size, size, 1) * 0.03


def tex_membrane(size=1024, base=(228, 132, 42), spot=(150, 74, 26), vein=(190, 96, 34)):
    y, x = np.mgrid[0:size, 0:size] / size
    b = np.array(base) / 255
    col = np.ones((size, size, 3)) * b
    # degradado: más cálido hacia el borde de fuga
    col *= (0.88 + 0.16 * y)[..., None]
    # manchas redondas aleatorias
    s = np.array(spot) / 255
    for _ in range(120):
        cx, cy = np.random.rand(2)
        r = np.random.uniform(0.012, 0.032)
        d = np.sqrt((x - cx) ** 2 + (y - cy) ** 2)
        m = np.clip((r - d) / (r * 0.35), 0, 1)[..., None]
        col = col * (1 - m * 0.75) + s * m * 0.75
    # venas finas
    v = np.array(vein) / 255
    for i in range(6):
        ang = 0.4 + i * 0.25
        dist = np.abs((x - 0.5) * math.sin(ang) - (y - 0.0) * math.cos(ang))
        m = np.clip(1 - dist / 0.004, 0, 1)[..., None] * 0.35
        col = col * (1 - m) + v * m
    return col


def tex_flat(size, rgb, var=0.05, grad=0.0):
    y, _ = np.mgrid[0:size, 0:size] / size
    col = np.ones((size, size, 3)) * (np.array(rgb) / 255)
    col *= (1 - grad + grad * y)[..., None]
    return col + np.random.rand(size, size, 1) * var - var / 2


def normal_image(name, rgb_array, strength=3.0):
    """Mapa de normales (espacio tangente) a partir de la luminancia como relieve."""
    height = rgb_array[..., :3].mean(axis=2)
    gy, gx = np.gradient(height)
    n = np.dstack([-gx * strength * height.shape[1] / 64, gy * strength * height.shape[0] / 64, np.ones_like(height)])
    n /= np.linalg.norm(n, axis=2, keepdims=True)
    img = make_image(name, n * 0.5 + 0.5)
    img.colorspace_settings.name = "Non-Color"
    return img


def material(name, image=None, color=(255, 255, 255), rough=0.55, metal=0.0,
             emit=0.0, double=False, normal=None):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    p = nt.nodes.get("Principled BSDF")
    p.inputs["Roughness"].default_value = rough
    p.inputs["Metallic"].default_value = metal
    if image is not None:
        t = nt.nodes.new("ShaderNodeTexImage")
        t.image = image
        nt.links.new(t.outputs["Color"], p.inputs["Base Color"])
    else:
        p.inputs["Base Color"].default_value = srgb(color)
    if normal is not None:
        nt_tex = nt.nodes.new("ShaderNodeTexImage")
        nt_tex.image = normal
        nmap = nt.nodes.new("ShaderNodeNormalMap")
        nt.links.new(nt_tex.outputs["Color"], nmap.inputs["Color"])
        nt.links.new(nmap.outputs["Normal"], p.inputs["Normal"])
    if emit:
        p.inputs["Emission Color"].default_value = srgb(color)
        p.inputs["Emission Strength"].default_value = emit
    m.use_backface_culling = not double
    return m


SKIN_RGB = tex_scales()
MEMBRANE_RGB = tex_membrane()
MAT = {
    "Skin": material("Skin", make_image("cobre_v2_skin", SKIN_RGB), normal=normal_image("cobre_v2_skin_relief", SKIN_RGB)),
    "Ventral": material("Ventral", make_image("cobre_v2_ventral", tex_ventral())),
    "Membrane": material("Membrane", make_image("cobre_v2_membrane", MEMBRANE_RGB),
                         rough=0.7, double=True, normal=normal_image("cobre_v2_membrane_relief", MEMBRANE_RGB, 1.5)),
    "Horn": material("Horn", make_image("cobre_v2_horn", tex_flat(128, (118, 26, 28), 0.04, 0.5)),
                     rough=0.4),
    "Claw": material("Claw", color=(58, 26, 22), rough=0.35),
    "Saddle": material("Saddle", make_image("cobre_v2_saddle", tex_flat(128, (36, 31, 30), 0.05)),
                       rough=0.65),
    "Metal": material("Metal", color=(70, 66, 64), rough=0.3, metal=0.8),
    "Eye": material("Eye", color=(255, 196, 40), emit=4.0),
}


# ---------------------------------------------------------------- utilidades de malla
def new_obj(name, mesh):
    ob = bpy.data.objects.new(name, mesh)
    scene.collection.objects.link(ob)
    return ob


def apply_all(ob):
    bpy.context.view_layer.objects.active = ob
    for o in bpy.context.selected_objects:
        o.select_set(False)
    ob.select_set(True)
    for mod in list(ob.modifiers):
        bpy.ops.object.modifier_apply(modifier=mod.name)


def skin_tube(name, points, edges, radii, subsurf=2, mat="Skin"):
    """Cuerpo orgánico: árbol de vértices + Skin + Subdivision."""
    me = bpy.data.meshes.new(name)
    me.from_pydata([Vector(p) for p in points], edges, [])
    ob = new_obj(name, me)
    ob.modifiers.new("Skin", "SKIN")
    skin = me.skin_vertices[0].data
    for i, r in enumerate(radii):
        skin[i].radius = r if isinstance(r, tuple) else (r, r)
    skin[0].use_root = True
    if subsurf:
        s = ob.modifiers.new("Sub", "SUBSURF")
        s.levels = subsurf
        s.render_levels = subsurf
    apply_all(ob)
    ob.data.materials.append(MAT[mat])
    for poly in ob.data.polygons:
        poly.use_smooth = True
    return ob


def cone(name, base, tip, r, mat, seg=8):
    """Púa o garra: cono entre base y punta."""
    base, tip = Vector(base), Vector(tip)
    d = tip - base
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=True, segments=seg,
                          radius1=r, radius2=0.0, depth=d.length)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    ob = new_obj(name, me)
    rot = Vector((0, 0, 1)).rotation_difference(d.normalized())
    ob.matrix_world = Matrix.Translation((base + tip) / 2) @ rot.to_matrix().to_4x4()
    ob.data.materials.append(MAT[mat])
    return ob


def curved_horn(name, pts, r0, mat="Horn"):
    radii = [max(r0 * (1 - i / (len(pts) - 1)) ** 0.8, 0.006) for i in range(len(pts))]
    edges = [(i, i + 1) for i in range(len(pts) - 1)]
    return skin_tube(name, pts, edges, radii, subsurf=1, mat=mat)


# ---------------------------------------------------------------- cuerpo
# Columna de la punta de la cola a la nariz. (x, y, z), radio (ancho, alto)
spine = [
    ((0, -2.56, 0.03), (0.012, 0.012)),
    ((0, -2.25, 0.04), (0.045, 0.04)),
    ((0, -1.85, 0.06), (0.08, 0.07)),
    ((0, -1.40, 0.08), (0.12, 0.10)),
    ((0, -0.95, 0.10), (0.19, 0.16)),
    ((0, -0.55, 0.12), (0.31, 0.25)),   # caderas
    ((0, -0.10, 0.14), (0.36, 0.30)),   # vientre
    ((0, 0.32, 0.18), (0.36, 0.31)),    # pecho
    ((0, 0.66, 0.24), (0.25, 0.22)),    # base del cuello
    ((0, 0.92, 0.31), (0.18, 0.17)),    # cuello (corto)
    ((0, 1.17, 0.36), (0.165, 0.16)),   # nuca
    ((0, 1.40, 0.34), (0.15, 0.14)),    # cráneo
    ((0, 1.62, 0.29), (0.11, 0.09)),    # hocico
    ((0, 1.84, 0.25), (0.06, 0.05)),    # nariz
]
pts = [p for p, _ in spine]
rad = [r for _, r in spine]
edges = [(i, i + 1) for i in range(len(pts) - 1)]
CHEST = 7
HIPS = 5


def add_branch(start_idx, chain):
    for p, r in chain:
        pts.append(p)
        rad.append(r)
        edges.append((start_idx, len(pts) - 1))
        start_idx = len(pts) - 1
    return start_idx


paws = {}
for side, s in (("L", -1), ("R", 1)):
    # patas delanteras recogidas en vuelo
    paws["Front" + side] = add_branch(CHEST, [
        ((s * 0.24, 0.40, 0.02), (0.12, 0.12)),
        ((s * 0.30, 0.50, -0.20), (0.085, 0.085)),
        ((s * 0.29, 0.66, -0.30), (0.065, 0.06)),
    ])
    # patas traseras, más gruesas, plegadas hacia atrás
    paws["Hind" + side] = add_branch(HIPS, [
        ((s * 0.28, -0.52, -0.02), (0.15, 0.16)),
        ((s * 0.36, -0.36, -0.24), (0.10, 0.10)),
        ((s * 0.34, -0.70, -0.36), (0.07, 0.065)),
    ])

body = skin_tube("Body", pts, edges, rad, subsurf=2)

# vientre crema: caras que miran hacia abajo dentro del torso y el cuello
for poly in body.data.polygons:
    c = poly.center
    if poly.normal.z < -0.45 and -1.6 < c.y < 1.75 and abs(c.x) < 0.3:
        poly.material_index = 1
body.data.materials.append(MAT["Ventral"])

parts = [body]

# garras de cada pata
claw_data = {"FrontL": (-1, 0.66, -0.30), "FrontR": (1, 0.66, -0.30),
             "HindL": (-1, -0.70, -0.36), "HindR": (1, -0.70, -0.36)}
for key, (s, y0, z0) in claw_data.items():
    for k in range(3):
        ox = s * 0.30 + (k - 1) * 0.045
        parts.append(cone(f"Claw{key}{k}", (ox, y0 + 0.02, z0 - 0.02),
                          (ox, y0 + 0.11, z0 - 0.13), 0.022, "Claw", 6))

# cuernos grandes curvados hacia atrás, cuernos pequeños y mejillas
for s in (-1, 1):
    parts.append(curved_horn(f"Horn{s}", [
        (s * 0.09, 1.30, 0.46), (s * 0.20, 1.20, 0.66), (s * 0.30, 1.00, 0.78),
        (s * 0.36, 0.78, 0.76), (s * 0.36, 0.60, 0.64), (s * 0.31, 0.50, 0.52)], 0.085))
    parts.append(curved_horn(f"HornSmall{s}", [
        (s * 0.13, 1.40, 0.40), (s * 0.20, 1.30, 0.47), (s * 0.24, 1.20, 0.47)], 0.03))
    parts.append(cone(f"Cheek{s}", (s * 0.12, 1.30, 0.30), (s * 0.27, 1.16, 0.30), 0.03, "Horn", 6))
    # ojos
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=10, v_segments=6, radius=0.03)
    me = bpy.data.meshes.new(f"Eye{s}")
    bm.to_mesh(me)
    bm.free()
    eye = new_obj(f"Eye{s}", me)
    eye.location = (s * 0.115, 1.50, 0.37)
    eye.data.materials.append(MAT["Eye"])
    parts.append(eye)
# cuerno de la nariz
parts.append(cone("NoseHorn", (0, 1.70, 0.33), (0, 1.66, 0.45), 0.035, "Horn", 6))

# púas del lomo de la nuca a la punta de la cola, cada vez más pequeñas
spike_line = [(1.25, 0.52, 0.12), (1.05, 0.50, 0.15), (0.85, 0.46, 0.17), (0.62, 0.48, 0.18),
              (0.30, 0.52, 0.13), (0.0, 0.48, 0.13), (-0.30, 0.43, 0.12),
              (-0.60, 0.40, 0.11), (-0.90, 0.30, 0.09), (-1.20, 0.22, 0.075),
              (-1.50, 0.17, 0.06), (-1.80, 0.13, 0.05), (-2.08, 0.10, 0.04),
              (-2.32, 0.07, 0.03)]
for i, (y, z, h) in enumerate(spike_line):
    if 0.15 < y < 0.55:
        continue  # deja libre el sitio de la montura
    h *= 1.6
    parts.append(cone(f"Spike{i}", (0, y, z - 0.03), (0, y - h * 0.55, z + h), h * 0.40, "Horn", 6))

# ---------------------------------------------------------------- montura
bm = bmesh.new()
bmesh.ops.create_cube(bm, size=1.0)
me = bpy.data.meshes.new("Saddle")
bm.to_mesh(me)
bm.free()
saddle = new_obj("Saddle", me)
saddle.scale = (0.30, 0.42, 0.07)
saddle.location = (0, 0.30, 0.50)
saddle.data.materials.append(MAT["Saddle"])
bev = saddle.modifiers.new("Bevel", "BEVEL")
bev.width = 0.025
bev.segments = 2
apply_all(saddle)
parts.append(saddle)
# correas alrededor del pecho: bandas elípticas construidas en coordenadas de mundo
for j, y in enumerate((0.18, 0.44)):
    bm = bmesh.new()
    ring_a, ring_b = [], []
    for k in range(28):
        a = 2 * math.pi * k / 28
        x, z = 0.385 * math.cos(a), 0.18 + 0.33 * math.sin(a)
        ring_a.append(bm.verts.new((x, y, z)))
        ring_b.append(bm.verts.new((x, y + 0.055, z)))
    for k in range(28):
        n = (k + 1) % 28
        bm.faces.new((ring_a[k], ring_a[n], ring_b[n], ring_b[k]))
    me = bpy.data.meshes.new(f"Strap{j}")
    bm.to_mesh(me)
    bm.free()
    strap = new_obj(f"Strap{j}", me)
    sol = strap.modifiers.new("Thick", "SOLIDIFY")
    sol.thickness = 0.02
    apply_all(strap)
    strap.data.materials.append(MAT["Saddle"])
    parts.append(strap)
# argolla metálica
bm = bmesh.new()
bmesh.ops.create_cone(bm, cap_ends=True, segments=12, radius1=0.06, radius2=0.06, depth=0.02)
me = bpy.data.meshes.new("Buckle")
bm.to_mesh(me)
bm.free()
buckle = new_obj("Buckle", me)
buckle.location = (0, 0.53, 0.30)
buckle.rotation_euler = (math.radians(70), 0, 0)
buckle.data.materials.append(MAT["Metal"])
parts.append(buckle)

# ---------------------------------------------------------------- alas
WING = {}
for side, s in (("L", -1), ("R", 1)):
    shoulder = Vector((s * 0.28, 0.46, 0.32))
    elbow = Vector((s * 0.95, 0.66, 0.46))
    wrist = Vector((s * 1.55, 0.42, 0.50))
    tips = [Vector((s * 2.30, 0.10, 0.44)), Vector((s * 2.25, -0.58, 0.40)),
            Vector((s * 1.92, -1.10, 0.36)), Vector((s * 1.30, -1.28, 0.33))]
    root_back = Vector((s * 0.24, -0.80, 0.20))
    WING[side] = dict(shoulder=shoulder, elbow=elbow, wrist=wrist, tips=tips)

    # brazo y dedos como tubos orgánicos
    wp = [shoulder, elbow, wrist]
    wr = [(0.075, 0.075), (0.055, 0.055), (0.05, 0.05)]
    we = [(0, 1), (1, 2)]
    for t in tips:
        mid = wrist.lerp(t, 0.5) + Vector((0, 0, 0.02))
        wp += [mid, t]
        wr += [(0.028, 0.028), (0.008, 0.008)]
        we += [(2, len(wp) - 2), (len(wp) - 2, len(wp) - 1)]
    arm = skin_tube(f"WingArm{side}", [tuple(v) for v in wp], we, wr, subsurf=1)
    parts.append(arm)
    # garra del pulgar en la muñeca
    parts.append(cone(f"Thumb{side}", wrist + Vector((0, 0.02, 0.03)),
                      wrist + Vector((s * 0.05, 0.20, 0.16)), 0.03, "Horn", 6))
    # garras en la punta de cada dedo
    for k, t in enumerate(tips):
        d = (t - wrist).normalized()
        parts.append(cone(f"FingerClaw{side}{k}", t - d * 0.02, t + d * 0.14, 0.022, "Horn", 6))

    # membrana: contorno festoneado entre dedos, rellenado y subdividido
    outline = [shoulder, elbow, wrist, tips[0]]
    chain = tips + [root_back]
    for a, b in zip(chain[:-1], chain[1:]):
        m = a.lerp(b, 0.5)
        inward = (wrist - m).normalized() * (0.13 if b is not root_back else 0.10)
        outline.append(a.lerp(b, 0.25) + inward * 0.6)
        outline.append(m + inward)
        outline.append(a.lerp(b, 0.75) + inward * 0.6)
        outline.append(b)
    outline = outline[:-1] + [root_back]
    bm = bmesh.new()
    vs = [bm.verts.new(v) for v in outline]
    edges_m = [bm.edges.new((vs[i], vs[(i + 1) % len(vs)])) for i in range(len(vs))]
    bmesh.ops.triangle_fill(bm, use_beauty=True, use_dissolve=False, edges=edges_m)
    for _ in range(3):
        bmesh.ops.subdivide_edges(bm, edges=bm.edges[:], cuts=1, use_grid_fill=True)
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    # combar la membrana hacia abajo entre los dedos
    rays = [shoulder.lerp(elbow, 0.5), wrist] + tips
    for v in bm.verts:
        dmin = min((v.co - r).length for r in rays)
        v.co.z -= 0.06 * min(dmin / 0.5, 1.0)
    me = bpy.data.meshes.new(f"Membrane{side}")
    bm.to_mesh(me)
    bm.free()
    mem = new_obj(f"Membrane{side}", me)
    mem.data.materials.append(MAT["Membrane"])
    # UV planar desde arriba para que las manchas caigan bien
    uv = mem.data.uv_layers.new(name="UVMap")
    for loop in mem.data.loops:
        co = mem.data.vertices[loop.vertex_index].co
        uv.data[loop.index].uv = ((abs(co.x)) / 2.4, (co.y + 1.35) / 2.1)
    parts.append(mem)

# ---------------------------------------------------------------- UV del resto
for ob in parts:
    if ob.name.startswith("Membrane"):
        continue
    bpy.context.view_layer.objects.active = ob
    for o in bpy.context.selected_objects:
        o.select_set(False)
    ob.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(66), island_margin=0.01, scale_to_bounds=False)
    bpy.ops.object.mode_set(mode="OBJECT")
    # repetir las escamas: más teselas en piezas grandes
    reps = 3.0 if ob.name in ("Body",) or ob.name.startswith("WingArm") else 1.0
    if reps != 1.0:
        for d in ob.data.uv_layers.active.data:
            d.uv = d.uv * reps

# ---------------------------------------------------------------- esqueleto (16 huesos, nombres de Cobre v1)
arm_data = bpy.data.armatures.new("DragonRig")
rig = new_obj("DragonRig", arm_data)
bpy.context.view_layer.objects.active = rig
for o in bpy.context.selected_objects:
    o.select_set(False)
rig.select_set(True)
bpy.ops.object.mode_set(mode="EDIT")
eb = arm_data.edit_bones


def bone(name, head, tail, parent=None, connect=False):
    b = eb.new(name)
    b.head = Vector(head)
    b.tail = Vector(tail)
    b.roll = 0
    if parent:
        b.parent = eb[parent]
        b.use_connect = connect
    return b


bone("Root", (0, -0.40, 0.12), (0, 0.10, 0.15))
bone("Spine", (0, 0.10, 0.15), (0, 0.66, 0.24), "Root", True)
bone("Neck", (0, 0.66, 0.24), (0, 1.17, 0.36), "Spine", True)
bone("Head", (0, 1.17, 0.36), (0, 1.86, 0.27), "Neck", True)
bone("Jaw", (0, 1.30, 0.26), (0, 1.80, 0.19), "Head")
bone("Tail1", (0, -0.40, 0.12), (0, -1.15, 0.09), "Root")
bone("Tail2", (0, -1.15, 0.09), (0, -1.85, 0.06), "Tail1", True)
bone("Tail3", (0, -1.85, 0.06), (0, -2.56, 0.03), "Tail2", True)
for side in ("L", "R"):
    w = WING[side]
    s = -1 if side == "L" else 1
    bone("Wing" + side, w["shoulder"], w["wrist"], "Spine")
    bone("Tip" + side, w["wrist"], w["tips"][1], "Wing" + side, True)
    bone("Front" + side, (s * 0.22, 0.36, 0.06), (s * 0.29, 0.66, -0.30), "Spine")
    bone("Hind" + side, (s * 0.26, -0.50, 0.02), (s * 0.34, -0.70, -0.36), "Root")
bpy.ops.object.mode_set(mode="OBJECT")

BONES = [b.name for b in arm_data.bones]
SEG = {b.name: (b.head_local.copy(), b.tail_local.copy()) for b in arm_data.bones}


def seg_dist(p, a, b):
    ab = b - a
    t = max(0.0, min(1.0, (p - a).dot(ab) / ab.length_squared))
    return (p - (a + ab * t)).length


def candidates(ob_name, co):
    if ob_name.startswith(("Membrane", "WingArm", "Thumb", "FingerClaw")):
        side = "L" if co.x < 0 else "R"
        return ["Spine", "Wing" + side, "Tip" + side]
    if ob_name.startswith(("Horn", "Eye", "Cheek", "NoseHorn")):
        return ["Head"]
    if ob_name.startswith(("Saddle", "Strap", "Buckle")):
        return ["Spine"]
    if ob_name.startswith("Spike"):
        return ["Neck", "Spine", "Root", "Tail1", "Tail2", "Tail3"]
    # cuerpo
    if co.z < -0.10 and abs(co.x) > 0.18:
        side = "L" if co.x < 0 else "R"
        return ["Front" + side if co.y > 0 else "Hind" + side, "Spine" if co.y > 0 else "Root"]
    if co.y > 1.30 and co.z < 0.255:
        return ["Jaw", "Head"]
    return ["Root", "Spine", "Neck", "Head", "Tail1", "Tail2", "Tail3"]


# ---------------------------------------------------------------- unir y pesar
for ob in parts:
    vg = {n: ob.vertex_groups.new(name=n) for n in BONES}
    for v in ob.data.vertices:
        co = ob.matrix_world @ v.co
        cands = candidates(ob.name, co)
        if ob.name.startswith("Claw"):
            cands = [ob.name[4:-1]]
        ws = []
        for n in cands:
            d = seg_dist(co, *SEG[n])
            ws.append((n, 1.0 / (d + 0.04) ** 4))
        ws.sort(key=lambda t: -t[1])
        ws = ws[:3]
        tot = sum(w for _, w in ws)
        for n, w in ws:
            if w / tot > 0.02:
                vg[n].add([v.index], w / tot, "REPLACE")

bpy.ops.object.select_all(action="DESELECT")
for ob in parts:
    ob.select_set(True)
bpy.context.view_layer.objects.active = body
bpy.ops.object.join()
skin = body
skin.name = "DragonSkin"
skin.data.name = "DragonSkin"
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
mod = skin.modifiers.new("Armature", "ARMATURE")
mod.object = rig
skin.parent = rig

# ---------------------------------------------------------------- animaciones
rest = {b.name: b.matrix_local.to_3x3() for b in arm_data.bones}


def rot_world(bname, axis, deg):
    """Rotación en ejes del mundo convertida al espacio local del hueso."""
    R = Quaternion(Vector(axis).normalized(), math.radians(deg)).to_matrix()
    M = rest[bname]
    return (M.inverted() @ R @ M).to_quaternion()


def key(frame, poses):
    for bname, rots in poses.items():
        pb = rig.pose.bones[bname]
        pb.rotation_mode = "QUATERNION"
        q = Quaternion()
        for axis, deg in rots:
            q = rot_world(bname, axis, deg) @ q
        pb.rotation_quaternion = q
        pb.keyframe_insert("rotation_quaternion", frame=frame)


def reset_all(frame):
    key(frame, {b: [] for b in BONES})


rig.animation_data_create()
X, Y, Z = (1, 0, 0), (0, 1, 0), (0, 0, 1)


def make_action(name, builder):
    act = bpy.data.actions.new(name)
    act.use_fake_user = True
    rig.animation_data.action = act
    for pb in rig.pose.bones:
        pb.rotation_mode = "QUATERNION"
        pb.rotation_quaternion = Quaternion()
    builder()
    rig.animation_data.action = None
    return act


def flight():
    # aleteo de 24 fotogramas (1 s), puntas con retraso
    for f in range(0, 25, 3):
        ph = f / 24 * 2 * math.pi
        up = math.sin(ph)
        lag = math.sin(ph - 0.9)
        key(f, {
            "WingL": [(Y, 30 * up)], "WingR": [(Y, -30 * up)],
            "TipL": [(Y, 22 * lag)], "TipR": [(Y, -22 * lag)],
            "Root": [(X, -3 * math.cos(ph))],
            "Neck": [(X, 2.5 * math.cos(ph))],
            "Tail1": [(Z, 5 * math.sin(ph * 0.5 * 2) * 0.6)],
            "Tail2": [(Z, 7 * math.sin(ph - 0.6))],
            "Tail3": [(Z, 9 * math.sin(ph - 1.2))],
            "FrontL": [(X, 6)], "FrontR": [(X, 6)],
            "HindL": [(X, -8)], "HindR": [(X, -8)],
        })


def attack():
    # +X levanta lo que apunta al frente; -X lo baja (mandíbula abierta = -X)
    key(0, {b: [] for b in BONES})
    key(4, {"Neck": [(X, 10)], "Head": [(X, 6)], "Jaw": [(X, -6)],
            "WingL": [(Y, 18)], "WingR": [(Y, -18)], "Root": [(X, 3)]})
    key(7, {"Neck": [(X, -8)], "Head": [(X, -6)], "Jaw": [(X, -28)],
            "WingL": [(Y, -10)], "WingR": [(Y, 10)], "Root": [(X, -4)]})
    key(12, {b: [] for b in BONES})


def hit():
    key(0, {b: [] for b in BONES})
    key(3, {"Root": [(X, 8), (Y, 8)], "Neck": [(X, 10)], "Head": [(Z, 10)], "Jaw": [(X, -10)],
            "WingL": [(Y, -14)], "WingR": [(Y, 18)], "Tail1": [(Z, -10)]})
    key(8, {b: [] for b in BONES})


def death():
    key(0, {b: [] for b in BONES})
    key(12, {"Root": [(Y, 20), (X, -6)], "Neck": [(X, -15)], "Head": [(X, -12)], "Jaw": [(X, -10)],
             "WingL": [(Y, -35)], "WingR": [(Y, 20)], "TipL": [(Y, -30)], "TipR": [(Y, 30)],
             "Tail2": [(X, 10)], "Tail3": [(X, 12)]})
    final = {"Root": [(Y, 16), (X, -10)], "Neck": [(X, -28)], "Head": [(X, -22)], "Jaw": [(X, -14)],
             "WingL": [(Y, -50), (Z, 25)], "WingR": [(Y, 50), (Z, -25)],
             "TipL": [(Y, -55)], "TipR": [(Y, 55)],
             "Tail1": [(X, 6)], "Tail2": [(X, 12)], "Tail3": [(X, 15)],
             "FrontL": [(X, -20)], "FrontR": [(X, -20)], "HindL": [(X, 15)], "HindR": [(X, 15)]}
    key(28, final)
    key(36, final)


for name, fn in (("Flight", flight), ("Attack", attack), ("Hit", hit), ("Death", death)):
    make_action(name, fn)

# pose base en reposo
for pb in rig.pose.bones:
    pb.rotation_quaternion = Quaternion()

# ---------------------------------------------------------------- informe y exportación
tris = sum(len(p.vertices) - 2 for p in skin.data.polygons)
bb = [skin.matrix_world @ Vector(c) for c in skin.bound_box]
mn = Vector((min(v.x for v in bb), min(v.y for v in bb), min(v.z for v in bb)))
mx = Vector((max(v.x for v in bb), max(v.y for v in bb), max(v.z for v in bb)))
print(f"TRIANGULOS {tris}")
print(f"CAJA min {tuple(round(c, 2) for c in mn)} max {tuple(round(c, 2) for c in mx)}")
print("HUESOS", BONES)
print("ACCIONES", [a.name for a in bpy.data.actions])

bpy.ops.wm.save_as_mainfile(filepath=str(OUT / "cobre_v2.blend"))
bpy.ops.object.select_all(action="DESELECT")
rig.select_set(True)
skin.select_set(True)
bpy.ops.export_scene.gltf(
    filepath=str(OUT / "cobre_v2.glb"),
    export_format="GLB",
    use_selection=True,
    export_yup=True,
    export_animations=True,
    export_animation_mode="ACTIONS",
    export_skins=True,
    export_apply=False,
)
print("EXPORTADO", OUT / "cobre_v2.glb")
