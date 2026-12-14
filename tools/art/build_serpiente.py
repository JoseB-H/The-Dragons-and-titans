"""Dragón serpiente «Tifón» (diseño propio), construido por código con Blender 5.3.

El original tenía más de treinta dragones de formas muy distintas: wyrms, dragones perro y
dragones serpiente orientales, entre otros. Cobre, Jade, Sentinela y Ónix comparten el cuerpo
alado de build_dragon_v3.py. Tifón es otra forma:
- cuerpo largo de serpiente (5,3 m), sin alas, que vuela ondulando;
- cuatro patas cortas con garras;
- cuernos de ciervo, bigotes largos y melena de fuego del cuello a la cola;
- penacho de cola;
- montura en el mismo sitio que los dragones alados (y = 0,30, z = 0,50), para que la jinete
  se siente igual (dragon_presentation.SADDLES).
Esqueleto de 19 huesos: Root, Spine (silla), Neck, Neck2, Head, Jaw, Tail1–Tail9 y las cuatro
patas. Animaciones horneadas a 30 fps con los nombres que usa el juego (Flight, Attack, Hit y
Death): una onda lateral que recorre el cuerpo de la cabeza a la cola, con la cabeza
estabilizada.
Ejes de diseño en Blender: X derecha, Y frente (cabeza en +Y), Z arriba.

Uso: python3 build_serpiente.py   (módulo bpy 5.3; OUT_DIR para cambiar la salida)
Salida: tifon.glb y tifon.blend. Sin recursos del original ni de terceros.
"""
import math
import os
from pathlib import Path

import bpy  # bpy primero: habilita bmesh y mathutils
import bmesh
import numpy as np
from mathutils import Matrix, Quaternion, Vector

OUT = Path(os.environ.get("OUT_DIR", Path(__file__).resolve().parent))
OUT.mkdir(parents=True, exist_ok=True)
np.random.seed(41)
TAG = "tifon"
# Oro con melena de fuego y cuernos de marfil (sRGB 0-255).
PAL = dict(scale=(214, 168, 70), edge=(140, 92, 30), light=(250, 220, 140),
           ventral=(250, 236, 200), line=(196, 160, 100), horn=(240, 230, 208),
           mane=(236, 84, 40), mane_tip=(255, 196, 90), eye=(255, 110, 40))

bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.render.fps = 30


def srgb(c):
    out = []
    for v in c:
        v = v / 255
        out.append(v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4)
    return (*out, 1.0)


def make_image(name, rgb, non_color=False):
    h, w, _ = rgb.shape
    img = bpy.data.images.new(name, width=w, height=h, alpha=True)
    rgba = np.ones((h, w, 4), dtype=np.float32)
    rgba[..., :3] = np.clip(rgb, 0, 1)
    img.pixels.foreach_set(rgba.ravel())
    img.pack()
    if non_color:
        img.colorspace_settings.name = "Non-Color"
    return img


def tex_scales(size, base, edge, light):
    """Escamas en teja, más pequeñas que las de los dragones alados (serpiente)."""
    y, x = np.mgrid[0:size, 0:size] / size
    rows = 26
    cell = 1 / rows
    ry = y / cell
    row = np.floor(ry)
    fx = (x / cell + 0.5 * (row % 2)) % 1.0
    fy = ry % 1.0
    d = np.sqrt((fx - 0.5) ** 2 + (fy * 0.9) ** 2)
    inside = np.clip(1 - d / 0.66, 0, 1)
    shade = np.clip(inside * 1.6, 0, 1) ** 0.5
    b, e, l = (np.array(c) / 255 for c in (base, edge, light))
    col = e[None, None] * (1 - shade[..., None]) + b[None, None] * shade[..., None]
    hi = np.clip((0.35 - np.abs(fy - 0.35)) * 3, 0, 1) * inside
    col = col + (l - b)[None, None] * (hi[..., None] * 0.5)
    return col + np.random.rand(size, size, 1) * 0.04 - 0.02


def tex_bands(size, base, line):
    y, _ = np.mgrid[0:size, 0:size] / size
    edge = np.clip(1 - ((y * 10) % 1.0) / 0.12, 0, 1)
    b, l = np.array(base) / 255, np.array(line) / 255
    return b[None, None] * (1 - edge[..., None]) + l[None, None] * edge[..., None] + np.random.rand(size, size, 1) * 0.03


