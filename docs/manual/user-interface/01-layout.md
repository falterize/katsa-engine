# Layout

Where a widget is and how big it is. Katsa uses the same model as Roblox's `UDim2`.

**You will learn**

- `position`, `size` and `anchorPoint`,
- what Scale and Offset mean,
- how to measure what the layout produced.

## UDim2

A position or a size has four numbers: `{ scaleX, offsetX, scaleY, offsetY }`.

- **Scale** is a fraction of the *parent*: `1` is the whole width or height.
- **Offset** is a fixed number of units (real pixels at the display scale of the window). A 120-unit button is 120 units wide on every window.

The two parts add up: `{ 0.5, -20, 0, 100 }` is half the parent's width minus 20 units, and 100 units high.

`anchorPoint` chooses which point of the widget is placed at `position`, as fractions of the widget's own size: `{ 0, 0 }` is the top-left corner (the default), `{ 0.5, 0.5 }` the center, `{ 1, 1 }` the bottom-right corner. Y grows **down** on the screen.

```lua
-- example
local panel = ui:create('Frame', {
    position = { 0.5, 0, 0.5, 0 },   -- the middle of the parent
    anchorPoint = { 0.5, 0.5 },      -- the middle of the panel sits there
    size = { 0.7, -20, 0.5, 0 },     -- 70% of the width minus 20 units, half the height
    backgroundColor = { 0.08, 0.12, 0.2 },
    backgroundTransparency = 0.15,
}, ui.content)
print(panel.size[1], panel.size[2])
```

A widget created with no parent in a `World2D` is not drawn. The widgets of a screen go under `ui.content`, the root of the screen's interface.

## Pixels and fractions

Use Scale where a layout must follow the window (a bar across the top: `size = { 1, 0, 0, 48 }`) and Offset where a size must stay fixed (an icon: `size = { 0, 32, 0, 32 }`). There is no reference resolution that stretches your layout. Only the display scale of the operating system applies, to everything at once: at 125% on Windows a 48-unit button takes 60 pixels, and the fonts and the hit areas follow.

`relativeTo` says what Scale is measured against: `'XY'` (the default: width for X, height for Y), `'XX'` (the width for both, so a square is `size = { 0.25, 0, 0.25, 0 }`) and `'YY'` (the height for both). `positionRelativeTo` and `sizeRelativeTo` set the two separately.

```lua
-- example
-- a square that is a tenth of the width in both directions
local tile = ui:create('Frame', {
    size = { 0.1, 0, 0.1, 0 },
    relativeTo = 'XX',
    backgroundColor = { 0.9, 0.6, 0.2 },
    backgroundTransparency = 0,
}, ui.content)
```

## Measuring

`size` and `position` hold what you wrote. Four methods return what the layout made of it. Each returns two numbers and resolves the layout first.

| Method | Returns |
| --- | --- |
| `node:getAbsoluteSize()` | width, height in interface units |
| `node:getAbsolutePosition()` | top-left corner in interface units, from the top-left of the screen interface, scroll offsets included |
| `node:getPixelSize()` | width, height in window pixels |
| `node:getPixelPosition()` | top-left corner in window pixels |

Use the absolute methods for layout logic inside the interface and the pixel methods for what is outside it (a tooltip placed with the OS, a tap).

## Windows of different size

A new screen has `layoutMode = 'Viewport'`: it fills the window, and `ui.width` and `ui.height` are the interface size in units. The engine refits it when the window or the monitor scale changes. If you want a fixed `1280 x 720` canvas that is scaled into the window, set `ui.layoutMode = 'Canvas'`.

**Next:** [Frames and containers](02-frames-and-containers.md).
