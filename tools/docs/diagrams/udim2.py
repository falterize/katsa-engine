NAME = 'udim2'
HEIGHT = 770
ALT = ('How UDim2 scale and offset, anchorPoint and relativeTo place and size a widget inside '
       'its parent.')


def mini(c, x, y, label, hint, cw, ch):
    t = c.t
    pw, ph = 150, 100
    c.rect(x, y, pw, ph, t['tile'], 12, t['line'])
    c.rect(x, y, cw, ch, t['accent'], 8, extra='fill-opacity=".85"')
    c.text(x + pw / 2, y + ph + 28, label, 15, t['text'], 700, 'middle')
    c.text(x + pw / 2, y + ph + 48, hint, 12, t['muted'], 400, 'middle')


def draw(c):
    t = c.t
    c.title('UDim2 layout', 'scale x parent size + offset, then the anchor pivot')
    c.card(40, 160, 640, 480)
    c.pill(72, 188, 'position + size + anchorPoint', 'accent')
    c.heading(72, 262, 'Centered, 70% wide minus 20')
    px, py, pw, ph = 120, 290, 480, 200
    c.rect(px, py, pw, ph, t['tile'], 14, t['line'])
    cw, chh = 0.7 * pw - 20, 0.5 * ph
    cxm, cym = px + pw / 2, py + ph / 2
    c.rect(cxm - cw / 2, cym - chh / 2, cw, chh, t['accent'], 10)
    c.circle(cxm, cym, 7, t['onAccent'])
    c.text(cxm, py + 24, 'anchorPoint {0.5, 0.5}', 13, t['warn'], 700, 'middle')
    c.text(cxm, py + 42, 'position {0.5, 0, 0.5, 0}', 13, t['warn'], 500, 'middle')
    c.line(cxm, py + 50, cxm, cym - chh / 2 - 6 if False else cym - 12, t['warn'], 2, dash='4 4')
    y = py + ph + 22
    c.line(px, y, px + pw, y, t['line'], 3)
    c.line(px, y - 7, px, y + 7, t['line'], 2)
    c.line(px + pw, y - 7, px + pw, y + 7, t['line'], 2)
    c.text(px + pw / 2, y + 24, 'parent width', 13, t['muted'], 600, 'middle')
    y2 = y + 54
    c.line(cxm - cw / 2, y2, cxm + cw / 2, y2, t['accent'], 3)
    c.line(cxm - cw / 2, y2 - 7, cxm - cw / 2, y2 + 7, t['accent'], 2)
    c.line(cxm + cw / 2, y2 - 7, cxm + cw / 2, y2 + 7, t['accent'], 2)
    c.text(cxm, y2 + 24, 'size.x = 0.7 x parent width - 20', 13, t['accent'], 700, 'middle')
    c.text(72, 622, 'size {0.7, -20, 0.5, 0}: scale first, offset added after.', 13, t['faint'], 500)

    c.card(700, 160, 460, 480)
    c.pill(732, 188, 'relativeTo', 'good')
    c.heading(732, 262, 'What scale refers to')
    mini(c, 732, 296, 'XY', 'width for X, height for Y', 75, 50)
    mini(c, 922, 296, 'XX', 'width for both', 75, 75)
    mini(c, 732, 470, 'YY', 'height for both', 50, 50)
    c.text(922, 520, 'A parent box with a child of', 13, t['muted'], 400)
    c.text(922, 540, 'scale 0.5 x 0.5 in each mode.', 13, t['muted'], 400)

    c.card(40, 660, 1120, 90)
    c.text(72, 694, 'Also good to know', 15, t['text'], 700)
    x = 72
    for label in ('scale 0..1 = 0..100% of the parent', 'offset is in logical pixels',
                  'sizeRelativeTo / positionRelativeTo override'):
        x += c.pill(x, 706, label, 'accent') + 10
