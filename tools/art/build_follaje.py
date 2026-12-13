"""Follaje de Nethergate (diseño propio a partir del video B del original).

En el original, las matas de hojas cubren un costado de cada pedestal y caen por el
borde del pilar, y las copas de árbol asoman sobre las paredes del cañón. Aquí cada mata
es un racimo de bolas de hojas con relieve y, encima, tarjetas de hojas que rompen el
contorno. El color de vértice guarda la oclusión (R: 0 en el interior y debajo, 1 en lo
alto y fuera) y el peso del balanceo (G: 0 en la base, 1 en las puntas).
Materiales: «Copa» (bolas), «Hojas» (tarjetas) y «Corteza» (troncos). Godot pone los
sombreadores de follaje encima (scripts/foliage.gd).

Uso: python3 build_follaje.py   (módulo bpy 5.3)  o  blender -b --python build_follaje.py
Ejes de Blender: +Z arriba, -Y es «fuera» (en Godot, +Z). Salidas en game/assets/nethergate/:
- mata_colgante.glb: tapiz que cubre el borde de un pilar y cae 3,5 m por su cara;
  origen en el borde superior.
- copa_arbol.glb: copa de árbol de unos 5 m con tronco y ramas; origen en la base del tronco.
- mata_redonda.glb: mata baja de 1,6 m; origen en el suelo.
Sin recursos de terceros.
"""
import math
import os
from pathlib import Path

import bpy  # bpy primero: habilita bmesh y mathutils
import bmesh
import numpy as np
from mathutils import Vector

OUT = Path(os.environ.get("OUT_DIR", Path(__file__).resolve().parents[2] / "game/assets/nethergate"))
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene


def material(name, rgb):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes["Principled BSDF"]
    bsdf.inputs["Base Color"].default_value = (*rgb, 1.0)
    bsdf.inputs["Roughness"].default_value = 0.85
    return mat


MAT_COPA = material("Copa", (0.12, 0.25, 0.05))
MAT_HOJAS = material("Hojas", (0.18, 0.33, 0.07))
MAT_CORTEZA = material("Corteza", (0.10, 0.07, 0.05))