def tex_flat(size, rgb, var=0.05, grad=0.0):
    y, _ = np.mgrid[0:size, 0:size] / size
    col = np.ones((size, size, 3)) * (np.array(rgb) / 255)
    col *= (1 - grad + grad * y)[..., None]
    return col + np.random.rand(size, size, 1) * var - var / 2


def normal_image(name, rgb, strength=3.0):
    height = rgb[..., :3].mean(axis=2)
    gy, gx = np.gradient(height)
    n = np.dstack([-gx * strength * height.shape[1] / 64, gy * strength * height.shape[0] / 64, np.ones_like(height)])
    n /= np.linalg.norm(n, axis=2, keepdims=True)
    return make_image(name, n * 0.5 + 0.5, non_color=True)


def material(name, image=None, color=(255, 255, 255), rough=0.55, metal=0.0, emit=0.0, normal=None):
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
    return m


SKIN_RGB = tex_scales(1024, PAL["scale"], PAL["edge"], PAL["light"])
MANE_RGB = tex_flat(128, PAL["mane"], 0.06, 0.6)
MAT = {
    "Skin": material("Skin", make_image(TAG + "_skin", SKIN_RGB), rough=0.45, metal=0.25,
                     normal=normal_image(TAG + "_skin_relief", SKIN_RGB)),
    "Ventral": material("Ventral", make_image(TAG + "_ventral", tex_bands(256, PAL["ventral"], PAL["line"]))),
    "Horn": material("Horn", make_image(TAG + "_horn", tex_flat(128, PAL["horn"], 0.04, 0.5)), rough=0.4),
    "Mane": material("Mane", make_image(TAG + "_mane", MANE_RGB), rough=0.7),
    "Claw": material("Claw", color=(58, 26, 22), rough=0.35),
    "Tooth": material("Tooth", color=(238, 228, 204), rough=0.3),
    "Saddle": material("Saddle", make_image(TAG + "_saddle", tex_flat(128, (36, 31, 30), 0.05)), rough=0.65),
    "Metal": material("Metal", color=(70, 66, 64), rough=0.3, metal=0.8),
    "Eye": material("Eye", color=PAL["eye"], emit=4.0),
}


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
    me = bpy.data.meshes.new(name)
    me.from_pydata([Vector(p) for p in points], edges, [])
    ob = new_obj(name, me)
    ob.modifiers.new("Skin", "SKIN")
    data = me.skin_vertices[0].data
    for i, r in enumerate(radii):
        data[i].radius = r if isinstance(r, tuple) else (r, r)
    data[0].use_root = True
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
    base, tip = Vector(base), Vector(tip)
    d = tip - base
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=True, segments=seg, radius1=r, radius2=0.0, depth=d.length)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    ob = new_obj(name, me)
    rot = Vector((0, 0, 1)).rotation_difference(d.normalized())
    ob.matrix_world = Matrix.Translation((base + tip) / 2) @ rot.to_matrix().to_4x4()
    ob.data.materials.append(MAT[mat])
    return ob


def curved(name, pts, r0, mat="Horn", taper=0.8, r_min=0.005):
    radii = [max(r0 * (1 - i / (len(pts) - 1)) ** taper, r_min) for i in range(len(pts))]
    return skin_tube(name, pts, [(i, i + 1) for i in range(len(pts) - 1)], radii, subsurf=1, mat=mat)


def sphere(name, at, r, mat, scale=(1, 1, 1)):
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=10, v_segments=6, radius=r)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    ob = new_obj(name, me)
    ob.location = at
    ob.scale = scale
    ob.data.materials.append(MAT[mat])
    for poly in ob.data.polygons:
        poly.use_smooth = True
    return ob


# ---------------------------------------------------------------- cuerpo
# Columna de la punta de la cola a la nariz: (y, z, radio ancho, radio alto).
SPINE = [(-3.25, 0.10, 0.015, 0.015), (-2.85, 0.11, 0.05, 0.05), (-2.42, 0.12, 0.085, 0.08),
         (-1.98, 0.14, 0.115, 0.105), (-1.52, 0.16, 0.14, 0.13), (-1.05, 0.18, 0.165, 0.15),
         (-0.58, 0.20, 0.185, 0.17), (-0.10, 0.22, 0.20, 0.18), (0.30, 0.25, 0.21, 0.19),
         (0.70, 0.29, 0.20, 0.18), (1.05, 0.34, 0.17, 0.16), (1.36, 0.39, 0.16, 0.15),
         (1.62, 0.39, 0.15, 0.13), (1.86, 0.34, 0.10, 0.085), (2.06, 0.31, 0.06, 0.05)]
