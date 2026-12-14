"""Dragones v3 (Cobre, Jade, Sentinela y Ónix) construidos por código con Blender 5.3.

Uso:  SPECIES=cobre python3 build_dragon_v3.py   (con el módulo bpy 5.3)
      SPECIES=jade|sentinela|onix ...   o   blender -b --python build_dragon_v3.py

Parte de Cobre v2 y sube la calidad de arte y de movimiento:
- esqueleto de 25 huesos: cuello y cola más largos en cadena, ala con húmero, antebrazo,
  dedo guía y tres dedos de membrana, para que el ala se pliegue y se abra en abanico;
- animaciones horneadas fotograma a fotograma a 30 fps, con aleteo asimétrico (bajada
  rápida, subida con el ala plegada), retraso de las puntas, onda que recorre la cola,
  cabeza estabilizada, ataque con carga y latigazo, impacto con rebote amortiguado y
  muerte que se derrumba en espiral;
- detalle: dientes, arcos superciliares, fosas nasales, nudillos del ala y rasgos de
  cada especie (cuernos de carnero de Cobre, crestas foliadas de Jade, cristales de hielo
  del Sentinela, corona de hueso y maza en la cola de Ónix). Escamas pintadas a 1024 px.
Ejes de diseño en Blender: X derecha, Y frente (cabeza en +Y), Z arriba.
Salida: <especie>.glb y <especie>_v3.blend en OUT_DIR. Diseño propio; sin recursos del
juego original ni de terceros.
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
SPECIES = os.environ.get("SPECIES", "cobre")
SEED = {"cobre": 7, "jade": 11, "sentinela": 23, "onix": 31}[SPECIES]
random.seed(SEED)
np.random.seed(SEED)
# Paletas (sRGB 0-255) de cada especie.
PALETTE = {
    "cobre": dict(scale=(178, 36, 32), edge=(128, 22, 22), light=(214, 70, 50),
                  membrane=(228, 132, 42), spot=(150, 74, 26), vein=(190, 96, 34),
                  ventral=(232, 196, 142), line=(170, 120, 78), horn=(118, 26, 28), eye=(255, 196, 40)),
    "jade": dict(scale=(34, 122, 80), edge=(16, 70, 46), light=(104, 182, 116),
                 membrane=(28, 96, 70), spot=(12, 52, 38), vein=(70, 150, 108),
                 ventral=(178, 214, 150), line=(98, 150, 98), horn=(206, 232, 190), eye=(244, 220, 70)),
    "sentinela": dict(scale=(30, 82, 110), edge=(14, 44, 66), light=(78, 158, 178),
                      membrane=(14, 46, 74), spot=(6, 26, 44), vein=(70, 150, 182),
                      ventral=(156, 204, 214), line=(92, 140, 160), horn=(170, 210, 222), eye=(90, 240, 255)),
    # Ónix: escamas negro violáceo, cuernos de hueso y ojos y venas violeta.
    "onix": dict(scale=(52, 38, 64), edge=(22, 15, 30), light=(104, 78, 128),
                 membrane=(54, 20, 70), spot=(26, 8, 38), vein=(156, 84, 206),
                 ventral=(124, 108, 132), line=(72, 60, 84), horn=(226, 216, 192), eye=(206, 100, 255)),
}[SPECIES]
RIDER = SPECIES in ("cobre", "jade", "sentinela", "onix")

# ---------------------------------------------------------------- escena
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.render.fps = 30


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
    rows = 20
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


P = PALETTE
SKIN_RGB = tex_scales(1024, P["scale"], P["edge"], P["light"])
MEMBRANE_RGB = tex_membrane(1024, P["membrane"], P["spot"], P["vein"])
TAG = SPECIES + "_v3"
MAT = {
    "Skin": material("Skin", make_image(TAG + "_skin", SKIN_RGB), normal=normal_image(TAG + "_skin_relief", SKIN_RGB)),
    "Ventral": material("Ventral", make_image(TAG + "_ventral", tex_ventral(256, P["ventral"], P["line"]))),
    "Membrane": material("Membrane", make_image(TAG + "_membrane", MEMBRANE_RGB),
                         rough=0.7, double=True, normal=normal_image(TAG + "_membrane_relief", MEMBRANE_RGB, 1.5)),
    "Horn": material("Horn", make_image(TAG + "_horn", tex_flat(128, P["horn"], 0.04, 0.5)), rough=0.4),
    "Claw": material("Claw", color=(58, 26, 22), rough=0.35),
    "Tooth": material("Tooth", color=(238, 228, 204), rough=0.3),
    "Nostril": material("Nostril", color=(20, 10, 8), rough=0.8),
    "Saddle": material("Saddle", make_image(TAG + "_saddle", tex_flat(128, (36, 31, 30), 0.05)), rough=0.65),
    "Metal": material("Metal", color=(70, 66, 64), rough=0.3, metal=0.8),
    "Eye": material("Eye", color=P["eye"], emit=4.0),
    "Crystal": material("Crystal", color=(150, 228, 255), rough=0.15, emit=1.2),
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
    if SPECIES == "cobre":
        # cuernos de carnero curvados hacia atrás
        parts.append(curved_horn(f"Horn{s}", [
            (s * 0.09, 1.30, 0.46), (s * 0.20, 1.20, 0.66), (s * 0.30, 1.00, 0.78),
            (s * 0.36, 0.78, 0.76), (s * 0.36, 0.60, 0.64), (s * 0.31, 0.50, 0.52)], 0.085))
    elif SPECIES == "jade":
        # cuernos largos y rectos, barridos hacia atrás como hojas
        parts.append(curved_horn(f"Horn{s}", [
            (s * 0.08, 1.32, 0.44), (s * 0.15, 1.10, 0.58), (s * 0.21, 0.86, 0.66),
            (s * 0.25, 0.62, 0.70), (s * 0.27, 0.42, 0.72)], 0.06))
    elif SPECIES == "onix":
        # corona de hueso: un par largo que sube y se curva hacia delante y otro bajo hacia atrás
        parts.append(curved_horn(f"Horn{s}", [
            (s * 0.09, 1.28, 0.46), (s * 0.16, 1.12, 0.70), (s * 0.22, 0.98, 0.90),
            (s * 0.26, 0.98, 1.06), (s * 0.24, 1.08, 1.16)], 0.08))
        parts.append(curved_horn(f"HornLow{s}", [
            (s * 0.14, 1.22, 0.34), (s * 0.28, 1.04, 0.36), (s * 0.38, 0.86, 0.30), (s * 0.42, 0.72, 0.22)], 0.05))
    else:
        # dos pares de cuernos cortos y facetados
        parts.append(curved_horn(f"Horn{s}", [
            (s * 0.09, 1.30, 0.45), (s * 0.18, 1.14, 0.62), (s * 0.24, 0.98, 0.70), (s * 0.26, 0.86, 0.72)], 0.07))
        parts.append(curved_horn(f"HornLow{s}", [
            (s * 0.13, 1.24, 0.33), (s * 0.27, 1.10, 0.38), (s * 0.36, 0.98, 0.40)], 0.045))
    parts.append(curved_horn(f"HornSmall{s}", [
        (s * 0.13, 1.40, 0.40), (s * 0.20, 1.30, 0.47), (s * 0.24, 1.20, 0.47)], 0.03))
    # arco superciliar sobre el ojo
    parts.append(curved_horn(f"Brow{s}", [
        (s * 0.085, 1.58, 0.385), (s * 0.135, 1.48, 0.42), (s * 0.15, 1.38, 0.42)], 0.03))
    # fosa nasal
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=8, v_segments=5, radius=0.022)
    me = bpy.data.meshes.new(f"Nostril{s}")
    bm.to_mesh(me)
    bm.free()
    nostril = new_obj(f"Nostril{s}", me)
    nostril.location = (s * 0.035, 1.835, 0.285)
    nostril.scale = (1.0, 0.6, 0.7)
    nostril.data.materials.append(MAT["Nostril"])
    parts.append(nostril)
    # dientes: fila superior hacia abajo, inferior hacia arriba
    for k in range(7):
        t = k / 6
        y = 1.50 + t * 0.30
        x = s * (0.095 - 0.045 * t)
        parts.append(cone(f"ToothUp{s}{k}", (x, y, 0.235 - 0.03 * t), (x, y + 0.01, 0.185 - 0.03 * t), 0.012, "Tooth", 5))
        if k % 2 == 0:
            parts.append(cone(f"ToothDn{s}{k}", (x * 0.92, y - 0.02, 0.17 - 0.03 * t), (x * 0.92, y - 0.01, 0.215 - 0.03 * t), 0.01, "Tooth", 5))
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

# ---------------------------------------------------------------- rasgos de especie
if SPECIES == "jade":
    # crestas foliadas a los lados del cuello y aletas en la cola
    for s in (-1, 1):
        for k in range(4):
            y = 1.10 - k * 0.15
            z = 0.36 - k * 0.025
            parts.append(curved_horn(f"LeafCrest{s}{k}", [
                (s * 0.12, y, z), (s * 0.24, y - 0.10, z + 0.10), (s * (0.36 - k * 0.03), y - 0.22, z + 0.14)], 0.05))
        for k in range(3):
            y = -1.95 - k * 0.16
            parts.append(cone(f"TailFin{s}{k}", (s * 0.03, y, 0.05), (s * (0.24 - k * 0.05), y - 0.12, 0.06), 0.06 - k * 0.012, "Horn", 4))
elif SPECIES == "sentinela":
    # cristales en el pecho y en la punta de la cola
    for s in (-1, 1):
        for k in range(3):
            at = Vector((s * 0.30, 0.42 - k * 0.22, 0.20))
            parts.append(cone(f"ChestCrystal{s}{k}", at, at + Vector((s * 0.16, -0.05, 0.12)), 0.05, "Crystal", 6))
    parts.append(cone("TailCrystal", (0, -2.45, 0.05), (0, -2.75, 0.10), 0.07, "Crystal", 6))
elif SPECIES == "onix":
    # maza de hueso en la punta de la cola, con seis púas
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=2, radius=0.13)
    me = bpy.data.meshes.new("TailMace")
    bm.to_mesh(me)
    bm.free()
    mace = new_obj("TailMace", me)
    mace.location = (0, -2.55, 0.04)
    mace.scale = (1.0, 1.25, 0.85)
    mace.data.materials.append(MAT["Horn"])
    for poly in mace.data.polygons:
        poly.use_smooth = True
    parts.append(mace)
    centre = Vector((0, -2.55, 0.04))
    for k in range(6):
        a = k * math.tau / 6
        out = Vector((math.cos(a), -0.35, math.sin(a))).normalized()
        parts.append(cone(f"MaceSpike{k}", centre + out * 0.1, centre + out * 0.3, 0.045, "Horn", 6))
else:
    # hoja de la cola de Cobre
    for s in (-1, 1):
        parts.append(cone(f"TailBlade{s}", (0, -2.30, 0.04), (s * 0.20, -2.52, 0.04), 0.07, "Horn", 4))

# ---------------------------------------------------------------- montura
if RIDER:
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
    # nudillos en codo y muñeca
    for kn, (at, r) in enumerate(((elbow, 0.07), (wrist, 0.062))):
        bm = bmesh.new()
        bmesh.ops.create_uvsphere(bm, u_segments=10, v_segments=6, radius=r)
        me = bpy.data.meshes.new(f"Knuckle{side}{kn}")
        bm.to_mesh(me)
        bm.free()
        knuckle = new_obj(f"Knuckle{side}{kn}", me)
        knuckle.location = at
        knuckle.data.materials.append(MAT["Skin"])
        for poly in knuckle.data.polygons:
            poly.use_smooth = True
        parts.append(knuckle)
    if SPECIES == "sentinela":
        # cristales de hielo a lo largo del borde de ataque del ala
        for k in range(5):
            at = wrist.lerp(tips[0], 0.15 + k * 0.17) + Vector((0, 0.03, 0.05))
            parts.append(cone(f"WingCrystal{side}{k}", at, at + Vector((s * 0.05, 0.16 - k * 0.02, 0.22 - k * 0.025)), 0.045 - k * 0.005, "Crystal", 6))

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
    # escamas a escala: 2 teselas en el cuerpo (con 3 parecían un tejido de punto)
    reps = 2.0 if ob.name in ("Body",) or ob.name.startswith("WingArm") else 1.0
    if reps != 1.0:
        for d in ob.data.uv_layers.active.data:
            d.uv = d.uv * reps

# ---------------------------------------------------------------- esqueleto (25 huesos; conserva los nombres de v2)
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
bone("Neck", (0, 0.66, 0.24), (0, 0.92, 0.31), "Spine", True)
bone("Neck2", (0, 0.92, 0.31), (0, 1.17, 0.36), "Neck", True)
bone("Head", (0, 1.17, 0.36), (0, 1.86, 0.27), "Neck2", True)
bone("Jaw", (0, 1.30, 0.26), (0, 1.80, 0.19), "Head")
bone("Tail1", (0, -0.40, 0.12), (0, -0.95, 0.10), "Root")
bone("Tail2", (0, -0.95, 0.10), (0, -1.40, 0.08), "Tail1", True)
bone("Tail3", (0, -1.40, 0.08), (0, -1.85, 0.06), "Tail2", True)
bone("Tail4", (0, -1.85, 0.06), (0, -2.25, 0.04), "Tail3", True)
bone("Tail5", (0, -2.25, 0.04), (0, -2.60, 0.03), "Tail4", True)
for side in ("L", "R"):
    w = WING[side]
    s = -1 if side == "L" else 1
    # húmero, antebrazo, dedo guía y tres dedos de membrana
    bone("Wing" + side, w["shoulder"], w["elbow"], "Spine")
    bone("Fore" + side, w["elbow"], w["wrist"], "Wing" + side, True)
    bone("Tip" + side, w["wrist"], w["tips"][0], "Fore" + side, True)
    for k in (1, 2, 3):
        bone(f"Finger{k}" + side, w["wrist"], w["tips"][k], "Fore" + side)
    bone("Front" + side, (s * 0.22, 0.36, 0.06), (s * 0.29, 0.66, -0.30), "Spine")
    bone("Hind" + side, (s * 0.26, -0.50, 0.02), (s * 0.34, -0.70, -0.36), "Root")
bpy.ops.object.mode_set(mode="OBJECT")

BONES = [b.name for b in arm_data.bones]
SEG = {b.name: (b.head_local.copy(), b.tail_local.copy()) for b in arm_data.bones}


def seg_dist(p, a, b):
    ab = b - a
    t = max(0.0, min(1.0, (p - a).dot(ab) / ab.length_squared))
    return (p - (a + ab * t)).length


TAILS = ["Tail1", "Tail2", "Tail3", "Tail4", "Tail5"]


def candidates(ob_name, co):
    side = "L" if co.x < 0 else "R"
    if ob_name.startswith("FingerClaw"):
        k = int(ob_name[-1])
        return ["Tip" + side] if k == 0 else [f"Finger{k}" + side]
    if ob_name.startswith(("Thumb", "Knuckle", "WingCrystal")):
        return ["Wing" + side, "Fore" + side, "Tip" + side]
    if ob_name.startswith(("Membrane", "WingArm")):
        return ["Root", "Spine", "Wing" + side, "Fore" + side, "Tip" + side,
                "Finger1" + side, "Finger2" + side, "Finger3" + side]
    if ob_name.startswith(("Horn", "Eye", "Cheek", "NoseHorn", "Brow", "Nostril", "ToothUp")):
        return ["Head"]
    if ob_name.startswith("ToothDn"):
        return ["Jaw"]
    if ob_name.startswith("LeafCrest"):
        return ["Neck", "Neck2", "Head"]
    if ob_name.startswith(("TailFin", "TailBlade", "TailCrystal")):
        return ["Tail4", "Tail5"]
    if ob_name.startswith(("Saddle", "Strap", "Buckle", "ChestCrystal")):
        return ["Spine"]
    if ob_name.startswith("Spike"):
        return ["Neck", "Neck2", "Spine", "Root"] + TAILS
    # cuerpo
    if co.z < -0.10 and abs(co.x) > 0.18:
        side = "L" if co.x < 0 else "R"
        return ["Front" + side if co.y > 0 else "Hind" + side, "Spine" if co.y > 0 else "Root"]
    if co.y > 1.30 and co.z < 0.255:
        return ["Jaw", "Head"]
    return ["Root", "Spine", "Neck", "Neck2", "Head"] + TAILS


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


# ---------------------------------------------------------------- movimiento horneado
# Cada clip se calcula fotograma a fotograma (30 fps). Convenciones (ejes del mundo):
#   X+ levanta lo que apunta al frente (cuello, cabeza); en la mandíbula, X- abre.
#   En el ala izquierda, Y+ la sube y Z+ la barre hacia atrás; el ala derecha va en espejo.
#   Z en el cuerpo y la cola gira a los lados.
SIDES = (("L", 1.0), ("R", -1.0))


def wing_pose(pose, side_sign, side, shoulder=(0, 0), fore=(0, 0), tip=(0, 0), fingers=(0, 0, 0), fan=0.0):
    """Añade la pose del ala: (sube, barre) por segmento; los dedos se abren en abanico."""
    m = side_sign
    pose["Wing" + side] = [(Y, m * shoulder[0]), (Z, m * shoulder[1])]
    pose["Fore" + side] = [(Y, m * fore[0]), (Z, m * fore[1])]
    pose["Tip" + side] = [(Y, m * tip[0]), (Z, m * tip[1])]
    for k in (1, 2, 3):
        pose[f"Finger{k}" + side] = [(Y, m * (tip[0] * (1 - 0.15 * k))), (Z, m * (fingers[k - 1] + fan * k))]


def smooth(t):
    t = max(0.0, min(1.0, t))
    return t * t * (3 - 2 * t)


def blend(poses_by_frame, frame):
    """Interpola con suavizado entre poses clave {fotograma: {hueso: [(eje, grados)]}}."""
    keys = sorted(poses_by_frame)
    if frame <= keys[0]:
        return poses_by_frame[keys[0]]
    for f0, f1 in zip(keys[:-1], keys[1:]):
        if f0 <= frame <= f1:
            t = smooth((frame - f0) / (f1 - f0))
            a, b = poses_by_frame[f0], poses_by_frame[f1]
            out = {}
            for bone_name in set(a) | set(b):
                ra = {axis: deg for axis, deg in a.get(bone_name, [])}
                rb = {axis: deg for axis, deg in b.get(bone_name, [])}
                out[bone_name] = [(axis, ra.get(axis, 0.0) * (1 - t) + rb.get(axis, 0.0) * t) for axis in (X, Y, Z)]
            return out
    return poses_by_frame[keys[-1]]


def full(pose):
    """Completa la pose con todos los huesos (los que faltan, en reposo)."""
    out = {b: [] for b in BONES}
    out.update(pose)
    return out


FLIGHT_FRAMES = 36


def flight():
    """Aleteo de 1,2 s: bajada rápida (45 %), subida con el ala plegada y las puntas atrasadas."""
    n = FLIGHT_FRAMES
    for f in range(n + 1):
        p = (f % n) / n
        # fase deformada: la bajada ocupa el 45 % del ciclo
        th = math.pi * p / 0.45 if p < 0.45 else math.pi + math.pi * (p - 0.45) / 0.55
        stroke = math.cos(th)                 # 1 arriba, -1 abajo
        fold = max(0.0, -math.sin(th))        # pliegue durante la subida
        drive = max(0.0, math.sin(th))        # empuje durante la bajada
        lag1, lag2 = math.cos(th - 0.55), math.cos(th - 1.05)
        cyc = 2 * math.pi * p
        pose = {}
        for side, m in SIDES:
            # Húmero: arco de 68° (de +36 a -32). En la subida el codo se dobla hacia
            # arriba y atrás (el antebrazo guía) y la mano queda atrás, plegada; en la
            # bajada todo se extiende y los dedos se abren en abanico.
            wing_pose(pose, m, side,
                      shoulder=(34 * stroke + 2, -6 * drive + 6 * fold),
                      fore=(18 * fold + 6 * lag1, 28 * fold - 3 * drive),
                      tip=(12 * lag2 - 14 * fold, 22 * fold),
                      fingers=(8 * fold, 13 * fold, 18 * fold), fan=-4 * drive)
        pose["Root"] = [(X, -4 * math.sin(th)), (Y, 1.5 * math.sin(cyc))]
        pose["Spine"] = [(X, 2.5 * math.sin(th + 0.4))]
        # cuello en contrafase y cabeza estabilizada: mira al frente mientras el cuerpo bota
        pose["Neck"] = [(X, 3.5 * math.sin(th + 0.6)), (Z, 3 * math.sin(cyc))]
        pose["Neck2"] = [(X, 2.5 * math.sin(th + 1.0)), (Z, 2 * math.sin(cyc - 0.4))]
        pose["Head"] = [(X, -5.5 * math.sin(th + 0.7)), (Z, -3.5 * math.sin(cyc - 0.6))]
        pose["Jaw"] = [(X, -1.5 - 1.5 * (1 + math.sin(cyc)) * 0.5)]
        # onda que recorre la cola: más amplia hacia la punta
        for i, tail in enumerate(TAILS):
            pose[tail] = [(Z, (3 + 2.2 * i) * math.sin(cyc - 0.75 * i)),
                          (X, (1.5 + 0.8 * i) * math.sin(th - 0.6 - 0.55 * i))]
        for side, m in SIDES:
            pose["Front" + side] = [(X, 12 + 4 * math.sin(th - 1.0))]
            pose["Hind" + side] = [(X, -14 + 5 * math.sin(th - 1.4))]
        key(f, full(pose))


def attack():
    """Aliento: carga (cuello atrás, alas arriba), latigazo con la boca abierta y rebote."""
    rest_pose = {}
    windup, strike, recoil = {}, {}, {}
    for side, m in SIDES:
        wing_pose(windup, m, side, shoulder=(34, 6), fore=(-10, 10), tip=(8, 6))
        wing_pose(strike, m, side, shoulder=(-26, -8), fore=(-8, -4), tip=(-14, -4), fan=-5)
        wing_pose(recoil, m, side, shoulder=(10, 2), fore=(4, 2), tip=(6, 0))
    windup.update({"Root": [(X, 6)], "Spine": [(X, 4)], "Neck": [(X, 16)], "Neck2": [(X, 12)],
                   "Head": [(X, 10)], "Jaw": [(X, -5)]})
    strike.update({"Root": [(X, -7)], "Spine": [(X, -4)], "Neck": [(X, -14)], "Neck2": [(X, -10)],
                   "Head": [(X, -12)], "Jaw": [(X, -34)]})
    recoil.update({"Root": [(X, 2)], "Neck": [(X, 5)], "Neck2": [(X, 3)], "Head": [(X, 3)], "Jaw": [(X, -12)]})
    for i, tail in enumerate(TAILS):
        windup[tail] = [(X, 3 + i), (Z, -2 * i)]
        strike[tail] = [(X, -2 - i), (Z, 4 + 3 * i)]
        recoil[tail] = [(Z, -2 - i)]
    keys = {0: rest_pose, 5: windup, 9: strike, 13: recoil, 18: rest_pose}
    for f in range(19):
        key(f, full(blend(keys, f)))


def hit():
    """Impacto: sacudida que rebota y se amortigua."""
    impulse = {"Root": [(X, 9), (Y, 12)], "Spine": [(Y, 6)], "Neck": [(X, 14), (Z, 8)], "Neck2": [(X, 8)],
               "Head": [(Z, 14), (X, 6)], "Jaw": [(X, -14)]}
    wing_pose(impulse, 1.0, "L", shoulder=(-16, 6), fore=(-12, 10), tip=(-10, 8))
    wing_pose(impulse, -1.0, "R", shoulder=(20, 4), fore=(8, 6), tip=(12, 4))
    for i, tail in enumerate(TAILS):
        impulse[tail] = [(Z, -8 - 3 * i)]
    n = 14
    for f in range(n + 1):
        t = f / n
        k = math.exp(-4.2 * t) * math.cos(2 * math.pi * 1.6 * t) if f < n else 0.0
        pose = {b: [(axis, deg * k) for axis, deg in rots] for b, rots in impulse.items()}
        key(f, full(pose))


def death():
    """Muerte: el ala izquierda se desploma, el cuerpo gira en espiral y todo cuelga."""
    n = 48
    for f in range(n + 1):
        t = min(f / 36, 1.0)
        e = smooth(t)
        flutter = math.sin(f * 0.9) * (1 - e) * 10
        pose = {"Root": [(Y, 70 * e), (X, -16 * e)], "Spine": [(Y, 10 * e)],
                "Neck": [(X, -24 * e + flutter * 0.3)], "Neck2": [(X, -18 * e)], "Head": [(X, -22 * e), (Z, 12 * e)],
                "Jaw": [(X, -16 * e)]}
        wing_pose(pose, 1.0, "L", shoulder=(-48 * e + flutter, 26 * e), fore=(-30 * e, 34 * e), tip=(-38 * e, 20 * e),
                  fingers=(10 * e, 18 * e, 26 * e))
        wing_pose(pose, -1.0, "R", shoulder=(30 * e - flutter, 10 * e), fore=(-20 * e, 24 * e), tip=(-24 * e, 16 * e),
                  fingers=(8 * e, 14 * e, 20 * e))
        for i, tail in enumerate(TAILS):
            pose[tail] = [(X, (5 + 2.5 * i) * e), (Z, (6 + 3 * i) * e * math.sin(1 + i * 0.6))]
        for side, m in SIDES:
            pose["Front" + side] = [(X, -24 * e)]
            pose["Hind" + side] = [(X, 18 * e)]
        key(f, full(pose))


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

bpy.ops.wm.save_as_mainfile(filepath=str(OUT / f"{SPECIES}_v3.blend"))
bpy.ops.object.select_all(action="DESELECT")
rig.select_set(True)
skin.select_set(True)
bpy.ops.export_scene.gltf(
    filepath=str(OUT / f"{SPECIES}.glb"),
    export_format="GLB",
    use_selection=True,
    export_yup=True,
    export_animations=True,
    export_animation_mode="ACTIONS",
    export_skins=True,
    export_apply=False,
)
print("EXPORTADO", OUT / f"{SPECIES}.glb")
