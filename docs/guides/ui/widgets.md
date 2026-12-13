# UI nodes at a glance

Every UI element is a node created with `ui:create(className, properties, parent)`; without a parent it goes
to the root of that `World2D`. All of them share the layout and pointer properties of `UINode`, so learn
those once and each widget only adds its own.

## What is available

| Class | Use it for |
| --- | --- |
| `Frame` | A rectangle: background colour, transparency, clipping, pointer input. The base of panels and containers. |
| `Label` | Text: `text`, `fontSize`, `textColor`, alignment, `richText`, `textScaled`, localisation through `textKey`. |
| `ImageRect` | An image, a tile pattern, an atlas cell or an XML sprite ([Images](images.md)). |
| `CanvasGroup` | A group drawn into one picture, so `transparency` and shader effects apply to it as a whole. |
| `ScrollFrame` | A scrollable canvas with bars, inertia and elastic ends ([Scrolling](scrolling.md)). |
| `TextBox` | An editable text field, one or many lines ([TextBox](textBox.md)). |
| `Slider` | A draggable `value` control. |
| `TileMap` | A grid of tiles from an atlas ([TileMap](tileMap.md)). |
| `VideoFrame`, `ViewportFrame` | A playing video; a 3D world rendered into a frame ([Video](video.md), [ViewportFrame](viewportFrame.md)). |
| `Shader2D` | A custom shader over an area ([Shaders](../rendering/shaders.md)). |
| `UICorner`, `UIStroke` | Modifiers: children of a node that round its corners or outline it ([UI modifiers](uiModifiers.md)). |

A button is not a separate class: `ui:labelButton(settings, parent)` returns a `Label` with the theme's button
look and a `Button2D` child that makes it clickable. Any other node becomes clickable by connecting to its
pointer signals.

## Shared properties

`position`, `size`, `anchorPoint` and `relativeTo` place a node ([Responsive UI](uiLayout.md)); `zIndex` orders
siblings; `backgroundColor` and `backgroundTransparency` paint it; `clip` crops what its children draw;
`interactable` decides whether the pointer may reach it; `layerGroup` chooses who sees it. Properties are
camelCase and enum-like values are PascalCase strings.

## Pointer signals

Every UI node emits `enter`, `leave`, `hover`, `press`, `move`, `release`, `cancel` and `click` (a release over
the node that was pressed). Connect with `node:connect(name, fn)`, which returns a connection with
`:disconnect()`; a node with a `press` or `click` connection takes part in hit-testing. `node:click()` fires the
same signals from code.

```lua
-- fragment
local panel = ui:create('Frame', {
    size = { 0, 320, 0, 160 },
    position = { 0.5, 0, 0.5, 0 },
    anchorPoint = { 0.5, 0.5 },
    backgroundColor = { 0.08, 0.12, 0.2 },
})
ui:create('UICorner', { radius = 12 }, panel)
local title = ui:create('Label', { text = 'Volume', size = { 1, 0, 0, 32 } }, panel)
local volume = ui:create('Slider', { position = { 0, 16, 0, 48 }, size = { 1, -32, 0, 24 } }, panel)
local play = ui:labelButton({ text = 'Play', position = { 0, 16, 0, 96 }, size = { 0, 120, 0, 40 } }, panel)
play:connect('click', function(node, x, y, pointerId)
    print('play at', x, y)
end)
```

## Styling and themes

Colours, corners and strokes repeated across many nodes belong in styles, not in every `create` call; see the
[uiStyler plugin](uiStyler.md). Interface text is localised through `textKey` ([Localization](../development/localization.md)).

<!-- book:nav -->
---
**Katsa book** · chapter 3, User interface · page 4 of 11

[← Text rendering](textRendering.md) · [Contents](../../book/README.md) · [TextBox →](textBox.md)
<!-- /book:nav -->
