NAME = 'multiplayer'
HEIGHT = 780
ALT = ('An authoritative server simulating at 60 Hz and sending snapshots at 20 Hz to clients that '
       'predict their own input and interpolate the rest; below, the three car collision modes.')


def node(c, x, y, w, h, head, lines, primary=False):
    t = c.t
    c.rect(x, y, w, h, 'url(#accent)' if primary else t['tile'], 16)
    ink = t['onAccent'] if primary else t['text']
    sub = t['onAccent'] if primary else t['muted']
    c.text(x + w / 2, y + 40, head, 18, ink, 700, 'middle')
    for i, line in enumerate(lines):
        c.text(x + w / 2, y + 70 + i * 21, line, 13, sub, 500, 'middle')


def draw(c):
    t = c.t
    c.title('Multiplayer', 'The server owns the game; clients send input and mirror the state')
    c.card(40, 160, 1120, 300)
    c.pill(72, 188, 'Authoritative server', 'accent')
    node(c, 72, 250, 280, 150, 'Client A', ['predicts its own input', 'reconciles with each snapshot'])
    node(c, 460, 250, 280, 150, 'Server', ['tickRate 60 Hz', 'snapshotRate 20 Hz', 'owns the state'], True)
    node(c, 848, 250, 280, 150, 'Client B', ['shows others 100 ms', 'in the past, interpolated'])
    c.line(360, 300, 450, 300, t['accent'], 3, arrow='accent')
    c.text(405, 288, 'input', 13, t['accent'], 700, 'middle')
    c.text(405, 320, 'sent 3 times', 12, t['muted'], 500, 'middle')
    c.line(450, 356, 360, 356, t['good'], 3, arrow='good')
    c.text(405, 344, 'snapshot', 13, t['good'], 700, 'middle')
    c.line(750, 356, 838, 356, t['good'], 3, arrow='good')
    c.text(794, 344, 'snapshot', 13, t['good'], 700, 'middle')
    c.text(794, 376, 'unreliable', 12, t['muted'], 500, 'middle')
    c.text(72, 436, 'Each snapshot carries the last input the server applied; everything repeats once a second.',
           13, t['faint'], 500)

    c.card(40, 480, 1120, 270)
    c.pill(72, 508, 'multiplayerCars', 'good')
    c.heading(72, 582, 'How cars collide (chosen by the host)')
    w = (1056 - 30) / 3
    items = [
        ('soft', 'default', 'Cars stay solid everywhere. A hit on a stand-in is resolved like two equal masses.'),
        ('owner', '', 'Like soft, and the server lends a car near the driver to that player.'),
        ('classic', '', 'No correction: the stand-in is a wall. For comparison.'),
    ]
    for i, (name, tag, body) in enumerate(items):
        x = 72 + i * (w + 15)
        c.rect(x, 604, w, 122, t['tile'], 16)
        c.text(x + 24, 640, name, 18, t['text'], 700, 'start')
        if tag:
            c.pill(x + w - 24 - 80, 618, tag, 'accent')
        words, line, lines = body.split(), '', []
        for word in words:
            if len(line + ' ' + word) > 44:
                lines.append(line)
                line = word
            else:
                line = (line + ' ' + word).strip()
        lines.append(line)
        c.notes(x + 24, 668, lines, 13, 20)
