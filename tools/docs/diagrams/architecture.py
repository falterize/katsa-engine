NAME = 'architecture'
HEIGHT = 780
ALT = ('The layers of a Katsa project: project and plugins on top, the project runtime '
       'beside them, the katsa platform layer, then native code and vendor libraries; dependencies '
       'point down.')


def layer(c, x, y, w, h, head, lines):
    t = c.t
    c.rect(x, y, w, h, t['tile'], 16)
    c.text(x + 28, y + 36, head, 18, t['text'], 700)
    for i, line in enumerate(lines):
        c.text(x + 28, y + 62 + i * 20, line, 13, t['muted'], 500)


def draw(c):
    t = c.t
    c.title('Architecture', 'Dependencies point down; the core never requires a plugin')
    c.card(40, 160, 1120, 470)
    w = (1056 - 30) / 3
    cols = [72 + i * (w + 15) for i in range(3)]
    layer(c, cols[0], 188, w, 100, 'Project', ['scenes, game code, assets', 'examples: a separate repository'])
    layer(c, cols[1], 188, w, 100, 'Plugins', ['ads, ik, lod, pathfinding,', 'ragdoll, uiStyler, imgui'])
    layer(c, cols[2], 188, w, 100, 'Project runtime', ['Game, startup, F4 menu, editor,', 'navigation: examples game/runtime'])
    for x in cols:
        c.line(x + w / 2, 292, x + w / 2, 318, t['line'], 2, arrow=True)
    layer(c, 72, 322, 1056, 90, 'Engine  (source/engine)',
          ['core, scenes, nodes, world, physics, graphics, animation, ui, input, net, debug'])
    c.line(600, 416, 600, 442, t['line'], 2, arrow=True)
    layer(c, 72, 446, 1056, 90, 'katsa  (source/katsa)',
          ['SDL2 window, OpenGL, audio, filesystem, threads, processes, net'])
    c.line(600, 540, 600, 556, t['line'], 2, arrow=True)
    c.rect(72, 560, 1056, 48, t['tile'], 16)
    c.text(100, 590, 'native and vendor: Box2D, Jolt, Oimo, stb, ENet and our own C code', 14,
           t['muted'], 500)

    c.card(40, 650, 1120, 100)
    c.text(72, 686, 'Rules', 15, t['text'], 700)
    x = 72
    for label in ('Plugins require the engine, never the reverse', 'source/ never requires the project',
                  'Third-party code stays in vendor'):
        x += c.pill(x, 700, label, 'accent') + 10
