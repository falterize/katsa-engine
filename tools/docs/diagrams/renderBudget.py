NAME = 'renderBudget'
HEIGHT = 670
ALT = ('The render quality planner compares the requested renderDensity and msaa with the pixel '
       'and byte budgets, lowers msaa and then resolution to fit, and logs the change.')


def step(c, x, y, w, number, head, lines, accent=False):
    t = c.t
    c.card(x, y, w, 230)
    c.circle(x + 40, y + 44, 17, t['accentPillBg'] if not accent else t['badPillBg'])
    c.text(x + 40, y + 50, str(number), 15, t['accentPillFg'] if not accent else t['badPillFg'],
           700, 'middle')
    c.text(x + 28, y + 100, head, 19, t['text'], 700, 'start')
    c.notes(x + 28, y + 132, lines, 14, 22)


def draw(c):
    t = c.t
    c.title('Render budget', 'The planner fits your request into the pixel and byte limits')
    w, gap, y = 255, 33.3, 160
    xs = [40 + i * (w + gap) for i in range(4)]
    step(c, xs[0], y, w, 1, 'Request', ['renderDensity', 'msaa (0, 2, 4...)', 'window size'])
    step(c, xs[1], y, w, 2, 'Estimate', ['pixels of the target', 'bytes: color, depth', 'and resolve storage'])
    step(c, xs[2], y, w, 3, 'Compare', ['maxRenderPixels', 'maxRenderBytes', 'and what the GPU accepts'])
    step(c, xs[3], y, w, 4, 'Reduce', ['1st: lower msaa', '2nd: lower resolution', 'until it fits'], True)
    for i in range(3):
        c.line(xs[i] + w + 6, y + 115, xs[i + 1] - 6, y + 115, t['line'], 2, arrow=True)

    c.card(40, 410, 540, 220)
    c.pill(72, 438, 'Defaults', 'accent')
    c.text(72, 500, 'maxRenderPixels', 15, t['text'], 700)
    c.text(72, 522, '8,294,400 on Windows, Linux and macOS', 13, t['muted'], 400)
    c.text(72, 542, '4,194,304 elsewhere', 13, t['muted'], 400)
    c.text(72, 584, 'maxRenderBytes 402,653,184 (an estimate, not driver memory)', 13, t['muted'], 400)

    c.card(600, 410, 560, 220)
    c.pill(632, 438, 'Log line', 'bad')
    c.rect(632, 486, 496, 56, t['tile'], 12)
    c.text(652, 520, 'Render quality reduced: renderDensity A -> B, msaa C -> D', 13, t['text'],
           600, font='DejaVu Sans Mono, monospace')
    c.text(632, 576, 'One line per change of the request. Shadows and world-UI canvases', 13,
           t['muted'], 400)
    c.text(632, 598, 'have their own, separate limits.', 13, t['muted'], 400)
