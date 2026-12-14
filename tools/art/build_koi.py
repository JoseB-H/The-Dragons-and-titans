"""Dragón koi «Carpa» (diseño propio), construido por código con Blender 5.3.

Según la reseña de PC Gamer, el original tenía hasta dragones koi japoneses. Carpa es un
dragón pez:
- cuerpo grueso de carpa con escamas blancas y manchas naranja y negras;
- grandes aletas pectorales que baten como alas: sus huesos se llaman WingL/R y TipL/R, para
  que las estelas de las puntas (wing_trails.gd) funcionen igual que en los dragones alados;
- aleta dorsal, aleta caudal en abanico, bigotes y dos cuernos cortos;
- montura en el mismo sitio que los demás (y = 0,30, z = 0,50).
Esqueleto de 16 huesos y animaciones Flight (nado: ondulación del cuerpo, aletas que baten y
cola que barre), Attack, Hit y Death.
Ejes de diseño en Blender: X derecha, Y frente (cabeza en +Y), Z arriba.

Uso: python3 build_koi.py   (módulo bpy 5.3; OUT_DIR para cambiar la salida)
Salida: carpa.glb y carpa.blend. Sin recursos del original ni de terceros.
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
np.random.seed(53)
TAG = "carpa"
# Koi: blanco nacarado con manchas naranja y negras, aletas naranja translúcido (sRGB 0-255).
PAL = dict(scale=(236, 232, 222), edge=(176, 168, 156), light=(255, 252, 244),
           ventral=(250, 246, 236), line=(214, 204, 190), horn=(250, 210, 120),
           mane=(246, 118, 40), mane_tip=(255, 190, 120), eye=(30, 20, 20),
           patch=(238, 96, 28), spot=(26, 22, 26))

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


def tex_koi(size):
    """Escamas blancas con grandes manchas naranja y algunas negras, como una carpa koi."""
    col = tex_scales(size, PAL["scale"], PAL["edge"], PAL["light"])
    y, x = np.mgrid[0:size, 0:size] / size
    for color, count, r0, r1 in ((PAL["patch"], 9, 0.08, 0.16), (PAL["spot"], 7, 0.025, 0.05)):
        c = np.array(color) / 255
        for _ in range(count):
            cx, cy = np.random.rand(2)
            r = np.random.uniform(r0, r1)
            # mancha irregular: distancia deformada por una onda
            ang = np.arctan2(y - cy, x - cx)
            d = np.sqrt((x - cx) ** 2 + (y - cy) ** 2) * (1 + 0.25 * np.sin(ang * 3 + cx * 9))
            m = np.clip((r - d) / (r * 0.25), 0, 1)[..., None]
            shade = col.mean(axis=2, keepdims=True) / 0.9
            col = col * (1 - m) + c * shade * m
    return col


def tex_fin(size):
    """Aleta: naranja que se aclara hacia el borde, con radios finos."""
    y, x = np.mgrid[0:size, 0:size] / size
    base, tip = np.array(PAL["mane"]) / 255, np.array(PAL["mane_tip"]) / 255
    col = base[None, None] * (1 - y[..., None]) + tip[None, None] * y[..., None]
    rays = np.clip(1 - np.abs(((x * 14) % 1.0) - 0.5) / 0.08, 0, 1)[..., None]
    return col * (1 - rays * 0.25) + np.random.rand(size, size, 1) * 0.03


SKIN_RGB = tex_koi(1024)
MANE_RGB = tex_fin(256)
MAT = {
    "Skin": material("Skin", make_image(TAG + "_skin", SKIN_RGB), rough=0.45, metal=0.25,
                     normal=normal_image(TAG + "_skin_relief", SKIN_RGB)),
    "Ventral": material("Ventral", make_image(TAG + "_ventral", tex_bands(256, PAL["ventral"], PAL["line"]))),
    "Horn": material("Horn", make_image(TAG + "_horn", tex_flat(128, PAL["horn"], 0.04, 0.5)), rough=0.4),
    "Fin": material("Fin", make_image(TAG + "_fin", MANE_RGB), rough=0.6, emit=0.0),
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
# Columna de la cola a la nariz: (y, z, radio ancho, radio alto). Carpa gruesa y corta.
# El lomo queda a 0,49 m bajo la silla (0,465-0,535): la jinete se sienta como en los demás.
SPINE = [(-2.35, 0.16, 0.03, 0.05), (-2.05, 0.16, 0.07, 0.10), (-1.70, 0.16, 0.12, 0.16),
         (-1.30, 0.16, 0.18, 0.22), (-0.85, 0.16, 0.24, 0.27), (-0.40, 0.17, 0.29, 0.31),
         (0.05, 0.17, 0.31, 0.32), (0.45, 0.18, 0.30, 0.31), (0.85, 0.23, 0.27, 0.28),
         (1.20, 0.30, 0.23, 0.24), (1.50, 0.31, 0.18, 0.19), (1.75, 0.30, 0.12, 0.12), (1.92, 0.28, 0.06, 0.06)]
pts = [(0, y, z) for y, z, _, _ in SPINE]
rad = [(w, h) for _, _, w, h in SPINE]
edges = [(i, i + 1) for i in range(len(pts) - 1)]
body = skin_tube("Body", pts, edges, rad, subsurf=2)
for poly in body.data.polygons:
    c = poly.center
    if poly.normal.z < -0.5 and -2.0 < c.y < 1.8:
        poly.material_index = 1
body.data.materials.append(MAT["Ventral"])
parts = [body]


def fin(name, outline, thickness=0.012):
    """Aleta plana: contorno relleno, subdividido y con algo de grosor."""
    bm = bmesh.new()
    vs = [bm.verts.new(Vector(p)) for p in outline]
    es = [bm.edges.new((vs[i], vs[(i + 1) % len(vs)])) for i in range(len(vs))]
    bmesh.ops.triangle_fill(bm, use_beauty=True, use_dissolve=False, edges=es)
    bmesh.ops.subdivide_edges(bm, edges=bm.edges[:], cuts=2, use_grid_fill=True)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    ob = new_obj(name, me)
    sol = ob.modifiers.new("Thick", "SOLIDIFY")
    sol.thickness = thickness
    apply_all(ob)
    ob.data.materials.append(MAT["Fin"])
    return ob


# aletas pectorales (las «alas»): de la base en el pecho a una punta ancha y festoneada
WING = {}
for s, side in ((-1, "L"), (1, "R")):
    root = Vector((s * 0.26, 0.55, 0.15))
    tip = Vector((s * 1.55, 0.35, 0.19))
    trail = Vector((s * 1.20, -0.25, 0.15))
    back = Vector((s * 0.28, 0.05, 0.13))
    outline = [root, root.lerp(tip, 0.5) + Vector((0, 0.18, 0.02)), tip]
    for k in range(1, 5):
        t = k / 5
        p = tip.lerp(trail, t)
        outline.append(p + Vector((0, 0.06 * (1 if k % 2 else -1), 0)))
    outline += [trail, trail.lerp(back, 0.5) + Vector((0, -0.05, 0)), back]
    parts.append(fin(f"PecFin{side}", [tuple(p) for p in outline]))
    WING[side] = dict(root=root, mid=root.lerp(tip, 0.45), tip=tip)
    # aletas pélvicas, pequeñas, bajo el vientre
    parts.append(fin(f"PelvFin{side}", [(s * 0.16, -0.70, 0.02), (s * 0.55, -0.95, -0.12), (s * 0.40, -1.15, -0.10), (s * 0.15, -1.00, 0.0)]))
# aleta dorsal: cresta alta que se acaba antes de la silla
parts.append(fin("DorsalFin", [(0, -1.55, 0.32), (0, -1.10, 0.68), (0, -0.55, 0.76), (0, -0.20, 0.58), (0, -0.12, 0.45), (0, -0.40, 0.45), (0, -1.10, 0.40)]))
# aleta caudal: abanico de dos lóbulos festoneados
tail_outline = [(0, -2.25, 0.16), (0.10, -2.55, 0.62), (0.05, -2.95, 0.85), (0, -3.05, 0.55), (0, -2.85, 0.20),
                (0, -3.05, -0.15), (0.05, -2.95, -0.45), (0.10, -2.55, -0.28)]
parts.append(fin("TailFin", tail_outline, 0.016))

# cabeza: ojos, bigotes, cuernos cortos y labios
for s, side in ((-1, "L"), (1, "R")):
    parts.append(sphere(f"Eye{side}", (s * 0.15, 1.55, 0.40), 0.045, "Eye"))
    root = Vector((s * 0.07, 1.86, 0.25))
    whisker = [root + Vector((s * 0.12 * t, -0.55 * t, -0.20 * t + 0.07 * math.sin(t * 7))) for t in np.linspace(0, 1, 7)]
    parts.append(curved(f"Whisker{side}", whisker, 0.016, mat="Horn", taper=0.6, r_min=0.004))
    parts.append(curved(f"Horn{side}", [(s * 0.09, 1.42, 0.48), (s * 0.15, 1.30, 0.62), (s * 0.18, 1.14, 0.70)], 0.045))
    parts.append(curved(f"Gill{side}", [(s * 0.22, 1.20, 0.40), (s * 0.25, 1.15, 0.25), (s * 0.23, 1.18, 0.12)], 0.02, mat="Ventral"))
parts.append(curved("Lip", [(-0.06, 1.90, 0.24), (0, 1.94, 0.22), (0.06, 1.90, 0.24)], 0.025, mat="Ventral"))

# montura y correas (mismo sitio que los demás dragones)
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
        x, z = 0.325 * math.cos(a), 0.175 + 0.33 * math.sin(a)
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
            d.uv = d.uv * 1.6

# ---------------------------------------------------------------- esqueleto
arm_data = bpy.data.armatures.new("CarpaRig")
rig = new_obj("CarpaRig", arm_data)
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


bone("Root", (0, -0.40, 0.17), (0, 0.10, 0.17))
bone("Spine", (0, 0.10, 0.17), (0, 0.85, 0.23), "Root", True)
bone("Neck", (0, 0.85, 0.23), (0, 1.20, 0.30), "Spine", True)
bone("Head", (0, 1.20, 0.30), (0, 1.95, 0.27), "Neck", True)
bone("Jaw", (0, 1.55, 0.24), (0, 1.94, 0.22), "Head")
TAIL_Y = [-0.40, -0.85, -1.30, -1.70, -2.10, -2.60, -3.05]
TAILS = [f"Tail{i + 1}" for i in range(len(TAIL_Y) - 1)]
for i, name in enumerate(TAILS):
    bone(name, (0, TAIL_Y[i], 0.17), (0, TAIL_Y[i + 1], 0.16), "Root" if i == 0 else TAILS[i - 1], i > 0)
for side in ("L", "R"):
    w = WING[side]
    bone("Wing" + side, w["root"], w["mid"], "Spine")
    bone("Tip" + side, w["mid"], w["tip"], "Wing" + side, True)
bpy.ops.object.mode_set(mode="OBJECT")

BONES = [b.name for b in arm_data.bones]
SEG = {b.name: (b.head_local.copy(), b.tail_local.copy()) for b in arm_data.bones}
CHAIN = ["Neck", "Spine", "Root"] + TAILS


def seg_dist(p, a, b):
    ab = b - a
    t = max(0.0, min(1.0, (p - a).dot(ab) / ab.length_squared))
    return (p - (a + ab * t)).length


def candidates(name, co):
    side = "L" if co.x < 0 else "R"
    if name.startswith(("Eye", "Whisker", "Horn", "Gill")):
        return ["Head"]
    if name == "Lip":
        return ["Jaw", "Head"]
    if name.startswith(("Saddle", "Strap")):
        return ["Spine"]
    if name.startswith("PecFin"):
        return ["Spine", "Wing" + side, "Tip" + side]
    if name.startswith("PelvFin"):
        return ["Root", TAILS[0], TAILS[1]]
    if name == "DorsalFin":
        return ["Root"] + TAILS[:3]
    if name == "TailFin":
        return TAILS[-2:]
    if co.y > 1.55 and co.z < 0.26:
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
skin.name = "CarpaSkin"
skin.data.name = "CarpaSkin"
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


def fins(pose, beat, sweep=0.0):
    """Aletas pectorales: Y+ sube la izquierda (la derecha en espejo); la punta va con retraso."""
    for side, m in (("L", 1.0), ("R", -1.0)):
        pose["Wing" + side] = [(Y, m * 30 * beat), (Z, m * sweep)]
        pose["Tip" + side] = [(Y, m * 18 * beat)]


FLIGHT_FRAMES = 48


def flight():
    """Nado de 1,6 s: la cola barre de lado a lado con más amplitud hacia la aleta, el cuerpo
    acompaña poco, la cabeza se mantiene al frente y las aletas pectorales baten despacio."""
    n = FLIGHT_FRAMES
    for f in range(n + 1):
        cyc = 2 * math.pi * (f % n) / n
        pose = {"Root": [(Z, 4 * math.sin(cyc - 1.2)), (X, 2 * math.sin(2 * cyc))],
                "Spine": [(Z, -3 * math.sin(cyc - 0.6))],
                "Neck": [(Z, -2 * math.sin(cyc - 0.2))],
                "Head": [(Z, -3 * math.sin(cyc)), (X, -1.5 * math.sin(2 * cyc + 0.5))],
                "Jaw": [(X, -3 - 3 * (1 + math.sin(2 * cyc)) * 0.5)]}
        for i, tail in enumerate(TAILS):
            pose[tail] = [(Z, (6 + 4.5 * i) * math.sin(cyc - 1.6 - 0.7 * i))]
        fins(pose, math.sin(cyc), 8 * math.sin(cyc - 1.2))
        pose["TipL"].append((Y, 10 * math.sin(cyc - 0.9)))
        pose["TipR"].append((Y, -10 * math.sin(cyc - 0.9)))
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
    """Aliento: arquea el cuerpo, abre la boca y escupe con un coletazo."""
    windup, strike, recoil = {}, {}, {}
    windup.update({"Spine": [(X, 6)], "Neck": [(X, 10)], "Head": [(X, 8)], "Jaw": [(X, -8)]})
    strike.update({"Spine": [(X, -5)], "Neck": [(X, -8)], "Head": [(X, -10)], "Jaw": [(X, -32)]})
    recoil.update({"Neck": [(X, 3)], "Head": [(X, 3)], "Jaw": [(X, -10)]})
    fins(windup, 0.8)
    fins(strike, -0.9)
    fins(recoil, 0.2)
    for i, tail in enumerate(TAILS):
        windup[tail] = [(Z, -(4 + 3 * i))]
        strike[tail] = [(Z, 6 + 5 * i)]
        recoil[tail] = [(Z, -2 - i)]
    keys = {0: {}, 6: windup, 10: strike, 14: recoil, 20: {}}
    for f in range(21):
        key(f, blend(keys, f))


def hit():
    impulse = {"Root": [(Y, 12), (Z, 6)], "Spine": [(Z, -8)], "Neck": [(X, 10)], "Head": [(Z, 12), (X, 6)], "Jaw": [(X, -12)]}
    fins(impulse, -0.6, 10)
    for i, tail in enumerate(TAILS):
        impulse[tail] = [(Z, -6 - 3 * i)]
    n = 14
    for f in range(n + 1):
        t = f / n
        k = math.exp(-4.2 * t) * math.cos(2 * math.pi * 1.6 * t) if f < n else 0.0
        key(f, {b: [(ax, d * k) for ax, d in rots] for b, rots in impulse.items()})


def death():
    """Muerte: se vuelve panza arriba, la cola se curva y las aletas caen."""
    n = 48
    for f in range(n + 1):
        e = smooth(min(f / 36, 1.0))
        flutter = math.sin(f * 0.9) * (1 - e) * 10
        pose = {"Root": [(Y, 150 * e), (X, -10 * e)], "Neck": [(X, -12 * e)], "Head": [(X, -14 * e)], "Jaw": [(X, -20 * e)]}
        fins(pose, -0.8 * e + flutter / 30, 12 * e)
        for i, tail in enumerate(TAILS):
            pose[tail] = [(Z, (10 + 3 * i) * e), (X, 4 * e)]
        key(f, pose)


for name, fn in (("Flight", flight), ("Attack", attack), ("Hit", hit), ("Death", death)):
    make_action(name, fn)
for pb in rig.pose.bones:
    pb.rotation_quaternion = Quaternion()

tris = sum(len(p.vertices) - 2 for p in skin.data.polygons)
bb = [skin.matrix_world @ Vector(c) for c in skin.bound_box]
print("TRIANGULOS", tris)
print("CAJA", [round(min(v[i] for v in bb), 2) for i in range(3)], [round(max(v[i] for v in bb), 2) for i in range(3)])
print("HUESOS", BONES)
print("PUNTA", {s: round((WING[s]["tip"] - WING[s]["mid"]).length, 3) for s in WING})
bpy.ops.wm.save_as_mainfile(filepath=str(OUT / "carpa.blend"))
bpy.ops.object.select_all(action="DESELECT")
rig.select_set(True)
skin.select_set(True)
bpy.ops.export_scene.gltf(filepath=str(OUT / "carpa.glb"), export_format="GLB", use_selection=True, export_yup=True,
                          export_animations=True, export_animation_mode="ACTIONS", export_skins=True, export_apply=False)
print("EXPORTADO", OUT / "carpa.glb")