pts = [(0, y, z) for y, z, _, _ in SPINE]
rad = [(w, h) for _, _, w, h in SPINE]
edges = [(i, i + 1) for i in range(len(pts) - 1)]
CHEST, HIPS = 9, 5


def add_branch(start, chain):
    for p, r in chain:
        pts.append(p)
        rad.append(r)
        edges.append((start, len(pts) - 1))
        start = len(pts) - 1
    return start


for s in (-1, 1):
    add_branch(CHEST, [((s * 0.17, 0.72, 0.20), (0.07, 0.07)), ((s * 0.27, 0.80, 0.04), (0.055, 0.055)),
                       ((s * 0.29, 0.92, -0.04), (0.045, 0.04))])
    add_branch(HIPS, [((s * 0.15, -1.02, 0.10), (0.065, 0.065)), ((s * 0.25, -1.12, -0.04), (0.05, 0.05)),
                      ((s * 0.27, -1.00, -0.12), (0.04, 0.035))])

body = skin_tube("Body", pts, edges, rad, subsurf=2)
for poly in body.data.polygons:
    c = poly.center
    if poly.normal.z < -0.45 and -2.9 < c.y < 1.95 and abs(c.x) < 0.2:
        poly.material_index = 1
body.data.materials.append(MAT["Ventral"])
parts = [body]

# garras
for s in (-1, 1):
    for key_name, (x0, y0, z0) in (("Front", (0.29, 0.92, -0.04)), ("Hind", (0.27, -1.00, -0.12))):
        for k in range(3):
            ox = s * x0 + (k - 1) * 0.03
            parts.append(cone(f"Claw{key_name}{'L' if s < 0 else 'R'}{k}", (ox, y0 + 0.01, z0 - 0.01),
                              (ox, y0 + 0.08, z0 - 0.07), 0.016, "Claw", 6))

# cabeza: cuernos de ciervo, bigotes, ojos, dientes y barba
for s in (-1, 1):
    side = "L" if s < 0 else "R"
    beam = [(s * 0.07, 1.48, 0.50), (s * 0.14, 1.38, 0.68), (s * 0.20, 1.24, 0.82), (s * 0.24, 1.08, 0.90), (s * 0.25, 0.94, 0.92)]
    parts.append(curved(f"Antler{side}", beam, 0.045))
    for k, (i, up, back) in enumerate(((1, 0.16, -0.02), (2, 0.14, 0.05), (3, 0.10, 0.06))):
        a = Vector(beam[i])
        parts.append(curved(f"AntlerTine{side}{k}", [a, a + Vector((s * 0.05, 0.04 - back * 0.5, up * 0.6)), a + Vector((s * 0.08, 0.06 - back, up))], 0.022))
    # bigotes: nacen en el hocico y caen hacia atrás ondulando
    root = Vector((s * 0.06, 1.98, 0.29))
    whisker = [root + Vector((s * 0.10 * t + s * 0.03 * math.sin(t * 5), -0.75 * t, -0.18 * t + 0.06 * math.sin(t * 6))) for t in np.linspace(0, 1, 7)]
    parts.append(curved(f"Whisker{side}", whisker, 0.014, taper=0.6, r_min=0.004))
    parts.append(sphere(f"Eye{side}", (s * 0.095, 1.68, 0.44), 0.028, "Eye"))
    parts.append(cone(f"Brow{side}", (s * 0.07, 1.74, 0.46), (s * 0.14, 1.60, 0.50), 0.025, "Horn", 6))
    for k in range(6):
        t = k / 5
        y = 1.72 + t * 0.30
        x = s * (0.075 - 0.035 * t)
        parts.append(cone(f"ToothUp{side}{k}", (x, y, 0.28 - 0.02 * t), (x, y + 0.01, 0.24 - 0.02 * t), 0.01, "Tooth", 5))
parts.append(cone("Beard", (0, 1.80, 0.22), (0, 1.62, 0.02), 0.06, "Mane", 6))

# melena de fuego: mechones a lo largo del lomo, más largos en la nuca, libres en la silla
MANE_LINE = [(1.50, 0.52, 0.22), (1.32, 0.53, 0.24), (1.14, 0.49, 0.22), (0.96, 0.46, 0.18), (0.80, 0.44, 0.15),
             (-0.20, 0.40, 0.11), (-0.55, 0.38, 0.11), (-0.95, 0.34, 0.10), (-1.35, 0.30, 0.09),
             (-1.75, 0.26, 0.08), (-2.15, 0.22, 0.07), (-2.55, 0.18, 0.06), (-2.90, 0.15, 0.05)]
