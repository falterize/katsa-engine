# Frames and containers

A `Frame` is a rectangle. Most of an interface is frames holding other widgets.

**You will learn**

- the properties every widget shares,
- clipping and the order of drawing,
- `CanvasGroup`, to fade or tint a whole panel.

## Frame

```lua
-- example
local panel = ui:create('Frame', {
    name = 'Panel',
    position = { 0, 20, 0, 20 },
    size = { 0, 320, 0, 200 },
    backgroundColor = { 0.08, 0.12, 0.2 },
    backgroundTransparency = 0.1,
    clip = true,
}, ui.content)
local row = ui:create('Frame', { size = { 1, 0, 0, 40 }, backgroundColor = { 1, 1, 1 } }, panel)
print(row.parent.name, panel:getAbsoluteSize())
```

A frame has no look of its own until `backgroundTransparency` is below 1 (the default is fully invisible, so frames can be pure containers). Colors are `{ r, g, b }` from 0 to 1; transparency is a separate number, 0 opaque and 1 invisible. A fourth color channel is rejected.

## The shared properties

Every widget (`Frame`, `Label`, `ImageRect`, `ScrollFrame`, ...) has these:

| Property | Meaning |
| --- | --- |
| `position`, `size`, `anchorPoint`, `relativeTo` | layout ([Layout](01-layout.md)) |
| `zIndex` | draw order among siblings; the larger one is on top |
| `visible` | hides the widget and everything under it, which also stops input |
| `enabled` | off: the widget still draws, but its branch gets no input |
| `interactable` | whether the pointer may reach it; `false` also covers every descendant |
| `clip` | crop what the children draw to this rectangle |
| `layerGroup` | which cameras and viewers see it (`'Default'`) |
| `backgroundColor`, `backgroundTransparency` | the fill |

Children are drawn in the order of `zIndex`, then the order they were created. Never sort `children`; give each widget the `zIndex` you want.

## Clipping

`clip = true` crops the descendants to the frame's rectangle, and the crop of every ancestor applies on top. A popup or a drop-down must be able to leave its container: set `clipMode = 'Ignore'` on it and it drops the crops of its ancestors (but never leaves a `ScrollFrame` window).

## CanvasGroup

A `CanvasGroup` draws its children into one picture and then composites it. Use it when the whole panel must fade or be tinted as one thing, without the overlap of children showing through:

```lua
-- example
local group = ui:create('CanvasGroup', { size = { 0, 200, 0, 100 }, transparency = 0.5 }, ui.content)
ui:create('Frame', { size = { 0.6, 0, 1, 0 }, backgroundColor = { 1, 0, 0 }, backgroundTransparency = 0 }, group)
ui:create('Frame', { position = { 0.4, 0, 0, 0 }, size = { 0.6, 0, 1, 0 }, backgroundColor = { 0, 0, 1 }, backgroundTransparency = 0 }, group)
group.groupColor = { 1, 0.9, 0.9 }   -- multiplies the colour of the whole picture
```

The overlap of the red and the blue rectangle is not darker, because the group is faded once. A group that is opaque and white is drawn like a `Frame`, so the extra picture costs nothing until you use `transparency` or `groupColor`. A tween on `transparency` is the standard way to fade a menu in and out.

!!! note
    A `Frame` has two places for transparency: `backgroundTransparency` (the fill only) and `transparency` (the whole element, on nodes that have it). Hit-testing ignores both: use `visible`, `enabled` or `interactable` to control input.

**Next:** [Labels and text](03-labels-and-text.md).
