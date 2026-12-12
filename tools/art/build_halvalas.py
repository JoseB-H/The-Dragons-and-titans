"""Casas de Halvalas (ARAM): tres casas de ciudad para las calles del mapa.

No hay imágenes de Halvalas en las fuentes (solo «calles de la ciudad», wiki): el diseño
es propio, con la paleta de arenisca y terracota del resto del kit.
Uso: python3 build_halvalas.py   (módulo bpy 5.3)  o  blender -b --python build_halvalas.py
Cada casa mide 6 m de ancho y 7 m de fondo; el origen está en el centro de la base y la
fachada mira a -Y de Blender (+Z en Godot), hacia la calle.
Salidas: casa_a.glb, casa_b.glb, casa_c.glb, tejado_a.glb y tejado_b.glb (casas bajas
del lado cercano). Sin recursos de terceros.
"""
import math
import os
from pathlib import Path

import bpy  # bpy primero: habilita bmesh y mathutils
import bmesh
import numpy as np
from mathutils import Matrix, Vector

OUT = Path(os.environ.get("OUT_DIR", Path(__file__).resolve().parent))
np.random.seed(41)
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
    "SandDark": material("SandDark", (160, 142, 106), 0.85, var=0.06),
    "Plaster": material("Plaster", (222, 210, 182), 0.9, var=0.05, grad=0.15),
    "Timber": material("Timber", (86, 60, 40), 0.8, var=0.08),
    "Roof": material("Roof", (150, 76, 50), 0.75, var=0.12, grad=0.25),
    "RoofDark": material("RoofDark", (112, 56, 38), 0.8, var=0.08),
    "Window": material("Window", (34, 28, 22), 0.9),
    "Glow": material("Glow", (255, 196, 110), 0.4, emit=1.4),
    "Door": material("Door", (74, 48, 30), 0.8, var=0.06),
}
W, D = 6.0, 7.0


def gable_roof(name, z, height, width, depth, overhang, coll, ridge_x=True):
    """Tejado a dos aguas: prisma triangular con alero; caballete paralelo a X (calle)."""
    bm = bmesh.new()
    hw, hd = width / 2 + overhang, depth / 2 + overhang
    if ridge_x:
        pts = [(-hw, -hd, z), (hw, -hd, z), (hw, hd, z), (-hw, hd, z), (-hw, 0, z + height), (hw, 0, z + height)]
        faces = [(0, 1, 5, 4), (2, 3, 4, 5), (0, 4, 3), (1, 2, 5), (0, 3, 2, 1)]
    else:
        pts = [(-hw, -hd, z), (hw, -hd, z), (hw, hd, z), (-hw, hd, z), (0, -hd, z + height), (0, hd, z + height)]
        faces = [(1, 2, 5, 4), (3, 0, 4, 5), (0, 1, 4), (2, 3, 5), (0, 3, 2, 1)]
    vs = [bm.verts.new(p) for p in pts]
    for f in faces:
        bm.faces.new([vs[i] for i in f])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    ob = new_obj(name, me, coll)
    ob.data.materials.append(MAT["Roof"])
    return ob


def windows(parts, coll, tag, y, rows, cols, z0, dz, width, w=0.7, h=1.1, glow_every=0):
    for r in range(rows):
        for c in range(cols):
            x = -width / 2 + width * (c + 0.5) / cols
            z = z0 + r * dz
            lit = glow_every and (r + c) % glow_every == 0
            parts.append(box(f"{tag}W{r}{c}", (x, y, z), (w, 0.08, h), "Glow" if lit else "Window", coll, bevel=0.0))
            parts.append(box(f"{tag}F{r}{c}", (x, y - 0.03, z - h / 2 - 0.06), (w + 0.25, 0.14, 0.1), "Timber", coll, bevel=0.0))


