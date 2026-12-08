import math

NAME = 'ik'
HEIGHT = 720
ALT = ('A two-bone limb reaching a target: the joint bends toward the pole, and an unreachable '
       'target straightens the limb.')

BONE_A, BONE_B = 150.0, 130.0


def limb(root, target, pole):
    """Root, mid and tip of a two-bone limb (law of cosines), bent toward the pole side."""
    dx, dy = target[0] - root[0], target[1] - root[1]
    dist = math.hypot(dx, dy)
    reach = min(dist, BONE_A + BONE_B - 0.001)
    base = math.atan2(dy, dx)
    cos_root = (BONE_A ** 2 + reach ** 2 - BONE_B ** 2) / (2 * BONE_A * reach)
    angle = math.acos(max(-1.0, min(1.0, cos_root)))
    side = 1
    for sign in (1, -1):
        mid = (root[0] + BONE_A * math.cos(base + sign * angle),
               root[1] + BONE_A * math.sin(base + sign * angle))
        if math.hypot(mid[0] - pole[0], mid[1] - pole[1]) < math.hypot(
                root[0] + BONE_A * math.cos(base + side * angle) - pole[0],
                root[1] + BONE_A * math.sin(base + side * angle) - pole[1]):
            side = sign
    mid = (root[0] + BONE_A * math.cos(base + side * angle),
           root[1] + BONE_A * math.sin(base + side * angle))
    tip = (root[0] + reach * math.cos(base), root[1] + reach * math.sin(base))
    return mid, tip


def target_mark(c, p, color):
    c.circle(p[0], p[1], 12, 'none', color, 3)
    c.circle(p[0], p[1], 4, color)


def limb_draw(c, root, mid, tip):
    t = c.t
    c.path('M%.1f %.1fL%.1f %.1f' % (root[0], root[1], mid[0], mid[1]), t['accent'], 10)
    c.path('M%.1f %.1fL%.1f %.1f' % (mid[0], mid[1], tip[0], tip[1]), t['accent'], 10)
    c.circle(root[0], root[1], 10, t['card'], t['accent'], 4)
    c.circle(mid[0], mid[1], 9, t['card'], t['accent'], 4)
    c.circle(tip[0], tip[1], 9, t['accent'])


def draw(c):
    t = c.t
    c.title('Two-bone IK', 'Limbs reach for a target; the pole decides which way the joint bends')
    # reachable
    c.card(40, 160, 550, 400)
    c.pill(72, 188, 'Target in reach', 'good')
    c.heading(72, 262, 'Joint bends toward the pole')
    root = (130.0, 470.0)
    target = (350.0, 360.0)
    pole = (230.0, 290.0)
    mid, tip = limb(root, target, pole)
    c.path('M%.1f %.1fL%.1f %.1f' % (mid[0], mid[1], pole[0], pole[1]), t['warn'], 2,
           extra='stroke-dasharray="5 6"')
    c.rect(pole[0] - 9, pole[1] - 9, 18, 18, t['warn'], 4,
           extra='transform="rotate(45 %.1f %.1f)"' % pole)
    c.text(pole[0] + 20, pole[1] + 5, 'pole', 14, t['warn'], 700)
    limb_draw(c, root, mid, tip)
    target_mark(c, target, t['good'])
    c.text(target[0] + 20, target[1] + 5, 'target', 14, t['good'], 700)
    c.text(root[0] - 8, root[1] + 32, 'root', 13, t['muted'], 600)
    c.text(mid[0] + 16, mid[1] + 24, 'mid', 13, t['muted'], 600)
    c.text(72, 535, 'Both bone lengths are preserved.', 13, t['faint'], 500)

    # unreachable
    c.card(610, 160, 550, 400)
    c.pill(642, 188, 'Target too far', 'bad')
    c.heading(642, 262, 'The limb straightens')
    root = (680.0, 470.0)
    target = (1090.0, 360.0)
    mid, tip = limb(root, target, (880.0, 330.0))
    c.path('M%.1f %.1fL%.1f %.1f' % (tip[0], tip[1], target[0], target[1]), t['bad'], 2,
           extra='stroke-dasharray="5 6"')
    limb_draw(c, root, mid, tip)
    target_mark(c, target, t['bad'])
    c.text(target[0] - 4, target[1] - 24, 'target', 14, t['bad'], 700, 'end')
    c.text(642, 535, 'softness eases the last stretch so the joint does not snap straight.', 13,
           t['faint'], 500)

    c.card(40, 580, 1120, 110)
    c.text(72, 616, 'Pick the solver for the job', 15, t['text'], 700)
    x = 72
    for label in ('TwoBone: limbs', 'LookAt: heads, turrets', 'Fabrik / Jacobian: chains',
                  'Ccd: joint limits', 'Spline: tails', 'FK: poses'):
        x += c.pill(x, 632, label, 'accent') + 10
