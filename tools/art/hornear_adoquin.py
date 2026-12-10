"""Hornea el adoquín del kit (cobble.gdshader) en dos texturas que se repiten sin costura.

Uso: python3 hornear_adoquin.py [carpeta_salida]
Salidas: cobble_albedo.png y cobble_normal.png (512 x 512, 10 x 10 adoquines por tesela).
Mismo dibujo que el shader (Voronoi con juntas de mortero, dos tonos de piedra y relieve),
pero leído de una textura: en tarjetas lentas o con renderizado por software el shader
procedural cuesta varias veces más. Recurso propio, sin material de terceros.
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image

N = 512
CELLS = 10
rng = np.random.default_rng(2412)
STONE_A = np.array([0x8a, 0x80, 0x70]) / 255.0
STONE_B = np.array([0x6c, 0x64, 0x56]) / 255.0
MORTAR = np.array([0x38, 0x31, 0x28]) / 255.0

# Puntos de Voronoi en una rejilla con jitter, periódica.
jitter = rng.random((CELLS, CELLS, 2)) * 0.8 + 0.1
tone = rng.random((CELLS, CELLS))
y, x = np.mgrid[0:N, 0:N] / N * CELLS
f1 = np.full((N, N), 9.0)
f2 = np.full((N, N), 9.0)
ident = np.zeros((N, N))
cx, cy = np.floor(x).astype(int), np.floor(y).astype(int)
for dy in (-1, 0, 1):
    for dx in (-1, 0, 1):
        gx, gy = cx + dx, cy + dy
        px = gx + jitter[gy % CELLS, gx % CELLS, 0]
        py = gy + jitter[gy % CELLS, gx % CELLS, 1]
        d = np.hypot(px - x, py - y)
        closer = d < f1
        f2 = np.where(closer, f1, np.minimum(f2, d))
        ident = np.where(closer, tone[gy % CELLS, gx % CELLS], ident)
        f1 = np.where(closer, d, f1)


def periodic_noise(scale, octaves=4):
    out = np.zeros((N, N))
    amp = 1.0
    for o in range(octaves):
        k = scale * 2 ** o
        small = np.tile(rng.random((k, k)), (3, 3))  # mosaico 3 x 3: el centro empalma sin costura
        big = np.array(Image.fromarray((small * 255).astype(np.uint8)).resize((N * 3, N * 3), Image.BICUBIC))[N:2 * N, N:2 * N] / 255.0
        out += big * amp
        amp *= 0.5
    return out / (2 - 2 ** (1 - octaves))


grain = periodic_noise(4)
joint = np.clip((f2 - f1 - 0.03) / 0.14, 0, 1)
joint = joint * joint * (3 - 2 * joint)
col = STONE_A[None, None] * (1 - ident[..., None] * 0.8) + STONE_B[None, None] * (ident[..., None] * 0.8)
col *= (0.78 + 0.34 * grain)[..., None]
col *= (0.82 + 0.18 * np.clip(1 - f1 / 0.55, 0, 1))[..., None]
albedo = MORTAR[None, None] * (1 - joint[..., None]) + col * joint[..., None]

# Relieve: abombado hacia el centro de cada adoquín, hundido en las juntas.
height = np.clip((f2 - f1) / 0.2, 0, 1) * (1 - f1 * 0.6)
gx = (np.roll(height, -1, 1) - np.roll(height, 1, 1)) * N / CELLS / 2
gy = (np.roll(height, -1, 0) - np.roll(height, 1, 0)) * N / CELLS / 2
normal = np.dstack([-gx * 0.12, -gy * 0.12, np.ones_like(gx)])
normal /= np.linalg.norm(normal, axis=2, keepdims=True)

out = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(".")
Image.fromarray((np.clip(albedo, 0, 1) * 255).astype(np.uint8)).save(out / "cobble_albedo.png")
Image.fromarray(((normal * 0.5 + 0.5) * 255).astype(np.uint8)).save(out / "cobble_normal.png")
print("HORNEADO", out / "cobble_albedo.png", out / "cobble_normal.png")
