#!/usr/bin/env python3
"""Puts the diagrams of docs/images/diagrams into the guides.

Every diagram is embedded as a `<picture>` with a dark and a light PNG, so GitHub (and any viewer
that honours `prefers-color-scheme`) shows the one that fits the reader's theme. A block is placed
after a given anchor line of a guide and is wrapped in `<!-- diagram:name -->` markers, so running
the script again replaces the block instead of adding a second one. `--check` fails when a guide
lacks its block.

    python tools/docs/embedDiagrams.py [--check]
"""
import os
import re
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

# name -> (guide, text of the line after which the block goes, alt text module attribute)
PLACES = [
    ('instancing', 'docs/guides/rendering/instancing.md', 'draws a mesh several times for your own render code.'),
    ('axes', 'docs/guides/physics/physics2D.md', 'counterclockwise degrees and degrees/second. They are independent of UDim2 UI layout.'),
    ('simulationStep', 'docs/guides/physics/physics2D.md', 'pauses only that physical world. Existing scene mains pass both deltas.'),
    ('scrollFrame', 'docs/guides/ui/scrolling.md', '## Swipe feel: inertia, elastic ends, mouse swipe'),
    ('udim2', 'docs/guides/ui/uiLayout.md', 'resolved width/height, usually 0..1; default is `{0,0}` for widgets.'),
    ('ik', 'docs/guides/animation/ik.md', '## Solvers'),
    ('renderBudget', 'docs/guides/rendering/renderQuality.md', 'are snapped to physical target pixels without changing layout/hit rectangles.'),
    ('multiplayer', 'docs/guides/development/multiplayer.md', 'what the server replicates. Everything is plain Lua tables, so it works with any node type.'),
    ('architecture', 'docs/architecture.md', 'The dependency direction is project'),
]


def block(name, alt, guide):
    relative = os.path.relpath(os.path.join(ROOT, 'docs', 'images', 'diagrams'),
                               os.path.dirname(os.path.join(ROOT, guide))).replace(os.sep, '/')
    return (
        '<!-- diagram:%(n)s -->\n<p align="center"><picture>\n'
        '<source media="(prefers-color-scheme: dark)" srcset="%(p)s/%(n)s-dark.png">\n'
        '<img alt="%(a)s" src="%(p)s/%(n)s-light.png" width="900">\n</picture></p>\n'
        '<!-- /diagram:%(n)s -->\n' % {'n': name, 'p': relative, 'a': alt}
    )


def main(check):
    import importlib
    problems = []
    for name, guide, anchor in PLACES:
        alt = importlib.import_module('diagrams.' + name).ALT
        path = os.path.join(ROOT, guide)
        with open(path, newline='', encoding='utf-8') as handle:
            text = handle.read()
        eol = '\r\n' if '\r\n' in text else '\n'
        text = text.replace('\r\n', '\n')
        fresh = block(name, alt, guide)
        pattern = re.compile(r'<!-- diagram:%s -->.*?<!-- /diagram:%s -->\n' % (name, name), re.S)
        if pattern.search(text):
            updated = pattern.sub(lambda _: fresh, text)
        else:
            at = text.find(anchor)
            if at < 0:
                problems.append('anchor not found: %s in %s' % (anchor[:40], guide))
                continue
            end = text.index('\n', at) + 1
            gap = '' if text[end:end + 1] == '\n' else '\n'
            updated = text[:end] + '\n' + fresh + gap + text[end:]
        if updated != text:
            if check:
                problems.append('missing or stale: %s in %s' % (name, guide))
            else:
                with open(path, 'w', newline='', encoding='utf-8') as handle:
                    handle.write(updated.replace('\n', eol))
    for line in problems:
        print(line)
    print('diagrams: %d embedded' % (len(PLACES) - len(problems)))
    return 1 if problems else 0


if __name__ == '__main__':
    sys.exit(main('--check' in sys.argv))
