#!/usr/bin/env python3
"""Builds the documentation diagrams in a dark and a light theme.

Each module in tools/docs/diagrams draws one figure against the theme tokens (themes.py) with the
shared components (kit.py). Output: docs/images/diagrams/<name>-dark.png and <name>-light.png,
embedded in the guides through `<picture>` so GitHub picks the one that matches the reader's theme.

    python tools/docs/buildDiagrams.py                 # every diagram
    python tools/docs/buildDiagrams.py axes ik         # only these
    python tools/docs/buildDiagrams.py --svg out/dir   # also keep the SVG sources there
    python tools/docs/buildDiagrams.py --check         # fail when a PNG is missing

Needs Pillow and rsvg-convert, and the Inter and Montserrat fonts (they are baked into the PNG).
"""
import importlib
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))
sys.path.insert(0, HERE)

from diagrams import kit  # noqa: E402
from diagrams.themes import THEMES  # noqa: E402

ORDER = ['instancing', 'axes', 'simulationStep', 'scrollFrame', 'udim2', 'ik', 'renderBudget', 'multiplayer',
         'architecture']
OUT = os.path.join(ROOT, 'docs', 'images', 'diagrams')


def build(name, svg_dir):
    module = importlib.import_module('diagrams.' + name)
    for theme in THEMES:
        canvas = kit.Canvas(theme, 1200, module.HEIGHT)
        module.draw(canvas)
        svg = canvas.svg()
        kit.render_png(svg, os.path.join(OUT, '%s-%s.png' % (name, theme)))
        if svg_dir:
            with open(os.path.join(svg_dir, '%s-%s.svg' % (name, theme)), 'w', encoding='utf-8') as f:
                f.write(svg)


def main(argv):
    svg_dir = None
    if '--svg' in argv:
        at = argv.index('--svg')
        svg_dir = argv[at + 1]
        del argv[at:at + 2]
    check = '--check' in argv
    names = [a for a in argv if not a.startswith('--')] or ORDER
    if check:
        missing = ['%s-%s.png' % (n, t) for n in ORDER for t in THEMES
                   if not os.path.exists(os.path.join(OUT, '%s-%s.png' % (n, t)))]
        print('missing diagrams: ' + ', '.join(missing) if missing else 'diagrams: all present')
        return 1 if missing else 0
    kit.ensure_dir(OUT)
    if svg_dir:
        kit.ensure_dir(svg_dir)
    for name in names:
        build(name, svg_dir)
        print('built ' + name)
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
