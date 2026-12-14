"""Aro de tachones de los pedestales de Nethergate (diseño propio a partir del video B).

En el original, el disco de runas de cada pedestal está rodeado por un aro de piedra con
una fila de tachones redondeados. Aquí: aro de 1 m de radio (Godot lo escala al del
tambor), con 24 tachones abombados y una moldura inferior. Origen en el centro de la cara
superior del aro; +Y arriba en Godot. Sin materiales: el juego pone su piedra tallada.

Uso: python3 build_aro_pedestal.py   (módulo bpy 5.3)
Salida: game/assets/nethergate/aro_pedestal.glb. Sin recursos de terceros.
"""
import math
import os
from pathlib import Path

import bpy  # bpy primero: habilita bmesh y mathutils
import bmesh
from mathutils import Matrix, Vector

OUT = Path(os.environ.get("OUT_DIR", Path(__file__).resolve().parents[2] / "game/assets/nethergate"))
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
STUDS = 24
SEG = 72


def ring_profile(bm, profile):
    """Sólido de revolución: `profile` es una lista de (radio, altura) cerrada."""
    rows = []
    for radius, z in profile:
        rows.append([bm.verts.new((math.cos(a) * radius, math.sin(a) * radius, z))
                     for a in (k * math.tau / SEG for k in range(SEG))])
    for i in range(len(rows)):
        a, b = rows[i], rows[(i + 1) % len(rows)]
        for s in range(SEG):
            bm.faces.new((a[s], a[(s + 1) % SEG], b[(s + 1) % SEG], b[s]))


def build():
    bm = bmesh.new()
    # Aro: cara superior entre 0,9 y 1,0, canto exterior con moldura y pie algo más ancho.
    ring_profile(bm, [(0.9, 0.0), (1.0, 0.0), (1.02, -0.05), (1.02, -0.16), (1.06, -0.2),
                      (1.06, -0.3), (0.9, -0.3)])
    for k in range(STUDS):
        a = (k + 0.5) * math.tau / STUDS
        out = bmesh.ops.create_uvsphere(bm, u_segments=10, v_segments=6, radius=0.06)["verts"]
        center = Vector((math.cos(a) * 0.95, math.sin(a) * 0.95, 0.0))
        for v in out:
            co = v.co.copy()
            co.z = max(co.z, -0.01) * 0.75  # tachón abombado, aplastado y apoyado en el aro
            v.co = co + center
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    for f in bm.faces:
        f.smooth = True
    me = bpy.data.meshes.new("AroPedestal")
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new("AroPedestal", me)
    scene.collection.objects.link(ob)
    print("AroPedestal:", sum(len(p.vertices) - 2 for p in me.polygons), "triángulos")
    return ob


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    ob = build()
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(OUT / "aro_pedestal.glb"), export_format="GLB",
                              use_selection=True, export_yup=True, export_materials="NONE")
