"""Titán de piedra (gólem con grietas de runa) para Dragons and Titans.

Modelo original del proyecto, generado con código en Blender 5.3 (módulo bpy).
No usa recursos de terceros. Piezas de roca rígidas, cada una unida a un hueso;
material «Rune» aparte para teñir las runas por equipo en Godot.

Uso: python3 build_titan.py [stone|demon|seraph]
  stone  (por defecto) → titan.glb: gólem de piedra con grietas de runa.
  demon  → titan_demon.glb: piel rojiza, cuernos grandes y alas de murciélago.
  seraph → titan_seraph.glb: mármol pálido con oro, alas de plumas y halo.
Escribe el .glb y el .blend junto al script, o en OUT_DIR.
Movimiento v2 (diciembre de 2026): claves en cada fotograma a 30 fps, con hundimiento
de cadera al pisar, retrasos en brazos, temblor del golpe y alas con hueso propio.
Ejes de Blender: Z arriba, +Y al frente (el exportador lo convierte en -Z, el frente de Godot).
Origen en el suelo, entre los pies. Altura aproximada: 3,2 m.
"""
import math
import os
import sys
from pathlib import Path

import bpy  # bpy primero: habilita bmesh y mathutils
import bmesh
import numpy as np
from mathutils import Quaternion, Vector

OUT = Path(os.environ.get("OUT_DIR", Path(__file__).resolve().parent))
OUT.mkdir(parents=True, exist_ok=True)
VARIANT = sys.argv[-1] if sys.argv[-1] in ("stone", "demon", "seraph") else "stone"
FILE = {"stone": "titan", "demon": "titan_demon", "seraph": "titan_seraph"}[VARIANT]
np.random.seed(11)
rng = np.random.default_rng(11)

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.scene.render.fps = 30  # movimiento v2 horneado a 30 fps


# ---------------------------------------------------------------- texturas
def make_image(name, rgb, non_color=False):
    h, w, _ = rgb.shape
    img = bpy.data.images.new(name, width=w, height=h, alpha=True)
    rgba = np.ones((h, w, 4), dtype=np.float32)
    rgba[..., :3] = np.clip(rgb, 0, 1)
    img.pixels.foreach_set(rgba.ravel())
    if non_color:
        img.colorspace_settings.name = "Non-Color"
    img.pack()
    return img


def value_noise(size, cells):
    grid = rng.random((cells + 1, cells + 1))
    grid[-1, :] = grid[0, :]
    grid[:, -1] = grid[:, 0]
    y, x = np.mgrid[0:size, 0:size] / size * cells
    x0, y0 = np.floor(x).astype(int), np.floor(y).astype(int)
    fx, fy = x - x0, y - y0
    fx, fy = fx * fx * (3 - 2 * fx), fy * fy * (3 - 2 * fy)
    a = grid[y0, x0] * (1 - fx) + grid[y0, x0 + 1] * fx
    b = grid[y0 + 1, x0] * (1 - fx) + grid[y0 + 1, x0 + 1] * fx
    return a * (1 - fy) + b * fy


def tex_rock(size=512, base=(81, 72, 87), light=(132, 122, 136), crack=(34, 28, 38)):
    """Piedra violácea con fbm y grietas tipo Voronoi, tileable."""
    fbm = sum(value_noise(size, c) / (i + 1) for i, c in enumerate((4, 8, 16, 32)))
    fbm = (fbm - fbm.min()) / (fbm.max() - fbm.min())
    pts = rng.random((48, 2))
    y, x = np.mgrid[0:size, 0:size] / size
    d1 = np.full((size, size), 9.0)
    d2 = np.full((size, size), 9.0)
    for px, py in pts:
        for ox in (-1, 0, 1):
            for oy in (-1, 0, 1):
                d = np.hypot(x - px - ox, y - py - oy)
                d2 = np.where(d < d1, d1, np.minimum(d2, d))
                d1 = np.minimum(d1, d)
    edge = np.clip(1 - (d2 - d1) / 0.018, 0, 1)
    b, l, c = (np.array(v) / 255 for v in (base, light, crack))
    col = b[None, None] * (1 - fbm[..., None]) + l[None, None] * fbm[..., None]
    col = col * (1 - edge[..., None] * 0.85) + c * edge[..., None] * 0.85
    height = fbm * 0.6 - edge * 0.8
    return col, height


