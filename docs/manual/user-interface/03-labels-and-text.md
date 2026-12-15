# Labels and text

A `Label` draws text. It is a `Frame` with a string, so it has a background, a size and all the shared properties.

**You will learn**

- the text properties,
- fitting text to a box and rich text,
- fonts and localization.

## Label

```lua
-- example
local title = ui:create('Label', {
    text = 'Coins: 3 / 5',
    position = { 0, 20, 0, 20 },
    size = { 0, 300, 0, 40 },
    fontSize = 28,
    textColor = { 1, 0.9, 0.3 },
    align = 'Left',
    verticalAlign = 'Center',
    padding = 8,
}, ui.content)
title.text = 'Coins: 4 / 5'
```

| Property | Meaning |
| --- | --- |
| `text` | the string |
| `fontSize` | size in units |
| `textColor`, `textTransparency` | colour and opacity of the letters, apart from the background |
| `align` | `Left`, `Center`, `Right` or `Justify` |
| `verticalAlign` | `Top`, `Center` or `Bottom` |
| `padding` | space between the edge and the text |
| `textKey`, `textParams` | a localized string ([Localization](../core-concepts/12-localization.md)) |
| `font` | a font file; `shared://` and `scene://` paths work and the extension may be left off |

Long text wraps to the width of the label. Change `text` and the label updates by itself; nothing needs to be redrawn by hand.

## Fitting

`textScaled = true` picks the largest size that fits the label, between `minTextSize` (default 8) and `maxTextSize` (default 72). Text that cannot fit even at the minimum is clipped. That makes one label fit both a phone and a monitor:

```lua
-- example
ui:create('Label', {
    text = 'Ready?',
    size = { 1, 0, 0, 80 },
    textScaled = true,
    maxTextSize = 64,
}, ui.content)
```

## Rich text

`richText = true` understands a small set of tags: `<b>`, `<i>`, `<u>`, `<s>`, `<br/>` and `<font color="#RRGGBB" size="28">`. The entities `&lt;`, `&gt;`, `&amp;`, `&quot;` and `&apos;` are decoded. Unknown markup is shown as it is; a broken nesting of supported tags is an error. No code is evaluated.

```lua
-- example
ui:create('Label', {
    richText = true,
    text = '<b>Score</b> <font color="#55CCFF">120</font><br/>best: <i>340</i>',
    size = { 0, 240, 0, 60 },
}, ui.content)
```

## Fonts and glyphs

Text is drawn from real pixels of the font at the display scale, so it stays sharp at fractional scales such as 125%. The engine's default font, DejaVu Sans, has Latin, Cyrillic and Greek. Another script (CJK, Arabic) needs a font that contains it: set `font` on the label; without the glyphs the text shows empty boxes. A missing font file warns and falls back to the default.

!!! tip
    A counter that changes every frame lays the text out again each time. That is fine for a few labels. For a hundred of them, update only when the value changes.

**Next:** [Images](04-images.md).