for i, (y, z, h) in enumerate(MANE_LINE):
    for s in (-0.5, 0.5):
        tip = (s * 0.10, y - h * 0.9, z + h * 0.8)
        parts.append(cone(f"Mane{i}{'L' if s < 0 else 'R'}", (s * 0.04, y, z - 0.04), tip, h * 0.32, "Mane", 5))
# penacho de la cola: abanico de mechones
for k in range(7):
    a = (k - 3) * 0.32
    parts.append(cone(f"TailTuft{k}", (0, -3.12, 0.10), (math.sin(a) * 0.22, -3.52, 0.10 + math.cos(a) * 0.12), 0.05, "Mane", 5))
# mechones en los codos
for s in (-1, 1):
    side = "L" if s < 0 else "R"
    parts.append(cone(f"ElbowTuft{side}", (s * 0.27, 0.80, 0.06), (s * 0.36, 0.62, 0.02), 0.035, "Mane", 5))
    parts.append(cone(f"HockTuft{side}", (s * 0.25, -1.12, -0.04), (s * 0.34, -1.30, -0.06), 0.03, "Mane", 5))

# montura (mismo sitio que en los dragones alados) y dos correas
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
for j, y in enumerate((0.16, 0.44)):
    bm = bmesh.new()
    ring_a, ring_b = [], []
    for k in range(24):
        a = 2 * math.pi * k / 24
        x, z = 0.225 * math.cos(a), 0.27 + 0.235 * math.sin(a)
        ring_a.append(bm.verts.new((x, y, z)))
        ring_b.append(bm.verts.new((x, y + 0.05, z)))
    for k in range(24):
        n = (k + 1) % 24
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

# UV del resto
for ob in parts:
    bpy.context.view_layer.objects.active = ob
    for o in bpy.context.selected_objects:
        o.select_set(False)
    ob.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(66), island_margin=0.01, scale_to_bounds=False)
    bpy.ops.object.mode_set(mode="OBJECT")
    if ob.name == "Body":
        for d in ob.data.uv_layers.active.data:
            d.uv = d.uv * 4.0

# ---------------------------------------------------------------- esqueleto
arm_data = bpy.data.armatures.new("TifonRig")
rig = new_obj("TifonRig", arm_data)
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


def at(y):
    """Punto del eje del cuerpo a la altura y (interpolado en SPINE)."""
    for (y0, z0, _, _), (y1, z1, _, _) in zip(SPINE[:-1], SPINE[1:]):
        if y0 <= y <= y1:
            t = (y - y0) / (y1 - y0)
            return (0, y, z0 + (z1 - z0) * t)
    return (0, y, SPINE[-1][1])


bone("Root", at(-0.10), at(0.10))
bone("Spine", at(0.10), at(0.70), "Root", True)
bone("Neck", at(0.70), at(1.05), "Spine", True)
bone("Neck2", at(1.05), at(1.36), "Neck", True)
bone("Head", at(1.36), (0, 2.08, 0.31), "Neck2", True)
bone("Jaw", (0, 1.55, 0.30), (0, 2.0, 0.24), "Head")
TAIL_Y = [-0.10, -0.45, -0.82, -1.20, -1.58, -1.96, -2.34, -2.70, -3.02, -3.30]
TAILS = [f"Tail{i + 1}" for i in range(len(TAIL_Y) - 1)]
for i, name in enumerate(TAILS):
    bone(name, at(TAIL_Y[i]), at(TAIL_Y[i + 1]), "Root" if i == 0 else TAILS[i - 1], i > 0)
for s, side in ((-1, "L"), (1, "R")):
    bone("Front" + side, (s * 0.15, 0.72, 0.20), (s * 0.29, 0.92, -0.04), "Spine")
    bone("Hind" + side, (s * 0.13, -1.02, 0.12), (s * 0.27, -1.00, -0.12), "Root")
bpy.ops.object.mode_set(mode="OBJECT")

BONES = [b.name for b in arm_data.bones]
SEG = {b.name: (b.head_local.copy(), b.tail_local.copy()) for b in arm_data.bones}
CHAIN = ["Neck2", "Neck", "Spine", "Root"] + TAILS


def seg_dist(p, a, b):
    ab = b - a
    t = max(0.0, min(1.0, (p - a).dot(ab) / ab.length_squared))
    return (p - (a + ab * t)).length