def normal_from_height(height, strength=2.5):
    gy, gx = np.gradient(height)
    n = np.dstack([-gx * strength * height.shape[1] / 64, gy * strength * height.shape[0] / 64, np.ones_like(height)])
    n /= np.linalg.norm(n, axis=2, keepdims=True)
    return n * 0.5 + 0.5


def srgb(c):
    out = []
    for v in c:
        v = v / 255
        out.append(v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4)
    return (*out, 1.0)


def material(name, image=None, color=(255, 255, 255), rough=0.8, metal=0.0, emit=0.0, normal=None):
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


PALETTES = {
    "stone": (((81, 72, 87), (132, 122, 136), (34, 28, 38)), ((52, 46, 58), (86, 78, 92), (20, 16, 24))),
    "demon": (((122, 30, 22), (168, 58, 38), (40, 8, 6)), ((46, 16, 14), (82, 30, 24), (14, 4, 4))),
    "seraph": (((214, 208, 192), (240, 236, 224), (150, 140, 120)), ((196, 160, 82), (232, 204, 120), (120, 90, 40))),
}
(light_pal, dark_pal) = PALETTES[VARIANT]
ROCK_RGB, ROCK_H = tex_rock(512, *light_pal)
DARK_RGB, DARK_H = tex_rock(256, *dark_pal)
MAT = {
    "Rock": material("Rock", make_image("titan_rock", ROCK_RGB), normal=make_image("titan_rock_relief", normal_from_height(ROCK_H), True)),
    "RockDark": material("RockDark", make_image("titan_rock_dark", DARK_RGB), normal=make_image("titan_rock_dark_relief", normal_from_height(DARK_H), True)),
    "Rune": material("Rune", color=(235, 245, 255), rough=0.3, emit=4.0),
    "Membrane": material("Membrane", color=(90, 18, 12), rough=0.7),
    "Feather": material("Feather", color=(242, 238, 226), rough=0.5),
    "Gold": material("Gold", color=(214, 172, 80), rough=0.3, metal=0.9),
}
MAT["Membrane"].use_backface_culling = False

# ---------------------------------------------------------------- piezas
parts = []  # (objeto, hueso)


def new_obj(name, mesh):
    ob = bpy.data.objects.new(name, mesh)
    bpy.context.scene.collection.objects.link(ob)
    return ob


def rock(name, center, scale, bone, mat="Rock", jag=0.12, subdiv=3, rot=(0, 0, 0)):
    """Peñasco: icosfera con desplazamiento aleatorio, escalada y girada."""
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=subdiv, radius=1.0)
    for v in bm.verts:
        n = v.co.normalized()
        v.co = n * (1.0 + rng.uniform(-jag, jag))
    # Aplanar caras: cuantizar un poco para un aspecto tallado.
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    ob = new_obj(name, me)
    ob.scale = scale
    ob.rotation_euler = rot
    ob.location = center
    ob.data.materials.append(MAT[mat])
    for poly in ob.data.polygons:
        poly.use_smooth = True
    parts.append((ob, bone))
    return ob


def cone(name, base, tip, r, bone, mat="RockDark", seg=6):
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, segments=seg, radius1=r, radius2=0.0, depth=1.0)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    ob = new_obj(name, me)
    d = Vector(tip) - Vector(base)
    ob.scale = (1, 1, d.length)
    ob.rotation_mode = "QUATERNION"
    ob.rotation_quaternion = Vector((0, 0, 1)).rotation_difference(d.normalized())
    ob.location = Vector(base) + d * 0.5
    ob.data.materials.append(MAT[mat])
    parts.append((ob, bone))
    return ob


def rune_strip(name, center, size, bone, rot=(0, 0, 0)):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    ob = new_obj(name, me)
    ob.scale = size
    ob.rotation_euler = rot
    ob.location = center
    ob.data.materials.append(MAT["Rune"])
    parts.append((ob, bone))
    return ob


# Tronco encorvado: cadera, pecho y joroba de la espalda.
rock("Hips", (0, 0.0, 1.05), (0.62, 0.48, 0.38), "Hips")
rock("Chest", (0, 0.18, 1.78), (1.02, 0.72, 0.7), "Chest", rot=(0.25, 0, 0))
rock("Back", (0, -0.28, 2.08), (0.78, 0.55, 0.52), "Chest", "RockDark")
if VARIANT != "seraph":
    for i, (x, z) in enumerate(((-0.45, 2.45), (0.1, 2.55), (0.5, 2.42), (-0.1, 2.35))):
        cone(f"Spike{i}", (x, -0.35, z - 0.25), (x * 1.2, -0.7, z + 0.35), 0.18, "Chest")