def house_a():
    c = collection("CasaA")
    p = []
    p.append(box("Ground", (0, 0, 1.6), (W, D, 3.2), "Sand", c, bevel=0.03))
    p.append(box("Upper", (0, -0.25, 4.6), (W + 0.3, D + 0.5, 2.8), "Plaster", c, bevel=0.02))
    for x in (-W / 2, -W / 6, W / 6, W / 2):
        p.append(box(f"Post{x}", (x, -D / 2 - 0.52, 4.6), (0.2, 0.08, 2.8), "Timber", c, bevel=0.0))
    p.append(box("Beam", (0, -D / 2 - 0.52, 3.3), (W + 0.3, 0.1, 0.22), "Timber", c, bevel=0.0))
    p.append(gable_roof("Roof", 6.0, 2.4, W, D, 0.5, c))
    p.append(box("Door", (-1.4, -D / 2 - 0.02, 1.1), (1.1, 0.1, 2.2), "Door", c, bevel=0.0))
    p.append(cylinder("DoorArch", (-1.4, -D / 2 - 0.02, 2.2), 0.55, 0.1, (0, 1, 0), "Door", c, 12))
    windows(p, c, "G", -D / 2 - 0.03, 1, 2, 1.8, 0, W * 0.5, glow_every=2)
    p[-4].location.x += W * 0.25
    windows(p, c, "U", -D / 2 - 0.55, 1, 3, 4.8, 0, W, glow_every=3)
    p.append(box("Chimney", (1.8, 1.4, 7.6), (0.6, 0.6, 2.0), "SandDark", c, bevel=0.02))
    return finish(p, "CasaA", c)


def house_b():
    c = collection("CasaB")
    p = []
    p.append(box("Body", (0, 0, 3.6), (W, D, 7.2), "Sand", c, bevel=0.03))
    p.append(box("Band", (0, 0, 3.5), (W + 0.2, D + 0.2, 0.25), "SandDark", c, bevel=0.01))
    p.append(gable_roof("Roof", 7.2, 3.2, W, D, 0.45, c, ridge_x=False))
    p.append(box("Door", (0, -D / 2 - 0.02, 1.2), (1.3, 0.1, 2.4), "Door", c, bevel=0.0))
    p.append(cylinder("DoorArch", (0, -D / 2 - 0.02, 2.4), 0.65, 0.1, (0, 1, 0), "Door", c, 12))
    windows(p, c, "M", -D / 2 - 0.03, 2, 2, 4.4, 1.9, W * 0.8, glow_every=3)
    # Balcón de madera en el segundo piso.
    p.append(box("Balcony", (0, -D / 2 - 0.5, 5.25), (2.6, 1.0, 0.15), "Timber", c, bevel=0.0))
    for k in range(6):
        p.append(box(f"Rail{k}", (-1.2 + k * 0.48, -D / 2 - 0.95, 5.65), (0.07, 0.07, 0.8), "Timber", c, bevel=0.0))
    p.append(box("Rail", (0, -D / 2 - 0.95, 6.05), (2.6, 0.09, 0.09), "Timber", c, bevel=0.0))
    return finish(p, "CasaB", c)


def house_c():
    c = collection("CasaC")
    p = []
    p.append(box("Body", (0.6, 0, 2.6), (W - 1.2, D, 5.2), "Plaster", c, bevel=0.02))
    p.append(box("Base", (0.6, 0, 0.6), (W - 1.0, D + 0.2, 1.2), "SandDark", c, bevel=0.02))
    p.append(gable_roof("Roof", 5.2, 2.2, W - 1.2, D, 0.4, c))
    p[-1].location.x += 0.6
    # Torreón redondo en la esquina con tejado cónico.
    p.append(cylinder("Turret", (-W / 2 + 1.3, -D / 2 + 1.3, 3.6), 1.3, 7.2, (0, 0, 1), "Sand", c, 20))
    p.append(cone("TurretRoof", (-W / 2 + 1.3, -D / 2 + 1.3, 7.2), (-W / 2 + 1.3, -D / 2 + 1.3, 9.8), 1.6, "RoofDark", c, 20))
    for k in range(3):
        a = -math.pi / 2 + (k - 1) * 0.7
        x, y = -W / 2 + 1.3 + math.cos(a) * 1.31, -D / 2 + 1.3 + math.sin(a) * 1.31
        p.append(box(f"TW{k}", (x, y, 5.4), (0.35, 0.1, 0.9), "Glow" if k == 1 else "Window", c, bevel=0.0))
    p.append(box("Door", (1.4, -D / 2 - 0.02, 1.1), (1.1, 0.1, 2.2), "Door", c, bevel=0.0))
    windows(p, c, "C", -D / 2 - 0.03, 1, 2, 3.6, 0, W - 2.4, glow_every=2)
    for o in p[-4:]:
        o.location.x += 1.2
    return finish(p, "CasaC", c)


