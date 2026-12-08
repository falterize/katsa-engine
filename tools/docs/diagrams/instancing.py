NAME = 'instancing'
HEIGHT = 660
ALT = ('Four different meshes need four draw calls; four identical meshes with different '
       'matrices are drawn by one drawInstanced call.')

TILE, GAP, TOP = 105, 22, 280


def shape(c, kind, cx, cy, color):
    if kind == 'circle':
        c.circle(cx, cy, 25, color)
    elif kind == 'square':
        c.rect(cx - 24, cy - 24, 48, 48, color, 8)
    elif kind == 'tri':
        c.path('M%s %sL%s %sH%s Z' % (cx, cy - 28, cx + 28, cy + 22, cx - 28), color, 6, color)
    else:
        c.rect(cx - 20, cy - 20, 40, 40, color, 6, extra='transform="rotate(45 %s %s)"' % (cx, cy))


def draw(c):
    t = c.t
    c.title('Automatic instancing', 'Identical opaque Mesh3D nodes are drawn in one call')
    for x, label, pill, kind in ((40, 'Different meshes', '4 draw calls', 'bad'),
                                 (610, 'Same mesh and material', '1 draw call', 'accent')):
        c.card(x, 160, 550, 460)
        c.pill(x + 32, 188, pill, kind)
        c.heading(x + 32, 262, label)
    cy = TOP + TILE / 2
    left = [40 + 32 + i * (TILE + GAP) for i in range(4)]
    for i, (x, kind, color) in enumerate(zip(left, ('circle', 'square', 'tri', 'diamond'),
                                              (t['warn'], t['violet'], t['good'], t['pink']))):
        c.tile(x, TOP)
        shape(c, kind, x + TILE / 2, cy, color)
        c.line(x + TILE / 2, TOP + TILE + 2, x + TILE / 2, 438)
        c.button(x, 440, TILE, 'Draw %d' % (i + 1))
    c.text(72, 528, '4 x (bind state + draw)', 15, t['faint'])
    c.notes(72, 578, ['Geometry, material, colour, flags or shader differ,',
                      'so the nodes cannot share a call.'])
    right = [610 + 32 + i * (TILE + GAP) for i in range(4)]
    mid = 610 + 275
    for x, (scale, turn) in zip(right, ((0.7, 0), (1.2, 20), (0.9, -15), (1.05, 35))):
        c.tile(x, TOP)
        size = 44 * scale
        c.rect(x + TILE / 2 - size / 2, cy - size / 2, size, size, t['accent'], 8 * scale,
               extra='transform="rotate(%s %s %s)"' % (turn, x + TILE / 2, cy))
        c.path('M%s %sV412H%sV438' % (x + TILE / 2, TOP + TILE + 2, mid))
    c.button(642, 440, 486, 'drawInstanced (4 instances)', primary=True)
    for i, x in enumerate(right):
        c.chip(x, 506, TILE, 'matrix %d' % i)
    c.notes(642, 578, ['Position, rotation and size may differ per instance.',
                       'katsa_InstanceID (gl_InstanceID) picks the matrix row.'])
