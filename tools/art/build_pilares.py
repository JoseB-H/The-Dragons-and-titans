"""Pilares de roca del cañón de Nethergate (diseño propio a partir del video B del original).

Uso: python3 build_pilares.py   (módulo bpy 5.3)  o  blender -b --python build_pilares.py
Cada pilar mide 1 m de radio arriba y 6 m de alto, con el origen en el centro de la cara
superior; Godot lo escala (radio, profundidad / 6, radio). El perfil tiene cornisas
horizontales (estratos) y un contorno irregular: el sombreado de roca del juego (que va en
coordenadas del mundo) pone el musgo en las cornisas. Sin materiales: los pone Godot.
Salidas: pilar_roca_a.glb, pilar_roca_b.glb, pilar_roca_c.glb. Sin recursos de terceros.
"""
import math
import os
from pathlib import Path

import bpy  # bpy primero: habilita bmesh y mathutils
import bmesh
import numpy as np

OUT = Path(os.environ.get("OUT_DIR", Path(__file__).resolve().parent))
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
SEG = 20
RINGS = 26
HEIGHT = 6.0


def periodic_noise(rng, count, octaves=3):
    """Ruido 1D periódico (alrededor del pilar)."""
    out = np.zeros(count)
    for o in range(octaves):
        k = 3 * 2 ** o
        phase = rng.uniform(0, math.tau, k)
        amp = rng.uniform(0.5, 1.0, k) / (o + 1)
        a = np.linspace(0, math.tau, count, endpoint=False)
        for i in range(k):
            out += amp[i] * np.sin(a * (i % 5 + 1 + o * 2) + phase[i]) / k
    return out / (np.abs(out).max() + 1e-6)


def pillar(tag, seed):
    rng = np.random.default_rng(seed)
    bm = bmesh.new()
    angles = np.linspace(0, math.tau, SEG, endpoint=False)
    # Cornisas: alturas (0 arriba, 1 abajo) donde el radio salta hacia fuera.
    ledges = np.sort(rng.uniform(0.08, 0.92, 5))
    shapes = [periodic_noise(rng, SEG) for _ in range(4)]
    rows = []
    for r in range(RINGS + 1):
        t = r / RINGS
        y = -t * HEIGHT
        base = 1.0 + 0.45 * t  # se ensancha hacia el fondo
        step = sum(0.07 for l in ledges if t > l)
        # Mezcla del contorno según la altura: cada tramo con su forma.
        k = t * (len(shapes) - 1)
        i0 = int(min(k, len(shapes) - 2))
        f = k - i0
        contour = shapes[i0] * (1 - f) + shapes[i0 + 1] * f
        fine = rng.normal(0, 0.025, SEG)
        # Bajo cada cornisa el muro se mete un poco (sombra de estrato).
        undercut = sum(-0.05 * math.exp(-((t - l) * 40) ** 2) for l in ledges)
        radius = base + step + contour * 0.12 + fine + undercut
        row = [bm.verts.new((math.cos(a) * rr, math.sin(a) * rr, y)) for a, rr in zip(angles, radius)]
        rows.append(row)
    for r in range(RINGS):
        for s in range(SEG):
            a, b = rows[r][s], rows[r][(s + 1) % SEG]
            c, d = rows[r + 1][(s + 1) % SEG], rows[r + 1][s]
            bm.faces.new((a, d, c, b))
    # Tapa superior algo abombada e irregular.
    top = bm.verts.new((0, 0, 0.0))  # tapa plana: encima van empedrados y pedestales
    for s in range(SEG):
        bm.faces.new((top, rows[0][s], rows[0][(s + 1) % SEG]))
    bottom = bm.verts.new((0, 0, -HEIGHT))
    for s in range(SEG):
        bm.faces.new((bottom, rows[-1][(s + 1) % SEG], rows[-1][s]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(f"Pilar{tag}")
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(f"PilarRoca{tag}", me)
    scene.collection.objects.link(ob)
    for p in me.polygons:
        p.use_smooth = True
    print(f"{ob.name}: TRIANGULOS {sum(len(p.vertices) - 2 for p in me.polygons)}")
    return ob


for tag, seed in (("A", 11), ("B", 29), ("C", 47)):
    ob = pillar(tag, seed)
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    bpy.context.view_layer.objects.active = ob
    bpy.ops.export_scene.gltf(filepath=str(OUT / f"pilar_roca_{tag.lower()}.glb"), export_format="GLB", use_selection=True, export_yup=True, export_materials="NONE")
    print("EXPORTADO", tag)
