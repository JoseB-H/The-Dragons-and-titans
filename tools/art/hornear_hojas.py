"""Texturas de hojas para el follaje de Nethergate (diseño propio a partir del video B).

Uso: python3 hornear_hojas.py   (Pillow y numpy)
Salidas en game/assets/nethergate/:
- hojas.png: mosaico continuo 512×512 de hojas superpuestas (las de delante más claras,
  huecos oscuros entre ellas), para la proyección triplanar de las copas.
- hojas_racimo.png: racimo 256×256 con transparencia, para las tarjetas que rompen
  el contorno de cada copa.
Se dibujan al doble de tamaño y se reducen para suavizar los bordes. Sin recursos de terceros.
"""
import math
import os
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

OUT = Path(os.environ.get("OUT_DIR", Path(__file__).resolve().parents[2] / "game/assets/nethergate"))
# Paleta del follaje del video B: verde hoja con luces lima y amarillas.
DARK = np.array((24, 44, 13))
MID = np.array((63, 106, 28))
BRIGHT = np.array((118, 168, 42))
LIME = np.array((176, 202, 70))


def leaf_polygon(cx, cy, length, width, angle, steps=7):
    """Hoja apuntada: dos arcos que se juntan en la punta y en el peciolo."""
    pts = []
    for side in (1, -1):
        for i in range(steps + 1):
            t = i / steps if side == 1 else 1 - i / steps
            x = (t - 0.5) * length
            y = side * math.sin(t * math.pi) ** 0.8 * width * 0.5
            pts.append((x, y))
    ca, sa = math.cos(angle), math.sin(angle)
    return [(cx + x * ca - y * sa, cy + x * sa + y * ca) for x, y in pts]


def shade(depth, rng):
    """Color de una hoja según su capa: las de atrás oscuras, las de delante claras."""
    if depth < 0.5:
        c = DARK + (MID - DARK) * (depth / 0.5)
    elif depth < 0.85:
        c = MID + (BRIGHT - MID) * ((depth - 0.5) / 0.35)
    else:
        c = BRIGHT + (LIME - BRIGHT) * ((depth - 0.85) / 0.15)
    c = c * rng.uniform(0.85, 1.12) + rng.normal(0, 6, 3)
    return tuple(int(v) for v in np.clip(c, 0, 255))


def draw_leaf(draw, x, y, length, width, angle, color):
    draw.polygon(leaf_polygon(x, y, length, width, angle), fill=color)
    # Nervio central algo más oscuro y un brillo en el borde de arriba.
    ca, sa = math.cos(angle), math.sin(angle)
    dark = tuple(max(0, int(v * 0.72)) for v in color)
    draw.line([(x - ca * length * 0.42, y - sa * length * 0.42), (x + ca * length * 0.42, y + sa * length * 0.42)], fill=dark, width=1)


def tile(size=512, count=7000, seed=7):
    rng = np.random.default_rng(seed)
    big = size * 2
    img = Image.new("RGB", (big, big), tuple(int(v) for v in DARK * 0.55))
    draw = ImageDraw.Draw(img)
    # Racimos: cada hoja pertenece a un grupo; dentro del grupo, las del centro van delante.
    centers = rng.uniform(0, big, (110, 2))
    for i in range(count):
        depth = i / count
        c = centers[rng.integers(len(centers))]
        spread = big * 0.075 * (1.25 - depth)
        x, y = c + rng.normal(0, spread, 2)
        length = rng.uniform(22, 38)
        width = length * rng.uniform(0.42, 0.55)
        angle = rng.uniform(0, math.tau)
        color = shade(min(1.0, depth + rng.normal(0, 0.08)), rng)
        for ox in (-big, 0, big):  # repite en los bordes: el mosaico no tiene costuras
            for oy in (-big, 0, big):
                if -60 < x + ox < big + 60 and -60 < y + oy < big + 60:
                    draw_leaf(draw, x + ox, y + oy, length, width, angle, color)
    return img.resize((size, size), Image.LANCZOS)


def cluster(size=256, count=420, seed=11):
    rng = np.random.default_rng(seed)
    big = size * 2
    img = Image.new("RGBA", (big, big), (40, 70, 20, 0))
    draw = ImageDraw.Draw(img)
    for i in range(count):
        depth = i / count
        r = big * 0.36 * math.sqrt(rng.uniform(0, 1)) * (1.15 - depth * 0.5)
        a = rng.uniform(0, math.tau)
        x, y = big / 2 + math.cos(a) * r, big / 2 + math.sin(a) * r * 0.85
        length = rng.uniform(34, 56)
        width = length * rng.uniform(0.42, 0.55)
        # Las hojas del borde apuntan hacia fuera, como un racimo visto de frente.
        angle = a + rng.normal(0, 0.6)
        color = shade(min(1.0, depth + rng.normal(0, 0.08)), rng) + (255,)
        draw_leaf(draw, x, y, length, width, angle, color)
    return img.resize((size, size), Image.LANCZOS)


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    tile().save(OUT / "hojas.png")
    cluster().save(OUT / "hojas_racimo.png")
    print("hojas.png y hojas_racimo.png en", OUT)