def candidates(name, co):
    side = "L" if co.x < 0 else "R"
    if name.startswith(("Antler", "Whisker", "Eye", "Brow", "ToothUp")):
        return ["Head"]
    if name == "Beard":
        return ["Jaw"]
    if name.startswith(("Saddle", "Strap")):
        return ["Spine"]
    if name.startswith("ClawFront") or name.startswith("ElbowTuft"):
        return ["Front" + side]
    if name.startswith("ClawHind") or name.startswith("HockTuft"):
        return ["Hind" + side]
    if name.startswith("TailTuft"):
        return [TAILS[-1]]
    if name.startswith("Mane"):
        return ["Head"] + CHAIN
    # cuerpo y patas
    if co.z < 0.12 and abs(co.x) > 0.17:
        if 0.6 < co.y < 1.0:
            return ["Front" + side, "Spine"]
        if -1.2 < co.y < -0.9:
            return ["Hind" + side, TAILS[2]]
    if co.y > 1.50 and co.z < 0.29:
        return ["Jaw", "Head"]
    return ["Head"] + CHAIN


for ob in parts:
    vg = {n: ob.vertex_groups.new(name=n) for n in BONES}
    for v in ob.data.vertices:
        co = ob.matrix_world @ v.co
        ws = []
        for n in candidates(ob.name, co):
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
skin.name = "TifonSkin"
skin.data.name = "TifonSkin"
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
mod = skin.modifiers.new("Armature", "ARMATURE")
mod.object = rig
skin.parent = rig

# ---------------------------------------------------------------- animaciones
rest = {b.name: b.matrix_local.to_3x3() for b in arm_data.bones}
X, Y, Z = (1, 0, 0), (0, 1, 0), (0, 0, 1)


def rot_world(bname, axis, deg):
    R = Quaternion(Vector(axis).normalized(), math.radians(deg)).to_matrix()
    M = rest[bname]
    return (M.inverted() @ R @ M).to_quaternion()


def key(frame, poses):
    for bname in BONES:
        pb = rig.pose.bones[bname]
        pb.rotation_mode = "QUATERNION"
        q = Quaternion()
        for axis, deg in poses.get(bname, []):
            q = rot_world(bname, axis, deg) @ q
        pb.rotation_quaternion = q
        pb.keyframe_insert("rotation_quaternion", frame=frame)


rig.animation_data_create()


def make_action(name, builder):
    act = bpy.data.actions.new(name)
    act.use_fake_user = True
    rig.animation_data.action = act
    builder()
    rig.animation_data.action = None
    return act


def smooth(t):
    t = max(0.0, min(1.0, t))
    return t * t * (3 - 2 * t)


def legs(pose, swing):
    for s, side in ((1, "L"), (-1, "R")):
        pose["Front" + side] = [(X, 18 + swing * s)]
        pose["Hind" + side] = [(X, -16 - swing * s)]


FLIGHT_FRAMES = 45


def flight():
    """Onda lateral de 1,5 s que va de la cabeza a la cola, más amplia hacia la punta; una
    ondulación vertical suave; la cabeza compensa el giro para mirar al frente."""
    n = FLIGHT_FRAMES
    for f in range(n + 1):
        cyc = 2 * math.pi * (f % n) / n
        pose = {}
        pose["Root"] = [(Z, 8 * math.sin(cyc - 1.6)), (X, 2 * math.sin(2 * cyc))]
        pose["Spine"] = [(Z, 5 * math.sin(cyc - 1.0))]
        pose["Neck"] = [(Z, 6 * math.sin(cyc - 0.5)), (X, 2.5 * math.sin(2 * cyc + 0.6))]
        pose["Neck2"] = [(Z, 5 * math.sin(cyc - 0.1))]
        pose["Head"] = [(Z, -9 * math.sin(cyc - 0.3)), (X, -2 * math.sin(2 * cyc + 0.9))]
        pose["Jaw"] = [(X, -2 - 2 * (1 + math.sin(cyc)) * 0.5)]
        for i, tail in enumerate(TAILS):
            pose[tail] = [(Z, (10 + 2.8 * i) * math.sin(cyc - 2.1 - 0.62 * i)), (X, (2 + 1.0 * i) * math.sin(2 * cyc - 0.5 * i))]
        legs(pose, 10 * math.sin(cyc))
        key(f, pose)


