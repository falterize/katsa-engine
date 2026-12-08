NAME = 'axes'
HEIGHT = 700
ALT = ('Spatial 2D and 3D use Y up and counterclockwise degrees; screen UI layout uses Y down; '
       'the engine converts at the boundary.')


def axes(c, ox, oy, up, length=170):
    """Draws x to the right and y up or down from (ox, oy)."""
    t = c.t
    sign = -1 if up else 1
    c.line(ox, oy, ox + length + 20, oy, t['accent'], 3, arrow='accent')
    c.line(ox, oy, ox, oy + sign * length, t['good'], 3, arrow='good')
    c.text(ox + length + 34, oy + 5, 'x', 16, t['accent'], 700)
    c.text(ox - 22, oy + sign * length + (5 if up else 5), 'y', 16, t['good'], 700, 'middle')
    c.circle(ox, oy, 6, t['text'])


def draw(c):
    t = c.t
    c.title('Axes and units', 'Which way is up depends on the space you are in')
    c.card(40, 160, 550, 400)
    c.pill(72, 188, 'Spatial 2D and 3D', 'good')
    c.heading(72, 262, 'Y points up')
    ox, oy = 120, 500
    axes(c, ox, oy, True, 170)
    c.text(ox + 12, oy + 24, 'origin', 13, t['faint'], 500)
    c.path('M%.1f %.1fA64 64 0 0 0 %.1f %.1f' % (ox + 64, oy, ox + 45.3, oy - 45.3),
           t['warn'], 3, extra='marker-end="url(#arrow-warn)"')
    c.text(ox + 84, oy - 44, 'rotation +', 14, t['warn'], 600)
    c.text(ox + 84, oy - 26, 'counterclockwise degrees', 13, t['muted'], 400)
    c.line(470, 330, 470, 440, t['bad'], 3, arrow='bad')
    c.text(470, 316, 'gravity', 14, t['bad'], 600, 'middle')
    c.text(470, 470, '{ 0, -1 } in 2D', 13, t['muted'], 500, 'middle')
    c.text(470, 490, '{ 0, -1, 0 } in 3D', 13, t['muted'], 500, 'middle')

    c.card(610, 160, 550, 400)
    c.pill(642, 188, 'Screen UI (UDim2)', 'accent')
    c.heading(642, 262, 'Y points down')
    c.rect(662, 300, 410, 200, t['tile'], 12, t['line'])
    axes(c, 662, 300, False, 150)
    c.text(700, 330, '(0, 0) top-left', 13, t['faint'], 500)
    c.notes(642, 534, ['Layout, pointer coordinates and the HUD are measured from the top-left.'],
            13)

    c.card(40, 580, 1120, 90)
    c.text(72, 614, 'Converted at the boundary', 15, t['text'], 700)
    x = 72
    for label in ('Camera2D', 'spatial UI', 'pointer inversion', 'image-collider rows'):
        w = c.pill(x, 626, label, 'accent')
        x += w + 10
