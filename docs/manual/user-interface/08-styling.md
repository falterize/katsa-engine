# Styling

Rounded corners, outlines, gradients, and one place to keep colors.

**You will learn**

- `UICorner`, `UIStroke` and `Ramp`,
- the `uiStyler` plugin: style sheets and themes.

## Modifiers

A modifier is a child node that changes how its parent is drawn.

```lua
-- example
local card = ui:create('Frame', {
    size = { 0, 220, 0, 100 },
    backgroundColor = { 0.1, 0.15, 0.25 },
    backgroundTransparency = 0,
}, ui.content)
ui:create('UICorner', { radius = { 0, 14 } }, card)
local stroke = ui:create('UIStroke', { color = { 0.4, 0.7, 1 }, thickness = { 0, 2 } }, card)
ui:create('Ramp', {
    colorStops = {
        { time = 0, color = { 0.2, 0.5, 1 } },
        { time = 1, color = { 0.8, 0.3, 1 } },
    },
}, stroke)
```

| Node | Properties |
| --- | --- |
| `UICorner` | `radius` `{ scale, offset }`: a share of the shorter side plus units; at most half the side |
| `UIStroke` | `target` (`Border` or `Text`), `color`, `transparency`, `thickness` `{ scale, offset }` |
| `Ramp` | a gradient: `colorStops` of `{ time, color, transparency }`, `offset`; a Ramp under a `UIStroke` colors only the stroke, under a node it colors the fill |

Modifiers work on screen UI, `BillboardUI` and `SurfaceUI`. They follow the normal lifetime: destroy the parent and they go.

## The uiStyler plugin

Repeating `backgroundColor` and `UICorner` on every button is a chore, and changing the look later means finding them all. The `uiStyler` plugin keeps styles apart from nodes. Turn it on in the scene's `conf.lua` (`plugins = { uiStyler = true }`), then give it style files:

```lua
-- fragment
-- assets/styles/main.lua: a style file returns a map of selector to values
return {
    panel = { backgroundColor = '$panel', corner = 12, stroke = { color = '$border', thickness = 1 } },
    ['Label.title'] = { textColor = '$text', fontSize = 28 },
    Button2D = { backgroundColor = '$accent', corner = 8 },
}
```

```lua
-- fragment
local styler = world2D:create('UIStyler', { theme = 'dark', stylesFolder = 'scene://styles' })
styler:bind(world2D, scene.resources)
title:addTag('title')          -- the tag chooses the rules
styler:setTheme('light')       -- every styled widget is restyled
```

- A selector is `*`, a class (`Label`; `Frame` also matches its subclasses), a tag (`.title` or a bare lowercase word), a class and tag (`Label.title`) or a name (`#Search`). The more specific rule wins; at the same level, the later one.
- A value is a plain value, `'$token'` from the active theme, or a function `function(tokens, node)`.
- `corner = 12` creates a `UICorner` and `stroke = { ... }` a `UIStroke` for you. A property that the styler set goes back to what you wrote when no rule sets it any more.

The plugin is covered in full in the Plugins and tools section.

**Next:** [World-space UI](09-world-space-ui.md).