# Grietas de runa en el pecho y un sello en el vientre.
rune_strip("RuneChestL", (-0.32, 0.78, 1.95), (0.05, 0.05, 0.5), "Chest", (0.3, 0.5, 0))
rune_strip("RuneChestR", (0.32, 0.78, 1.95), (0.05, 0.05, 0.5), "Chest", (0.3, -0.5, 0))
rune_strip("RuneChestM", (0, 0.86, 1.62), (0.32, 0.05, 0.06), "Chest", (0.3, 0, 0))
rune_strip("RuneBelly", (0, 0.47, 1.12), (0.24, 0.05, 0.24), "Hips", (0, 0, 0.785))
# Cabeza baja, adelantada, con cresta de cuernos y ojos de runa.
rock("Head", (0, 0.62, 2.32), (0.34, 0.38, 0.3), "Head", "RockDark", 0.1)
rock("Brow", (0, 0.82, 2.42), (0.36, 0.14, 0.1), "Head", "Rock", 0.08)
for s in (-1, 1):
    if VARIANT == "demon":
        cone(f"Horn{s}", (s * 0.24, 0.58, 2.55), (s * 0.85, 0.2, 3.35), 0.14, "Head")
    elif VARIANT == "stone":
        cone(f"Horn{s}", (s * 0.22, 0.6, 2.55), (s * 0.55, 0.45, 3.05), 0.1, "Head")
    rune_strip(f"Eye{s}", (s * 0.13, 0.95, 2.33), (0.09, 0.04, 0.05), "Head")


def membrane_wing(side):
    """Ala de murciélago: abanico de membrana entre cuatro dedos óseos."""
    s = -1 if side == "L" else 1
    root = Vector((s * 0.55, -0.45, 2.25))
    tips = [Vector((s * 1.4, -0.9, 3.6)), Vector((s * 2.4, -1.1, 3.2)), Vector((s * 2.9, -1.0, 2.3)), Vector((s * 2.3, -0.8, 1.3))]
    bm = bmesh.new()
    vr = bm.verts.new(root)
    vt = [bm.verts.new(t) for t in tips]
    # Puntos de borde entre dedos, hundidos hacia el cuerpo.
    for a, b in zip(vt, vt[1:]):
        mid = bm.verts.new((a.co + b.co) * 0.5 + (root - (a.co + b.co) * 0.5) * 0.28)
        bm.faces.new((vr, a, mid))
        bm.faces.new((vr, mid, b))
    me = bpy.data.meshes.new("Wing" + side)
    bm.to_mesh(me)
    bm.free()
    ob = new_obj("Wing" + side, me)
    ob.data.materials.append(MAT["Membrane"])
    parts.append((ob, "Wing" + side))
    for i, t in enumerate(tips):
        cone(f"Finger{side}{i}", tuple(root), tuple(t), 0.06, "Wing" + side, "RockDark", 5)


def feather_wing(side):
    """Ala de plumas: tres hileras de plumas aplanadas en abanico."""
    s = -1 if side == "L" else 1
    root = Vector((s * 0.55, -0.45, 2.3))
    for row, (length, lift) in enumerate(((2.4, 0.9), (1.9, 0.55), (1.3, 0.2))):
        for i in range(7):
            ang = math.radians(-20 + i * 16)
            out = Vector((s * math.cos(ang), -0.35, math.sin(ang) + 0.25)).normalized()
            tip = root + out * (length - i * 0.08) + Vector((0, 0, lift * 0.3))
            f = rock(f"Feather{side}{row}{i}", tuple((root + tip) * 0.5), (0.5, 0.06, 0.14), "Wing" + side,
                     "Rock" if row != 1 else "RockDark", 0.02, 2)
            d = tip - root
            f.scale = (d.length * 0.5, 0.05, 0.16 - row * 0.03)
            f.rotation_mode = "QUATERNION"
            f.rotation_quaternion = Vector((1, 0, 0)).rotation_difference(d.normalized())


if VARIANT == "demon":
    membrane_wing("L")
    membrane_wing("R")
