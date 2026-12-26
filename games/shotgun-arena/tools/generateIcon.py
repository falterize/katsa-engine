"""Draws the game icon: a shotgun silhouette on a rusty, dirty background, as 64 x 64 pixel art
scaled up with hard pixels. Usage: python3 tools/generateIcon.py assets/icon.png"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

RNG = np.random.default_rng(21)
N = 64


def main(path):
    yy, xx = np.mgrid[0:N, 0:N]
    distance = np.hypot(xx - N / 2, yy - N / 2) / (N / 2)
    base = np.zeros((N, N, 3))
    glow = np.clip(1.15 - distance, 0, 1) ** 1.6
    base[..., 0] = 26 + glow * 120
    base[..., 1] = 14 + glow * 46
    base[..., 2] = 12 + glow * 22
    base += RNG.normal(0, 6, (N, N, 1))
    image = Image.fromarray(np.clip(base, 0, 255).astype('uint8'))
    # The gun runs from the lower left (stock) to the upper right (muzzle). Each part is a thick line
    # with a lighter rim drawn first, so the silhouette stays readable on the dark background.
    image = image.convert('RGBA')
    draw = ImageDraw.Draw(image)
    rim = (150, 82, 48, 255)
    parts = [
        ((6, 56), (22, 42), 9, (26, 14, 10, 255)),  # stock
        ((20, 44), (36, 30), 6, (18, 14, 14, 255)),  # receiver
        ((34, 32), (60, 8), 4, (14, 12, 12, 255)),  # barrel
        ((32, 35), (54, 15), 3, (30, 24, 22, 255)),  # magazine tube
        ((30, 38), (40, 29), 7, (52, 28, 18, 255)),  # pump
    ]
    for start, end, width, color in parts:
        draw.line([start, end], fill=rim, width=width + 2)
    for start, end, width, color in parts:
        draw.line([start, end], fill=color, width=width)
    # A muzzle flash beyond the barrel.
    for r, color in ((6, (120, 50, 20, 255)), (4, (230, 140, 40, 255)), (2, (255, 235, 170, 255))):
        draw.ellipse([60 - r, 8 - r, 60 + r, 8 + r], fill=color)
    image = image.resize((256, 256), Image.NEAREST)
    Path(path).parent.mkdir(parents=True, exist_ok=True)
    image.convert('RGB').save(path)


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else 'assets/icon.png')
