"""Drawing kit for the documentation diagrams (SVG strings; no third-party packages).

A `Canvas` collects elements and knows the active theme. Components (`card`, `pill`, `tile`,
`button`, `bus`...) keep spacing, radii and type sizes the same in every diagram.
"""
import os
import subprocess
from xml.sax.saxutils import escape

from PIL import ImageFont

from .themes import THEMES

HEAD = 'Montserrat, sans-serif'
BODY = 'Inter, sans-serif'
FONT_FILES = {
    400: '/usr/share/fonts/opentype/inter/Inter-Regular.otf',
    500: '/usr/share/fonts/opentype/inter/Inter-Medium.otf',
    600: '/usr/share/fonts/opentype/inter/Inter-SemiBold.otf',
    700: '/usr/share/fonts/opentype/inter/Inter-Bold.otf',
}
_fonts = {}


def width_of(text, size, weight=500):
    """Rendered width of `text` in Inter, so pills and chips fit their label."""
    key = (size, weight)
    if key not in _fonts:
        _fonts[key] = ImageFont.truetype(FONT_FILES.get(weight, FONT_FILES[500]), size)
    return _fonts[key].getlength(text)


class Canvas:
    def __init__(self, theme, width=1200, height=660):
        self.t = THEMES[theme]
        self.theme = theme
        self.w, self.h = width, height
        self.parts = []

    def add(self, markup):
        self.parts.append(markup)

    # -- primitives -------------------------------------------------------------------------
    def rect(self, x, y, w, h, fill, r=0, stroke=None, extra=''):
        edge = ' stroke="%s"' % stroke if stroke else ''
        self.add('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" rx="%s" fill="%s"%s %s/>'
                 % (x, y, w, h, r, fill, edge, extra))

    def text(self, x, y, string, size=14, fill=None, weight=500, anchor='start', font=BODY):
        fill = fill or self.t['muted']
        self.add('<text x="%.1f" y="%.1f" text-anchor="%s" font-family="%s" font-size="%s" '
                 'font-weight="%s" fill="%s">%s</text>'
                 % (x, y, anchor, font, size, weight, fill, escape(string)))

    def line(self, x1, y1, x2, y2, color=None, width=2, dash=None, arrow=False):
        color = color or self.t['line']
        extra = ' stroke-dasharray="%s"' % dash if dash else ''
        extra += ' marker-end="url(#arrow-%s)"' % ('main' if arrow is True else arrow) if arrow else ''
        self.add('<path d="M%.1f %.1fL%.1f %.1f" stroke="%s" stroke-width="%s" fill="none" '
                 'stroke-linecap="round"%s/>' % (x1, y1, x2, y2, color, width, extra))

    def path(self, d, color=None, width=2, fill='none', extra=''):
        self.add('<path d="%s" stroke="%s" stroke-width="%s" fill="%s" stroke-linecap="round" '
                 'stroke-linejoin="round" %s/>' % (d, color or self.t['line'], width, fill, extra))

    def circle(self, x, y, r, fill, stroke=None, width=2):
        edge = ' stroke="%s" stroke-width="%s"' % (stroke, width) if stroke else ''
        self.add('<circle cx="%.1f" cy="%.1f" r="%s" fill="%s"%s/>' % (x, y, r, fill, edge))

    # -- components -------------------------------------------------------------------------
    def title(self, heading, sub):
        self.text(self.w / 2, 92, heading, 46, self.t['text'], 800, 'middle', HEAD)
        self.text(self.w / 2, 128, sub, 17, self.t['muted'], 400, 'middle')

    def card(self, x, y, w, h):
        self.rect(x, y, w, h, self.t['card'], 18, self.t['border'])

    def pill(self, x, y, label, kind='accent'):
        w = width_of(label, 14, 600) + 30
        self.rect(x, y, w, 32, self.t[kind + 'PillBg'], 16)
        self.text(x + w / 2, y + 21, label, 14, self.t[kind + 'PillFg'], 600, 'middle')
        return w

    def heading(self, x, y, label):
        self.text(x, y, label, 22, self.t['text'], 700, 'start', HEAD)

    def tile(self, x, y, size=105):
        self.rect(x, y, size, size, self.t['tile'], 16)

    def chip(self, x, y, w, label, h=32, size=13):
        self.rect(x, y, w, h, self.t['tile'], 10)
        self.text(x + w / 2, y + h / 2 + 4.5, label, size, self.t['muted'], 600, 'middle')

    def button(self, x, y, w, label, primary=False, h=50):
        if primary:
            self.rect(x, y, w, h, 'url(#accent)', 12)
            self.text(x + w / 2, y + h / 2 + 5.5, label, 16, self.t['onAccent'], 700, 'middle')
        else:
            self.rect(x, y, w, h, self.t['tile'], 12)
            self.text(x + w / 2, y + h / 2 + 5, label, 15, self.t['muted'], 600, 'middle')

    def notes(self, x, y, lines, size=14, gap=22):
        for i, string in enumerate(lines):
            self.text(x, y + i * gap, string, size, self.t['muted'], 400)

    # -- output -----------------------------------------------------------------------------
    def svg(self):
        t = self.t
        defs = (
            '<defs>'
            '<pattern id="grid" width="32" height="32" patternUnits="userSpaceOnUse">'
            '<path d="M32 0H0V32" fill="none" stroke="%(grid)s" stroke-opacity="%(gridOpacity)s"/>'
            '</pattern>'
            '<linearGradient id="fade" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fff"/>'
            '<stop offset="1" stop-color="#000"/></linearGradient>'
            '<mask id="m"><rect width="%(w)d" height="240" fill="url(#fade)"/></mask>'
            '<linearGradient id="accent" x1="0" y1="0" x2="0" y2="1">'
            '<stop offset="0" stop-color="%(accentTop)s"/><stop offset="1" stop-color="%(accentBottom)s"/>'
            '</linearGradient>'
            '<marker id="arrow-main" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="7" '
            'markerHeight="7" orient="auto-start-reverse"><path d="M0 1L9 5L0 9z" fill="%(line)s"/></marker>'
            '<marker id="arrow-accent" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="7" '
            'markerHeight="7" orient="auto-start-reverse"><path d="M0 1L9 5L0 9z" fill="%(accent)s"/></marker>'
            '<marker id="arrow-good" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="7" '
            'markerHeight="7" orient="auto-start-reverse"><path d="M0 1L9 5L0 9z" fill="%(good)s"/></marker>'
            '<marker id="arrow-bad" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="7" '
            'markerHeight="7" orient="auto-start-reverse"><path d="M0 1L9 5L0 9z" fill="%(bad)s"/></marker>'
            '<marker id="arrow-warn" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="7" '
            'markerHeight="7" orient="auto-start-reverse"><path d="M0 1L9 5L0 9z" fill="%(warn)s"/></marker>'
            '</defs>' % dict(t, w=self.w)
        )
        body = (
            '<rect width="%d" height="%d" fill="%s"/>' % (self.w, self.h, t['bg'])
            + '<rect width="%d" height="240" fill="url(#grid)" mask="url(#m)"/>' % self.w
        )
        return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 %d %d">%s%s%s</svg>' % (
            self.w, self.h, defs, body, ''.join(self.parts))


def render_png(svg_text, path, width=2400):
    """Rasterises with rsvg-convert (fonts are baked into the PNG, so readers need none)."""
    result = subprocess.run(
        ['rsvg-convert', '-w', str(width), '-o', path],
        input=svg_text.encode('utf-8'),
        capture_output=True,
    )
    if result.returncode != 0:
        raise RuntimeError(result.stderr.decode('utf-8', 'replace'))


def ensure_dir(path):
    os.makedirs(path, exist_ok=True)