class Clump:
    """Acumula bolas, tarjetas y troncos de una mata en un solo bmesh."""

    def __init__(self, seed):
        self.rng = np.random.default_rng(seed)
        self.bm = bmesh.new()
        self.color = self.bm.loops.layers.color.new("Col")
        self.uv = self.bm.loops.layers.uv.new("UVMap")
        self.puffs = []  # (centro, radio) para la oclusión y las tarjetas
        self.normals = {}  # cara de tarjeta -> normal que debe llevar
        self.height = (0.0, 1.0)

    def puff(self, center, radius, squash=0.75):
        self.puffs.append((Vector(center), radius))
        rng = self.rng
        # Solo los vértices que devuelve la operación: comparar con un conjunto previo falla,
        # porque bmesh recoloca sus datos y todas las bolas acabarían en el mismo sitio.
        new = bmesh.ops.create_icosphere(self.bm, subdivisions=3, radius=radius)["verts"]
        # Relieve de racimos: suma de ondas en direcciones al azar (8-14 bultos por bola).
        dirs = rng.normal(size=(9, 3))
        dirs /= np.linalg.norm(dirs, axis=1, keepdims=True)
        freq = rng.uniform(2.2, 4.0, 9)
        phase = rng.uniform(0, math.tau, 9)
        for v in new:
            n = np.array(v.co.normalized())
            bump = sum(math.sin(freq[i] * float(n @ dirs[i]) * math.pi + phase[i]) for i in range(9)) / 9.0
            fine = math.sin(n[0] * 17 + n[1] * 11) * math.sin(n[2] * 13 - n[0] * 7)
            r = radius * (1.0 + 0.22 * bump + 0.05 * fine)
            co = Vector(n) * r
            if co.z < 0:
                co.z *= squash  # base aplastada: las bolas se apoyan unas en otras
            v.co = co + Vector(center)
        for f in {f for v in new for f in v.link_faces}:
            f.material_index = 0
            f.smooth = True

    def cards(self, per_puff=7):
        """Tarjetas de hojas sobre la superficie de cada bola, algo inclinadas hacia fuera."""
        rng = self.rng
        for center, radius in self.puffs:
            for _ in range(per_puff):
                d = Vector(rng.normal(size=3)).normalized()
                if d.z < -0.35:
                    d.z = -d.z * 0.5  # casi ninguna por debajo
                d.normalize()
                at = center + d * radius * rng.uniform(1.05, 1.25)
                size = radius * rng.uniform(0.6, 0.95)
                # Plano tangente girado al azar y abierto 35° hacia fuera.
                t1 = d.cross(Vector((0, 0, 1)))
                if t1.length < 0.1:
                    t1 = Vector((1, 0, 0))
                t1.normalize()
                t2 = d.cross(t1).normalized()
                spin = rng.uniform(0, math.tau)
                u = (t1 * math.cos(spin) + t2 * math.sin(spin))
                w = d.cross(u).normalized()
                w = (w * math.cos(0.6) + d * math.sin(0.6)).normalized()
                corners = [at + (u * sx + w * sy) * size * 0.5 for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
                verts = [self.bm.verts.new(c) for c in corners]
                face = self.bm.faces.new(verts)
                for loop, uv in zip(face.loops, ((0, 1), (1, 1), (1, 0), (0, 0))):
                    loop[self.uv].uv = uv
                face.material_index = 1
                face.smooth = True
                self.normals[face] = d

    def branch(self, start, end, r0, r1, sides=7):
        start, end = Vector(start), Vector(end)
        axis = (end - start).normalized()
        side = axis.cross(Vector((0, 0, 1)))
        if side.length < 0.1:
            side = Vector((1, 0, 0))
        side.normalize()
        up = axis.cross(side).normalized()
        rings = []
        for k, (p, r) in enumerate(((start, r0), (start.lerp(end, 0.5), (r0 + r1) * 0.55), (end, r1))):
            wob = 1.0 + (0.12 if k == 1 else 0.0)
            ring = [self.bm.verts.new(p + (side * math.cos(a) + up * math.sin(a)) * r * wob * (1 + 0.1 * math.sin(a * 3 + k)))
                    for a in np.linspace(0, math.tau, sides, endpoint=False)]
            rings.append(ring)
        for a, b in zip(rings, rings[1:]):
            for s in range(sides):
                f = self.bm.faces.new((a[s], a[(s + 1) % sides], b[(s + 1) % sides], b[s]))
                f.material_index = 2
                f.smooth = True

    def shade(self):
        """Oclusión y peso del balanceo en el color de vértice."""
        zs = [v.co.z for v in self.bm.verts]
        low, high = min(zs), max(zs)
        span = max(high - low, 0.01)
        mid = sum((c for c, _ in self.puffs), Vector()) / max(len(self.puffs), 1)
        reach = max(((c - mid).length + r) for c, r in self.puffs) if self.puffs else 1.0
        for face in self.bm.faces:
            for loop in face.loops:
                co = loop.vert.co
                if face.material_index == 2:
                    ao = 0.35 + 0.4 * (co.z - low) / span
                    sway = 0.0
                else:
                    n = self.normals.get(face, loop.vert.normal)
                    up = (n.z + 1.0) * 0.5
                    out = min(1.0, (co - mid).length / reach)
                    height = (co.z - low) / span
                    # Huecos entre bolas: cerca de otra bola que no es la suya, más oscuro.
                    buried = 0.0
                    for c, r in self.puffs:
                        dist = (co - c).length
                        if dist < r * 0.98:
                            buried = max(buried, 1.0 - dist / r)
                    ao = 0.18 + 0.45 * up ** 0.9 + 0.25 * out + 0.12 * height - 0.6 * buried
                    sway = 0.25 + 0.75 * max(out, height)
                loop[self.color] = (max(0.05, min(1.0, ao)), max(0.0, min(1.0, sway)), 0.0, 1.0)

    def build(self, name):
        self.shade()
        bmesh.ops.recalc_face_normals(self.bm, faces=[f for f in self.bm.faces if f.material_index != 1])
        me = bpy.data.meshes.new(name)
        for mat in (MAT_COPA, MAT_HOJAS, MAT_CORTEZA):
            me.materials.append(mat)
        self.bm.to_mesh(me)
        cards = [f.index for f in self.bm.faces if f.material_index == 1]
        normals_by_face = {f.index: self.normals[f] for f in self.normals}
        self.bm.free()
        # Normales propias: las tarjetas toman la normal de su bola, para iluminarse igual.
        custom = []
        for poly in me.polygons:
            for li in poly.loop_indices:
                if poly.index in normals_by_face:
                    custom.append(tuple(normals_by_face[poly.index]))
                else:
                    custom.append(tuple(me.vertices[me.loops[li].vertex_index].normal))
        me.normals_split_custom_set(custom)
        me.color_attributes.active_color = me.color_attributes["Col"]
        ob = bpy.data.objects.new(name, me)
        scene.collection.objects.link(ob)
        print(f"{name}: {len(me.polygons)} caras ({len(cards)} tarjetas), {sum(len(p.vertices) - 2 for p in me.polygons)} triángulos")
        return ob


def export(ob, fname):
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    bpy.context.view_layer.objects.active = ob
    bpy.ops.export_scene.gltf(filepath=str(OUT / fname), export_format="GLB", use_selection=True,
                              export_yup=True, export_vertex_color="NAME", export_vertex_color_name="Col",
                              export_all_vertex_colors=False,
                              export_normals=True)


def hanging_bush():
    """Tapiz sobre el borde: masa arriba (hacia dentro, +Y) y cascada por la cara (-Y)."""
    c = Clump(31)
    rng = c.rng
    for i in range(6):  # masa superior a lo largo del borde
        x = -1.6 + i * 0.64 + rng.uniform(-0.2, 0.2)
        c.puff((x, rng.uniform(0.2, 0.9), rng.uniform(0.0, 0.25)), rng.uniform(0.55, 0.75))
    # Cascada que cae por la cara del pilar: filas solapadas, cada vez más estrechas, con
    # alguna lengua que baja más que el resto.
    for row in range(7):
        t = (row + 1) / 7
        width = 1.7 * (1.0 - 0.55 * t)
        count = max(1, round(width / 0.55))
        for k in range(count):
            x = (-width / 2 + (k + 0.5) * width / count) + rng.uniform(-0.15, 0.15)
            c.puff((x, -0.3 - 0.15 * t + rng.uniform(-0.08, 0.08), -t * 3.0 + rng.uniform(-0.1, 0.1)),
                   rng.uniform(0.5, 0.62) * (1.0 - 0.3 * t), squash=0.9)
    c.puff((rng.uniform(-0.4, 0.4), -0.35, -3.6), 0.38, squash=0.9)
    c.cards(6)
    return c.build("MataColgante")


def tree_crown():
    c = Clump(57)
    rng = c.rng
    tips = []
    for k in range(4):
        a = k * math.tau / 4 + rng.uniform(-0.4, 0.4)
        tips.append((math.cos(a) * 1.5, math.sin(a) * 1.5, 3.0 + rng.uniform(-0.2, 0.3)))
    # Copa: anillo de bolas grandes sobre las ramas y otras más pequeñas encima.
    for k, tip in enumerate(tips):
        c.puff((tip[0] * 1.05, tip[1] * 1.05, tip[2] + 0.3), rng.uniform(1.25, 1.5))
    for k in range(5):
        a = k * math.tau / 5 + 0.3
        c.puff((math.cos(a) * 0.9, math.sin(a) * 0.9, 4.3 + rng.uniform(-0.2, 0.2)), rng.uniform(0.95, 1.15))
    c.puff((0.1, 0.0, 5.0), 1.0)
    # Tronco y ramas después de las bolas, para que la copa tape el arranque de las ramas.
    c.branch((0, 0, -0.4), (0.15, 0.1, 2.2), 0.42, 0.26)
    for tip in tips:
        c.branch((0.15, 0.1, 2.0), tip, 0.22, 0.1, sides=6)
    c.cards(6)
    return c.build("CopaArbol")


def round_bush():
    c = Clump(73)
    rng = c.rng
    c.puff((0, 0, 0.55), 0.75)
    for k in range(4):
        a = k * math.tau / 4 + rng.uniform(-0.3, 0.3)
        c.puff((math.cos(a) * 0.6, math.sin(a) * 0.6, 0.35), rng.uniform(0.45, 0.58))
    c.cards(5)
    return c.build("MataRedonda")


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    export(hanging_bush(), "mata_colgante.glb")
    export(tree_crown(), "copa_arbol.glb")
    export(round_bush(), "mata_redonda.glb")