def hip_roof(name, z, height, width, depth, overhang, coll, ridge_ratio=0.45):
    """Tejado a cuatro aguas con caballete paralelo a X."""
    bm = bmesh.new()
    hw, hd = width / 2 + overhang, depth / 2 + overhang
    rx = hw * ridge_ratio
    pts = [(-hw, -hd, z), (hw, -hd, z), (hw, hd, z), (-hw, hd, z), (-rx, 0, z + height), (rx, 0, z + height)]
    faces = [(0, 1, 5, 4), (2, 3, 4, 5), (1, 2, 5), (3, 0, 4), (0, 3, 2, 1)]
    vs = [bm.verts.new(p) for p in pts]
    for f in faces:
        bm.faces.new([vs[i] for i in f])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    ob = new_obj(name, me, coll)
    ob.data.materials.append(MAT["Roof"])
    return ob


def tile_rows(parts, coll, tag, z, height, width, depth, overhang, rows=5):
    """Hileras de teja: listones oscuros sobre los dos faldones largos."""
    hd = depth / 2 + overhang
    for r in range(1, rows):
        t = r / rows
        for side in (-1, 1):
            y = side * hd * (1 - t)
            parts.append(box(f"{tag}Tile{r}{side}", (0, y, z + height * t + 0.03), (width * (1 - 0.35 * t), 0.08, 0.06), "RoofDark", coll, bevel=0.0))


## Casas bajas del lado cercano de la calle: muros de 1,4 m y tejado; la cámara las ve
## desde arriba, así que el detalle está en el tejado. Huella de 6 × 6 m.
def low_a():
    c = collection("TejadoA")
    p = []
    p.append(box("Walls", (0, 0, 0.7), (6.0, 6.0, 1.4), "Sand", c, bevel=0.02))
    p.append(hip_roof("Roof", 1.4, 1.6, 6.0, 6.0, 0.35, c))
    tile_rows(p, c, "A", 1.4, 1.6, 6.0, 6.0, 0.35)
    p.append(box("Chimney", (1.6, 1.0, 2.6), (0.55, 0.55, 1.3), "SandDark", c, bevel=0.02))
    p.append(box("Ridge", (0, 0, 3.02), (2.8, 0.18, 0.1), "RoofDark", c, bevel=0.0))
    return finish(p, "TejadoA", c)


def low_b():
    c = collection("TejadoB")
    p = []
    p.append(box("Walls", (0, 0, 0.7), (6.0, 6.0, 1.4), "Plaster", c, bevel=0.02))
    p.append(gable_roof("Roof", 1.4, 1.8, 6.0, 6.0, 0.35, c))
    tile_rows(p, c, "B", 1.4, 1.8, 6.0, 6.0, 0.35)
    p.append(box("Ridge", (0, 0, 3.22), (6.7, 0.18, 0.1), "RoofDark", c, bevel=0.0))
    # Buhardilla con ventana encendida hacia la calle (-Y).
    p.append(box("Dormer", (-1.2, -1.6, 2.2), (1.1, 1.0, 0.9), "Plaster", c, bevel=0.01))
    p.append(gable_roof("DormerRoof", 2.65, 0.45, 1.1, 1.0, 0.1, c, ridge_x=False))
    p[-1].location = (-1.2, -1.6, 0)
    p.append(box("DormerWin", (-1.2, -2.12, 2.2), (0.5, 0.06, 0.55), "Glow", c, bevel=0.0))
    return finish(p, "TejadoB", c)


for build, fname in ((house_a, "casa_a.glb"), (house_b, "casa_b.glb"), (house_c, "casa_c.glb"), (low_a, "tejado_a.glb"), (low_b, "tejado_b.glb")):
    ob = build()
    print(f"{ob.name}: TRIANGULOS {sum(len(p.vertices) - 2 for p in ob.data.polygons)}")
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(OUT / fname), export_format="GLB", use_selection=True, export_yup=True)
    print("EXPORTADO", fname)