elif VARIANT == "seraph":
    feather_wing("L")
    feather_wing("R")
    # Halo dorado sobre la cabeza y yelmo.
    bm = bmesh.new()
    bmesh.ops.create_circle(bm, cap_ends=False, segments=32, radius=0.42)
    me = bpy.data.meshes.new("Halo")
    bm.to_mesh(me)
    bm.free()
    halo = new_obj("Halo", me)
    halo.location = (0, 0.5, 2.95)
    mod_t = halo.modifiers.new("Grosor", "SKIN")
    halo.data.materials.append(MAT["Rune"])
    bpy.context.view_layer.objects.active = halo
    for o in bpy.context.selected_objects:
        o.select_set(False)
    halo.select_set(True)
    for v in halo.data.skin_vertices[0].data:
        v.radius = (0.035, 0.035)
    bpy.ops.object.modifier_apply(modifier="Grosor")
    parts.append((halo, "Head"))
    rock("Helm", (0, 0.6, 2.5), (0.38, 0.4, 0.2), "Head", "RockDark", 0.04, 3)
# Brazos enormes que casi tocan el suelo.
for s, side in ((-1, "L"), (1, "R")):
    rock(f"Shoulder{side}", (s * 1.02, 0.1, 2.12), (0.55, 0.5, 0.48), "Arm" + side, "RockDark")
    rune_strip(f"RuneShoulder{side}", (s * 1.12, 0.46, 2.25), (0.22, 0.04, 0.05), "Arm" + side, (0, 0, s * 0.4))
    rock(f"UpperArm{side}", (s * 1.22, 0.16, 1.55), (0.34, 0.34, 0.52), "Arm" + side)
    rock(f"Forearm{side}", (s * 1.32, 0.28, 0.98), (0.38, 0.38, 0.46), "Forearm" + side)
    rock(f"Fist{side}", (s * 1.36, 0.34, 0.5), (0.5, 0.5, 0.42), "Forearm" + side, "RockDark")
    rune_strip(f"RuneFist{side}", (s * 1.36, 0.82, 0.55), (0.24, 0.04, 0.05), "Forearm" + side)
    # Piernas cortas y macizas.
    rock(f"Thigh{side}", (s * 0.42, 0.0, 0.78), (0.32, 0.32, 0.38), "Thigh" + side)
    rock(f"Shin{side}", (s * 0.45, 0.06, 0.32), (0.36, 0.44, 0.36), "Shin" + side, "RockDark")

# UV de cada pieza.
for ob, _ in parts:
    bpy.context.view_layer.objects.active = ob
    for o in bpy.context.selected_objects:
        o.select_set(False)
    ob.select_set(True)
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(66), island_margin=0.01)
    bpy.ops.object.mode_set(mode="OBJECT")

# ---------------------------------------------------------------- esqueleto
arm_data = bpy.data.armatures.new("TitanRig")
rig = new_obj("TitanRig", arm_data)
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


bone("Hips", (0, 0, 0.95), (0, 0, 1.3))
bone("Chest", (0, 0, 1.3), (0, 0.25, 2.2), "Hips", True)
bone("Head", (0, 0.45, 2.2), (0, 0.65, 2.6), "Chest")
for s, side in ((-1, "L"), (1, "R")):
    bone("Arm" + side, (s * 1.0, 0.1, 2.1), (s * 1.3, 0.22, 1.25), "Chest")
    bone("Forearm" + side, (s * 1.3, 0.22, 1.25), (s * 1.36, 0.34, 0.4), "Arm" + side, True)
    bone("Thigh" + side, (s * 0.42, 0, 1.0), (s * 0.45, 0.03, 0.55), "Hips")
    bone("Shin" + side, (s * 0.45, 0.03, 0.55), (s * 0.45, 0.06, 0.0), "Thigh" + side, True)
    if VARIANT in ("demon", "seraph"):
        # Hueso del ala con el pivote en el hombro, para que aletee.
        bone("Wing" + side, (s * 0.55, -0.45, 2.28), (s * 2.0, -0.9, 2.9), "Chest")
bpy.ops.object.mode_set(mode="OBJECT")
BONES = [b.name for b in arm_data.bones]

# Pesos rígidos: cada pieza entera a su hueso.
for ob, bname in parts:
    vg = ob.vertex_groups.new(name=bname)
    vg.add([v.index for v in ob.data.vertices], 1.0, "REPLACE")

for o in bpy.context.selected_objects:
    o.select_set(False)
for ob, _ in parts:
    ob.select_set(True)
body = parts[0][0]
bpy.context.view_layer.objects.active = body
bpy.ops.object.join()
body.name = "TitanBody"
mod = body.modifiers.new("Armature", "ARMATURE")
mod.object = rig
body.parent = rig

