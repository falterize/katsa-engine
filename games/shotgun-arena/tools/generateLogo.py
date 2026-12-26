"""Draws the title logo: chunky, scratched, blood-rusted lettering as low resolution pixel art
scaled up with hard pixels, on a transparent background. The menu adds the motion blur at run
time (assets/shaders/logoBlur.glsl). Usage: python3 tools/generateLogo.py assets/textures/logo.png"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

RNG = np.random.default_rng(13)
W, H, SCALE = 256, 96, 4
FONT = '/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'


def layer(text, size, y, tracking):
    image = Image.new('L', (W, H), 0)
    draw = ImageDraw.Draw(image)
    font = ImageFont.truetype(FONT, size)
    widths = [draw.textlength(c, font=font) + tracking for c in text]
    x = (W - sum(widths) + tracking) / 2
    for c, w in zip(text, widths):
        draw.text((x, y), c, font=font, fill=255)
        x += w
    return np.asarray(image) > 110


def main(path):
    top = layer('SHOTGUN', 40, 2, 1)
    bottom = layer('ARENA', 30, 52, 9)
    mask = top | bottom
    out = np.zeros((H, W, 4))
    # Bone-coloured letters, darker towards the bottom of each line, with a rust shadow offset.
    shadow = np.roll(np.roll(mask, 2, axis=0), 2, axis=1) & ~mask
    out[shadow] = (60, 18, 10, 255)
    yy = np.mgrid[0:H, 0:W][0]
    shade = 0.55 + 0.45 * (1 - ((yy % 50) / 50.0))
    for i, base in enumerate((200, 188, 160)):
        out[..., i] = np.where(mask, base * shade + RNG.normal(0, 8, (H, W)), out[..., i])
    out[mask, 3] = 255
    # Blood and rust stains along the letters, scratches that cut through them, and a few specks.
    stain = RNG.random((H, W)) > 0.93
    out[mask & stain, :3] = (120, 28, 18)
    for _ in range(26):
        x, y = int(RNG.integers(0, W)), int(RNG.integers(0, H))
        for k in range(int(RNG.integers(6, 22))):
            if 0 <= x + k < W and 0 <= y + k // 3 < H:
                out[y + k // 3, x + k, 3] = 0
    for _ in range(14):
        x = int(RNG.integers(0, W))
        top_y = int(RNG.integers(0, H))
        for k in range(int(RNG.integers(5, 30))):
            if top_y + k < H and mask[top_y, x]:
                out[top_y + k, x, :3] = (110, 20, 14)
                out[top_y + k, x, 3] = 255
    image = Image.fromarray(np.clip(out, 0, 255).astype('uint8'), 'RGBA').resize((W * SCALE, H * SCALE), Image.NEAREST)
    Path(path).parent.mkdir(parents=True, exist_ok=True)
    image.save(path)


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else 'assets/textures/logo.png')