def blend(poses, frame):
    keys = sorted(poses)
    if frame <= keys[0]:
        return poses[keys[0]]
    for f0, f1 in zip(keys[:-1], keys[1:]):
        if f0 <= frame <= f1:
            t = smooth((frame - f0) / (f1 - f0))
            a, b = poses[f0], poses[f1]
            out = {}
            for name in set(a) | set(b):
                ra = {ax: d for ax, d in a.get(name, [])}
                rb = {ax: d for ax, d in b.get(name, [])}
                out[name] = [(ax, ra.get(ax, 0.0) * (1 - t) + rb.get(ax, 0.0) * t) for ax in (X, Y, Z)]
            return out
    return poses[keys[-1]]


def attack():
    """Aliento: el cuello se recoge en S, la cabeza sale disparada con la boca abierta."""
    windup = {"Spine": [(X, 6)], "Neck": [(X, 20), (Z, 10)], "Neck2": [(X, 14), (Z, -14)], "Head": [(X, 8)], "Jaw": [(X, -6)]}
    strike = {"Spine": [(X, -5)], "Neck": [(X, -14)], "Neck2": [(X, -10)], "Head": [(X, -12)], "Jaw": [(X, -36)]}
    recoil = {"Neck": [(X, 5)], "Neck2": [(X, 3)], "Head": [(X, 3)], "Jaw": [(X, -12)]}
    for i, tail in enumerate(TAILS):
        windup[tail] = [(Z, (-3 - i) * (1 if i % 2 else -1))]
        strike[tail] = [(Z, 4 + 2.5 * i)]
        recoil[tail] = [(Z, -2 - i * 0.8)]
    keys = {0: {}, 6: windup, 10: strike, 14: recoil, 20: {}}
    for f in range(21):
        key(f, blend(keys, f))


def hit():
    """Impacto: el cuerpo se dobla como un látigo y se amortigua."""
    impulse = {"Root": [(Y, 10), (Z, 8)], "Spine": [(Z, -10)], "Neck": [(X, 14), (Z, 10)], "Neck2": [(Z, 8)],
               "Head": [(Z, 14), (X, 6)], "Jaw": [(X, -14)]}
    for i, tail in enumerate(TAILS):
        impulse[tail] = [(Z, -6 - 2.5 * i)]
    n = 14
    for f in range(n + 1):
        t = f / n
        k = math.exp(-4.2 * t) * math.cos(2 * math.pi * 1.6 * t) if f < n else 0.0
        key(f, {b: [(ax, d * k) for ax, d in rots] for b, rots in impulse.items()})


def death():
    """Muerte: el cuerpo se enrosca en espiral, gira sobre sí mismo y la cabeza cae."""
    n = 48
    for f in range(n + 1):
        e = smooth(min(f / 36, 1.0))
        thrash = math.sin(f * 0.8) * (1 - e) * 8
        pose = {"Root": [(Y, 80 * e), (X, -12 * e)], "Spine": [(Z, 18 * e + thrash)],
                "Neck": [(X, -20 * e), (Z, 14 * e)], "Neck2": [(X, -16 * e)], "Head": [(X, -22 * e), (Z, 10 * e)],
                "Jaw": [(X, -18 * e)]}
        for i, tail in enumerate(TAILS):
            pose[tail] = [(Z, (16 + 2 * i) * e - thrash * 0.5), (X, 3 * e)]
        legs(pose, -10 * e)
        key(f, pose)


for name, fn in (("Flight", flight), ("Attack", attack), ("Hit", hit), ("Death", death)):
    make_action(name, fn)
for pb in rig.pose.bones:
    pb.rotation_quaternion = Quaternion()

# ---------------------------------------------------------------- informe y exportación
tris = sum(len(p.vertices) - 2 for p in skin.data.polygons)
bb = [skin.matrix_world @ Vector(c) for c in skin.bound_box]
print("TRIANGULOS", tris)
print("CAJA", [round(min(v[i] for v in bb), 2) for i in range(3)], [round(max(v[i] for v in bb), 2) for i in range(3)])
print("HUESOS", BONES)
print("ACCIONES", [a.name for a in bpy.data.actions])
bpy.ops.wm.save_as_mainfile(filepath=str(OUT / "tifon.blend"))
bpy.ops.object.select_all(action="DESELECT")
rig.select_set(True)
skin.select_set(True)
bpy.ops.export_scene.gltf(filepath=str(OUT / "tifon.glb"), export_format="GLB", use_selection=True, export_yup=True,
                          export_animations=True, export_animation_mode="ACTIONS", export_skins=True, export_apply=False)
print("EXPORTADO", OUT / "tifon.glb")
