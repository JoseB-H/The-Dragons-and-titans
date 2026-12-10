"""Hornea el suelo de Mire Bog: barro, musgo y charcos, en una textura que se repite.

Uso: python3 hornear_lodo.py [carpeta_salida]
Salida: lodo_albedo.png (512 x 512, sin costuras). Recurso propio, sin material de terceros.
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image

N = 512
rng = np.random.default_rng(77)
MUD = np.array([0x4a, 0x3f, 0x30]) / 255.0
MOSS = np.array([0x46, 0x55, 0x34]) / 255.0
WET = np.array([0x2c, 0x2c, 0x24]) / 255.0


def periodic_noise(scale, octaves=5):
    out = np.zeros((N, N))
    amp, total = 1.0, 0.0
    for o in range(octaves):
        k = scale * 2 ** o
        small = np.tile(rng.random((k, k)), (3, 3))  # mosaico 3 x 3: el centro empalma
        big = np.array(Image.fromarray((small * 255).astype(np.uint8)).resize((N * 3, N * 3), Image.BICUBIC))[N:2 * N, N:2 * N] / 255.0
        out += big * amp
        total += amp
        amp *= 0.5
    return out / total


def smooth(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


moss = smooth(0.48, 0.58, periodic_noise(3))
wet = smooth(0.56, 0.64, periodic_noise(4))
grain = periodic_noise(16, 3)
col = MUD[None, None] * (1 - moss[..., None]) + MOSS[None, None] * moss[..., None]
col = col * (1 - wet[..., None] * 0.8) + WET[None, None] * wet[..., None] * 0.8
col *= (0.8 + 0.35 * grain)[..., None]
out = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(".")
Image.fromarray((np.clip(col, 0, 1) * 255).astype(np.uint8)).save(out / "lodo_albedo.png")
print("HORNEADO", out / "lodo_albedo.png")
