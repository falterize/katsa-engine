NAME = 'simulationStep'
HEIGHT = 690
ALT = ('A timeline of fixed physics steps and rendered frames: each frame draws the pose '
       'interpolated between the previous and the current step.')

LEFT, RIGHT = 100, 1100


def draw(c):
    t = c.t
    c.title('One simulation step', 'The solver ticks at a fixed rate; frames only sample it')
    c.card(40, 160, 1120, 350)
    c.pill(72, 188, 'Fixed step 1/60 s', 'accent')
    c.heading(72, 262, 'Interpolation between steps')

    # fixed step track
    y_step, y_frame = 330, 440
    c.text(72, y_step - 30, 'physics steps', 14, t['muted'], 600)
    c.text(72, y_frame - 26, 'rendered frames', 14, t['muted'], 600)
    c.line(LEFT, y_step, RIGHT, y_step, t['line'], 2)
    c.line(LEFT, y_frame, RIGHT, y_frame, t['line'], 2)
    steps = [140, 420, 700, 980]
    for i, x in enumerate(steps):
        c.circle(x, y_step, 11, t['accent'])
        c.text(x, y_step + 36, 'step %d' % i, 13, t['faint'], 600, 'middle')
    frames = [180, 300, 372, 460, 560, 640, 760, 850, 930, 1040]
    for x in frames:
        c.rect(x - 5, y_frame - 10, 10, 20, t['tile'], 5, t['line'])
    # highlighted frame at alpha .45 between step 1 and 2
    a, b = steps[1], steps[2]
    alpha = 0.5
    fx = a + (b - a) * alpha
    c.rect(fx - 7, y_frame - 14, 14, 28, t['warn'], 6)
    c.path('M%d %dH%d' % (a, y_step - 26, b), t['warn'], 2)
    c.line(a, y_step - 32, a, y_step - 20, t['warn'], 2)
    c.line(b, y_step - 32, b, y_step - 20, t['warn'], 2)
    c.line(fx, y_step - 26, fx, y_frame - 18, t['warn'], 2, dash='5 5')
    c.text(fx, y_step - 40, 'alpha = 0.5', 13, t['warn'], 700, 'middle')
    c.text(fx, y_frame + 42, 'drawn pose = lerp(previous, current, alpha)', 14, t['warn'], 600,
           'middle')

    # rules row
    cards = [
        ('Each simulation once', ['Advance every world exactly once', 'per tick.']),
        ('Own clock per world', ['timeScale 0..100 per world;', 'never multiply parent and child.']),
        ('Per-step state', ['Capture once per step, sample with', 'the same interpolation alpha.']),
    ]
    w = (1120 - 30) / 3
    for i, (head, body) in enumerate(cards):
        x = 40 + i * (w + 15)
        c.card(x, 530, w, 130)
        c.text(x + 28, 568, head, 17, t['text'], 700, 'start')
        c.notes(x + 28, 598, body, 14, 22)
