#!/usr/bin/env python3
"""Generates the game's textures (prototype grids, crates, concrete, particles, crosshair bits).

Everything is procedural, so the repository holds no art that cannot be rebuilt:

    python tools/generateTextures.py assets/textures
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

RNG = np.random.default_rng(7)


def save(array, path):
    Image.fromarray(np.clip(array, 0, 255).astype('uint8')).save(path)


def noise(size, scale, octaves=4):
    """Tileable value noise in 0..1."""
    total = np.zeros((size, size))
    amplitude, norm = 1.0, 0.0
    for octave in range(octaves):
        cells = max(2, int(size / scale) * (2 ** octave))
        grid = RNG.random((cells, cells))
        image = Image.fromarray((grid * 255).astype('uint8')).resize((size, size), Image.BICUBIC)
        total += np.asarray(image) / 255.0 * amplitude
        norm += amplitude
        amplitude *= 0.5
    return total / norm


def tint(gray, color):
    return np.stack([gray * c for c in color], axis=-1)


def grid_texture(size, base, line, step):
    """The classic prototype grid: coloured field, darker lines every `step` pixels."""
    gray = 0.85 + noise(size, 16) * 0.15
    image = tint(gray, base) * 255
    for i in range(0, size, step):
        image[i : i + 1, :, :] = np.array(line) * 255
        image[:, i : i + 1, :] = np.array(line) * 255
    image[0:2, :, :] = np.array(line) * 255
    image[:, 0:2, :] = np.array(line) * 255
    return image


def concrete(size):
    gray = 0.55 + noise(size, 8, 5) * 0.35
    speckle = RNG.random((size, size)) * 0.08
    image = tint(gray + speckle, (0.82, 0.84, 0.88)) * 255
    return image


def floor_tiles(size):
    image = tint(0.45 + noise(size, 16, 4) * 0.35, (0.55, 0.58, 0.62)) * 255
    step = size // 4
    for i in range(0, size, step):
        image[i : i + 2, :, :] *= 0.45
        image[:, i : i + 2, :] *= 0.45
    return image


def crate(size, wood=True):
    base = (0.78, 0.55, 0.3) if wood else (0.45, 0.55, 0.45)
    gray = 0.7 + noise(size, 6, 4) * 0.3
    image = tint(gray, base) * 255
    # Planks: horizontal grain lines and a darker frame with a cross brace.
    for y in range(0, size, size // 8):
        image[y : y + 1, :, :] *= 0.6
    frame = size // 8
    image[:frame, :, :] *= 0.55
    image[-frame:, :, :] *= 0.55
    image[:, :frame, :] *= 0.55
    image[:, -frame:, :] *= 0.55
    img = Image.fromarray(np.clip(image, 0, 255).astype('uint8'))
    draw = ImageDraw.Draw(img)
    draw.line([(frame, frame), (size - frame, size - frame)], fill=(90, 60, 30), width=size // 10)
    draw.line([(size - frame, frame), (frame, size - frame)], fill=(90, 60, 30), width=size // 10)
    return np.asarray(img).astype(float)


def target(size):
    """Bullseye rings on a white field."""
    img = Image.new('RGB', (size, size), (235, 235, 230))
    draw = ImageDraw.Draw(img)
    c = size / 2
    colors = [(210, 40, 40), (240, 240, 235), (210, 40, 40), (240, 240, 235), (210, 40, 40)]
    for i, color in enumerate(colors):
        r = c * (1 - i * 0.19) - 1
        draw.ellipse([c - r, c - r, c + r, c + r], fill=color)
    draw.ellipse([c - 3, c - 3, c + 3, c + 3], fill=(30, 30, 30))
    arr = np.asarray(img).astype(float)
    return arr * (0.92 + noise(size, 8, 3)[..., None] * 0.08)


def hazard(size):
    img = Image.new('RGB', (size, size), (30, 30, 30))
    draw = ImageDraw.Draw(img)
    for i in range(-size, size * 2, size // 4):
        draw.polygon(
            [(i, 0), (i + size // 8, 0), (i + size // 8 + size, size), (i + size, size)],
            fill=(240, 190, 20),
        )
    return np.asarray(img).astype(float)


def radial(size, power, color, ring=False):
    """RGBA soft round sprite: white-hot center falling off by `power`."""
    y, x = np.mgrid[0:size, 0:size]
    d = np.hypot(x - size / 2 + 0.5, y - size / 2 + 0.5) / (size / 2)
    d = np.clip(d, 0, 1)
    if ring:
        alpha = np.clip(1 - np.abs(d - 0.8) * 5, 0, 1)
    else:
        alpha = np.clip(1 - d, 0, 1) ** power
    out = np.zeros((size, size, 4))
    out[..., 0] = color[0]
    out[..., 1] = color[1]
    out[..., 2] = color[2]
    out[..., 3] = alpha * 255
    return out


def smoke(size):
    n = noise(size, 12, 4)
    y, x = np.mgrid[0:size, 0:size]
    d = np.clip(np.hypot(x - size / 2, y - size / 2) / (size / 2), 0, 1)
    alpha = np.clip((1 - d) * 1.6 - (1 - n) * 0.6, 0, 1) ** 1.2
    out = np.zeros((size, size, 4))
    out[..., :3] = 255
    out[..., 3] = alpha * 255
    return out


def spark(size):
    """A streak: bright thin core, used with velocity orientation."""
    y, x = np.mgrid[0:size, 0:size]
    dx = np.abs(x - size / 2 + 0.5) / (size / 2)
    dy = np.abs(y - size / 2 + 0.5) / (size / 2)
    alpha = np.clip(1 - dx * 5, 0, 1) * np.clip(1 - dy, 0, 1) ** 0.6
    out = np.zeros((size, size, 4))
    out[..., :3] = 255
    out[..., 3] = alpha * 255
    return out


def star(size):
    """A muzzle-flash star with spikes."""
    img = Image.new('L', (size, size), 0)
    draw = ImageDraw.Draw(img)
    c = size / 2
    import math

    points = []
    for i in range(16):
        r = c * (0.98 if i % 2 == 0 else 0.28) * (1.0 if i % 4 else 0.8)
        a = math.pi * 2 * i / 16
        points.append((c + math.cos(a) * r, c + math.sin(a) * r))
    draw.polygon(points, fill=255)
    img = img.filter(ImageFilter.GaussianBlur(size / 40))
    a = np.asarray(img).astype(float)
    y, x = np.mgrid[0:size, 0:size]
    d = np.clip(np.hypot(x - c, y - c) / c, 0, 1)
    out = np.zeros((size, size, 4))
    out[..., :3] = 255
    out[..., 3] = np.clip(a * (1.0 - d * 0.4) + (1 - d) ** 3 * 255, 0, 255)
    return out


def scorch(size):
    """A bullet hole: dark soft blotch with a few cracks. RGBA."""
    y, x = np.mgrid[0:size, 0:size]
    d = np.clip(np.hypot(x - size / 2, y - size / 2) / (size / 2), 0, 1)
    n = noise(size, 6, 3)
    alpha = np.clip((1 - d) * 1.5 - n * 0.5, 0, 1) ** 0.8
    core = np.clip(1 - d * 3, 0, 1)
    out = np.zeros((size, size, 4))
    out[..., :3] = 12 + (1 - core)[..., None] * 18
    out[..., 3] = alpha * 235
    return out


def metal_dent(size):
    """A bright-rimmed dent with a dark center, for hits on metal."""
    y, x = np.mgrid[0:size, 0:size]
    d = np.clip(np.hypot(x - size / 2, y - size / 2) / (size / 2), 0, 1)
    rim = np.clip(1 - np.abs(d - 0.45) * 7, 0, 1)
    core = np.clip(1 - d * 2.4, 0, 1)
    out = np.zeros((size, size, 4))
    out[..., :3] = (35 + rim[..., None] * 170) * (1 - core[..., None] * 0.8)
    out[..., 3] = np.clip((rim * 0.8 + core) * 255, 0, 235) * (d < 0.8)
    return out


def blood(size):
    """A splatter: a dark red blotch with satellite drops. RGBA."""
    img = Image.new('L', (size, size), 0)
    draw = ImageDraw.Draw(img)
    c = size / 2
    draw.ellipse([c - size * 0.2, c - size * 0.2, c + size * 0.2, c + size * 0.2], fill=255)
    for _ in range(26):
        angle = RNG.random() * 6.283
        dist = RNG.random() * size * 0.38 + size * 0.1
        r = RNG.random() * size * 0.05 + 1.5
        px, py = c + np.cos(angle) * dist, c + np.sin(angle) * dist
        draw.ellipse([px - r, py - r, px + r, py + r], fill=255)
        draw.line([c, c, px, py], fill=255, width=max(1, int(r * 0.7)))
    img = img.filter(ImageFilter.GaussianBlur(size / 90))
    a = np.asarray(img).astype(float)
    out = np.zeros((size, size, 4))
    out[..., 0] = 120
    out[..., 1] = 8
    out[..., 2] = 10
    out[..., 3] = np.clip(a * 1.3 - 40, 0, 235)
    return out


def droplet(size):
    y, x = np.mgrid[0:size, 0:size]
    d = np.clip(np.hypot(x - size / 2 + 0.5, y - size / 2 + 0.5) / (size / 2), 0, 1)
    out = np.zeros((size, size, 4))
    out[..., :3] = 255
    out[..., 3] = np.clip((1 - d) * 3, 0, 1) * 255
    return out


def vignette(width, height):
    y, x = np.mgrid[0:height, 0:width]
    nx = (x / width - 0.5) * 2
    ny = (y / height - 0.5) * 2
    d = np.clip(np.hypot(nx * 0.8, ny), 0, 1.4)
    alpha = np.clip((d - 0.45) / 0.9, 0, 1) ** 1.6
    out = np.zeros((height, width, 4))
    out[..., 3] = alpha * 255
    return out


def white(size):
    return np.full((size, size, 4), 255.0)


def grime(array, strength=1.0):
    """Makes a clean texture dirty and run down: faded colour, damp stains, rust drips and specks."""
    size = array.shape[0]
    gray = array.mean(axis=-1, keepdims=True)
    out = gray + (array - gray) * 0.5  # most of the colour is gone
    out *= 0.62
    stains = noise(size, 24, 4)[..., None]
    out *= 1.0 - strength * 0.55 * np.clip((stains - 0.35) * 2.0, 0, 1)
    # Long vertical drips, darker and rust coloured, from a few seeded columns.
    drips = np.zeros((size, size))
    for _ in range(max(2, size // 20)):
        x = int(RNG.integers(0, size))
        top = int(RNG.integers(0, size))
        length = int(RNG.integers(size // 4, size))
        for y in range(length):
            drips[(top + y) % size, x] = max(drips[(top + y) % size, x], 1.0 - y / length)
    drips = np.asarray(Image.fromarray((drips * 255).astype('uint8')).filter(ImageFilter.GaussianBlur(0.8))) / 255.0
    rust = np.array([0.55, 0.28, 0.12])
    out = out * (1 - 0.6 * drips[..., None] * strength) + 255 * rust * 0.25 * drips[..., None] * strength
    specks = (RNG.random((size, size)) > 0.985)[..., None] * 40.0
    return out - specks


def main(folder):
    out = Path(folder)
    out.mkdir(parents=True, exist_ok=True)
    save(grime(grid_texture(128, (0.78, 0.8, 0.84), (0.35, 0.37, 0.42), 32)), out / 'gridGrey.png')
    save(grime(grid_texture(128, (0.95, 0.55, 0.25), (0.55, 0.28, 0.1), 32)), out / 'gridOrange.png')
    save(grime(grid_texture(128, (0.35, 0.6, 0.85), (0.15, 0.3, 0.5), 32)), out / 'gridBlue.png')
    save(grime(concrete(128)), out / 'concrete.png')
    save(grime(floor_tiles(128)), out / 'floor.png')
    save(grime(crate(128)), out / 'crateWood.png')
    save(grime(crate(128, wood=False)), out / 'crateMetal.png')
    save(target(128), out / 'target.png')
    save(grime(hazard(128)), out / 'hazard.png')
    save(radial(64, 2.0, (255, 255, 255)), out / 'glow.png')
    save(radial(64, 1.0, (255, 255, 255), ring=True), out / 'ring.png')
    save(smoke(64), out / 'smoke.png')
    save(spark(64), out / 'spark.png')
    save(star(128), out / 'flash.png')
    save(scorch(64), out / 'bulletHole.png')
    save(metal_dent(64), out / 'bulletHoleMetal.png')
    save(blood(128), out / 'bloodSplat.png')
    save(droplet(32), out / 'droplet.png')
    save(vignette(256, 144), out / 'vignette.png')
    save(white(8), out / 'white.png')


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else 'assets/textures')