# ---------------------------------------------------------------- animaciones
rest = {b.name: b.matrix_local.to_3x3() for b in arm_data.bones}
X, Y, Z = (1, 0, 0), (0, 1, 0), (0, 0, 1)


def rot_world(bname, axis, deg):
    R = Quaternion(Vector(axis).normalized(), math.radians(deg)).to_matrix()
    M = rest[bname]
    return (M.inverted() @ R @ M).to_quaternion()


def key(frame, poses):
    """Claves de rotación de todos los huesos y, si se da «drop», hunde la cadera (m)."""
    for bname in BONES:
        pb = rig.pose.bones[bname]
        pb.rotation_mode = "QUATERNION"
        q = Quaternion()
        for axis, deg in poses.get(bname, []):
            q = rot_world(bname, axis, deg) @ q
        pb.rotation_quaternion = q
        pb.keyframe_insert("rotation_quaternion", frame=frame)
    hips = rig.pose.bones["Hips"]
    # El eje Y local de la cadera apunta hacia arriba en el mundo.
    hips.location = Vector((0, -poses.get("drop", 0.0), 0))
    hips.keyframe_insert("location", frame=frame)


rig.animation_data_create()


def make_action(name, builder):
    act = bpy.data.actions.new(name)
    act.use_fake_user = True
    rig.animation_data.action = act
    builder()
    rig.animation_data.action = None


# Convenio de signos (ejes del mundo): +X adelanta lo que cuelga hacia abajo
# (brazos y piernas) y echa hacia atrás lo que apunta arriba (pecho).
# Movimiento v2: claves en cada fotograma (30 fps), con peso, retrasos y rebotes.
WINGED = VARIANT in ("demon", "seraph")


def smooth(t):
    t = max(0.0, min(1.0, t))
    return t * t * (3 - 2 * t)


def wings(pose, lift, sweep=0.0):
    if WINGED:
        pose["WingL"] = [(Y, lift), (Z, sweep)]
        pose["WingR"] = [(Y, -lift), (Z, -sweep)]


def idle():
    """Respiración de 2 s: el pecho se hincha, los hombros suben, la cabeza otea y
    los brazos se balancean con retraso; el peso pasa de una pierna a otra."""
    n = 60
    for f in range(n + 1):
        c = 2 * math.pi * f / n
        breath = math.sin(c)
        pose = {"Hips": [(Y, 1.2 * math.sin(c))],
                "Chest": [(X, -2 - 2.5 * breath), (Z, 1.5 * math.sin(c + 0.8))],
                "Head": [(X, 2.5 * math.sin(c - 0.6)), (Z, 5 * math.sin(c + 1.6))],
                "ArmL": [(X, 4 + 3 * math.sin(c - 0.7)), (Y, -6 - 2 * breath)],
                "ArmR": [(X, 4 + 3 * math.sin(c - 0.9)), (Y, 6 + 2 * breath)],
                "ForearmL": [(X, 8 + 3 * math.sin(c - 1.3))], "ForearmR": [(X, 8 + 3 * math.sin(c - 1.5))],
                "drop": 0.02 * (1 + breath) * 0.5}
        wings(pose, 6 + 7 * math.sin(c - 0.4), 3 * math.sin(c))
        key(f, pose)


def walk():
    """Paso pesado de 1,2 s: la cadera baja al apoyar y se inclina hacia la pierna de
    apoyo, el pecho gira al contrario, los brazos se balancean con retraso y la cabeza
    se mantiene estable."""
    n = 36
    for f in range(n + 1):
        c = 2 * math.pi * f / n
        sw = math.sin(c)
        lift_l = max(0.0, -math.sin(c - 0.3))
        lift_r = max(0.0, math.sin(c - 0.3))
        stomp = abs(math.cos(c))  # 1 en cada apoyo
        pose = {"ThighL": [(X, 26 * sw)], "ThighR": [(X, -26 * sw)],
                "ShinL": [(X, -34 * lift_l)], "ShinR": [(X, -34 * lift_r)],
                "Hips": [(Z, -4 * sw), (Y, 4 * math.sin(c + 0.4))],
                "Chest": [(Z, 7 * sw), (X, -7 - 2 * stomp), (Y, -3 * math.sin(c + 0.4))],
                "Head": [(Z, -5 * sw), (X, 4 + 2 * stomp)],
                "ArmL": [(X, -20 * math.sin(c - 0.5) + 4), (Y, -6)],
                "ArmR": [(X, 20 * math.sin(c - 0.5) + 4), (Y, 6)],
                "ForearmL": [(X, 12 + 8 * max(0.0, -math.sin(c - 1.0)))],
                "ForearmR": [(X, 12 + 8 * max(0.0, math.sin(c - 1.0)))],
                "drop": 0.08 * smooth(stomp)}
        wings(pose, 4 + 5 * math.sin(2 * c - 0.8), 2)
        key(f, pose)


