import math

NAME = 'scrollFrame'
HEIGHT = 720
ALT = ('A ScrollFrame window over a larger canvas, and the rubber-band curve that turns a finger '
       'overshoot past the end into a limited stretch.')


def draw(c):
    t = c.t
    c.title('ScrollFrame', 'A window onto a canvas, with elastic ends')
    # window and canvas
    c.card(40, 160, 550, 400)
    c.pill(72, 188, 'Window and canvas', 'accent')
    c.heading(72, 262, 'scrollY moves the canvas')
    cx, cy, cw, ch = 150, 288, 230, 214
    wy, wh = 340, 110
    c.rect(cx, cy, cw, ch, 'none', 12, t['line'], 'stroke-dasharray="6 6"')
    for i in range(5):
        c.rect(cx + 18, cy + 14 + i * 40, cw - 36, 28, t['tile'], 8)
    c.rect(cx - 8, wy, cw + 16, wh, 'none', 14, t['accent'], 'stroke-width="3"')
    c.rect(cx + cw + 20, wy + 8, 6, 52, t['accent'], 3)
    c.line(cx + cw + 23, wy + 4, cx + cw + 23, wy + wh - 4, t['line'], 1)
    c.rect(cx + cw + 20, wy + 8, 6, 52, t['accent'], 3)
    c.text(cx + cw + 44, wy + 36, 'window', 14, t['accent'], 700)
    c.text(cx + cw + 44, wy + 56, '(the frame)', 13, t['muted'], 400)
    c.text(cx + cw + 44, cy + 26, 'canvas', 14, t['muted'], 700)
    c.text(cx + cw + 44, cy + 46, 'canvasSize', 13, t['faint'], 500)
    # scrollY bracket
    c.line(cx - 30, cy, cx - 30, wy, t['warn'], 2, arrow='warn')
    c.text(cx - 40, (cy + wy) / 2 + 4, 'scrollY', 14, t['warn'], 700, 'end')
    c.text(72, 540, 'scrollX / scrollY stay clamped to the canvas.', 13, t['faint'], 500)

    # rubber band
    c.card(610, 160, 550, 400)
    c.pill(642, 188, 'Past the end', 'good')
    c.heading(642, 262, 'Rubber-band stretch')
    ox, oy, width, height = 680, 500, 440, 190
    c.line(ox, oy, ox + width, oy, t['line'], 2, arrow=True)
    c.line(ox, oy, ox, oy - height - 10, t['line'], 2, arrow=True)
    limit = 130.0
    c.line(ox, oy - limit, ox + width - 20, oy - limit, t['warn'], 2, dash='6 6')
    c.text(ox + width - 20, oy - limit - 10, 'limit = overscroll x window', 13, t['warn'], 600, 'end')
    points = []
    for step in range(0, 101):
        excess = step * 10.0
        points.append('%.1f %.1f' % (ox + excess * 0.42, oy - limit * excess / (excess + limit)))
    c.path('M' + 'L'.join(points), t['accent'], 4)
    c.text(ox + 110, oy - 22, 'stretch follows the finger at first,', 13, t['muted'], 500)
    c.text(ox + 110, oy - 4, 'then flattens toward the limit', 13, t['muted'], 500)
    c.text(ox + width / 2, oy + 28, 'finger overshoot (raw excess)', 13, t['muted'], 600, 'middle')
    c.text(ox - 14, oy - height / 2 - 6, 'stretch', 13, t['muted'], 600, 'end')
    c.text(ox - 14, oy - height / 2 + 10, 'shown', 13, t['muted'], 600, 'end')

    c.card(40, 580, 1120, 110)
    c.text(72, 616, 'Swipe feel', 15, t['text'], 700)
    x = 72
    for label in ('inertia 0.6', 'overscroll 0.25', 'bounceSpeed 14', 'dragWithMouse false'):
        x += c.pill(x, 632, label, 'accent') + 10
    c.text(x + 10, 653, 'Touch always swipes; the mouse only with dragWithMouse.', 13, t['muted'], 400)