def attack():
    """Golpe de 1 s: anticipación lenta (se echa atrás con los puños arriba), golpe
    rápido contra el suelo, temblor del impacto y recuperación."""
    rest = {"Chest": [(X, -4)], "ArmL": [(X, 4)], "ArmR": [(X, 4)], "drop": 0.0}
    raised = {"Chest": [(X, 16)], "Head": [(X, -12)], "ArmL": [(X, 165), (Y, 12)], "ArmR": [(X, 165), (Y, -12)],
              "ForearmL": [(X, 34)], "ForearmR": [(X, 34)], "ThighL": [(X, -6)], "ThighR": [(X, -6)], "drop": -0.05}
    slam = {"Chest": [(X, -28)], "Head": [(X, 14)], "ArmL": [(X, 58)], "ArmR": [(X, 58)],
            "ForearmL": [(X, -12)], "ForearmR": [(X, -12)], "ThighL": [(X, 14)], "ThighR": [(X, 14)],
            "ShinL": [(X, -14)], "ShinR": [(X, -14)], "drop": 0.22}
    keys = [(0, rest), (13, raised), (17, slam), (30, rest)]

    def mix(a, b, t):
        out = {}
        for bone_name in set(a) | set(b):
            if bone_name == "drop":
                out["drop"] = a.get("drop", 0.0) * (1 - t) + b.get("drop", 0.0) * t
                continue
            ra = dict(a.get(bone_name, []))
            rb = dict(b.get(bone_name, []))
            out[bone_name] = [(axis, ra.get(axis, 0.0) * (1 - t) + rb.get(axis, 0.0) * t) for axis in (X, Y, Z)]
        return out

    for f in range(31):
        for (f0, a), (f1, b) in zip(keys[:-1], keys[1:]):
            if f0 <= f <= f1:
                t = (f - f0) / (f1 - f0)
                # anticipación con aceleración suave, golpe con aceleración brusca
                t = smooth(t) if f1 != 17 else t * t
                pose = mix(a, b, t)
                break
        if 17 <= f <= 24:
            shake = math.exp(-(f - 17) * 0.5) * math.sin((f - 17) * 2.4) * 4
            pose.setdefault("Chest", []).append((Z, shake))
            pose.setdefault("Head", []).append((X, -shake))
        # Alas: se abren arriba en la carga, baten hacia abajo con el golpe y vuelven.
        if f <= 13:
            lift = 30 * smooth(f / 13)
        elif f <= 17:
            lift = 30 - 42 * smooth((f - 13) / 4)
        else:
            lift = -12 + 16 * smooth((f - 17) / 13)
        wings(pose, lift, 0)
        key(f, pose)


for name, fn in (("Idle", idle), ("Walk", walk), ("Attack", attack)):
    make_action(name, fn)
for pb in rig.pose.bones:
    pb.rotation_quaternion = Quaternion()

# ---------------------------------------------------------------- informe y exportación
tris = sum(len(p.vertices) - 2 for p in body.data.polygons)
bb = [body.matrix_world @ Vector(c) for c in body.bound_box]
print(f"TRIANGULOS {tris}")
print("CAJA", tuple(round(min(v[i] for v in bb), 2) for i in range(3)), tuple(round(max(v[i] for v in bb), 2) for i in range(3)))
print("HUESOS", BONES)
print("ACCIONES", [a.name for a in bpy.data.actions])
bpy.ops.wm.save_as_mainfile(filepath=str(OUT / f"{FILE}.blend"))
for o in bpy.context.selected_objects:
    o.select_set(False)
rig.select_set(True)
body.select_set(True)
bpy.ops.export_scene.gltf(filepath=str(OUT / f"{FILE}.glb"), export_format="GLB", use_selection=True, export_yup=True,
                          export_animations=True, export_animation_mode="ACTIONS", export_skins=True, export_apply=False)
print("EXPORTADO", OUT / f"{FILE}.glb")
