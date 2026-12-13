# Responsive UI

UI sizes follow the UDim2 model. A size or position has a **Scale** part (a fraction of the parent) and an
**Offset** part (units). Offset is not adapted to the screen: there is no reference resolution that stretches a
layout, so a button 120 units wide is 120 units wide on every window. Only the operating system's display scale
applies, and only to everything at once: at 125% scaling on Windows a 48-unit button takes 60 physical pixels,
and fonts and hit-testing use the same conversion. Use Scale where a layout must follow the window and Offset
where a size must stay fixed. Pixel-exact sizes do not change when the window is resized; relative sizes adapt
to different aspect ratios.

A new World2D has `layoutMode = 'Viewport'`: call `ui:fit(windowWidth, windowHeight)` when the window changes
size. The safe area of the window, converted to units, becomes `ui.width` and `ui.height`; moving between
monitors of different scale refits the UI. A scene that wants a fixed 1280x720 canvas sets the `Canvas` layout
mode on its World2D, which maps that canvas into the safe area (its units are then canvas units, not display
pixels). `textScaled` is a plain per-node setting (off by default) with `minTextSize` and `maxTextSize`.

```lua
local frame = ui:create('Frame', {
    position = UI.udim2(0.5, 0, 0.5, 0),
    size = UI.udim2(0.7, -20, 0.5, 0),
    anchorPoint = { 0.5, 0.5 },
    relativeTo = 'XY',
    backgroundColor = { 0.08, 0.12, 0.2 },
    backgroundTransparency = 0.15,
}, ui.content)
```

UDim2 is `{scaleX, offsetX, scaleY, offsetY}`. Scale 0..1 covers 0..100% of the
immediate parent's resolved dimensions (the viewport at the root); finite values
outside that interval are also permitted for deliberate overflow. Offset is
added after scale. AnchorPoint chooses the widget pivot as fractions of its own
resolved width/height, usually 0..1; default is `{0,0}` for widgets.

<!-- diagram:udim2 -->
<p align="center"><picture>
<source media="(prefers-color-scheme: dark)" srcset="../../images/diagrams/udim2-dark.png">
<img alt="How UDim2 scale and offset, anchorPoint and relativeTo place and size a widget inside its parent." src="../../images/diagrams/udim2-light.png" width="900">
</picture></p>
<!-- /diagram:udim2 -->

relativeTo is XY, XX or YY. XY uses parent width for X and height for Y; XX uses
parent width for both; YY uses parent height for both. `sizeRelativeTo` and
`positionRelativeTo` override the shared mode independently. Applying this choice
to position is an engine extension; Roblox's SizeConstraint specifically concerns
size. This is a layout convention, not replication of its scene architecture.

World2D, BillboardUI and SurfaceUI **children** use the same UDim2 layout, text,
modifiers, clipping and input system. BillboardUI root Position/Offset are Vector3;
Size and CanvasSize are UDim2, and AnchorPoint is Vector2. Screen-mode Size resolves
against viewport logical dimensions; World3D-mode BillboardUI Size Scale uses local
support dimensions, and its Offset is in world units. CanvasSize scales against
resolved Size pixels (World3D Size times canvasPixelsPerUnit). SurfaceUI/Decal
Position and Size resolve against the selected local surface. See the surface guide
for the full conversion table and explicit panel/anchor shift composition.

## Color and opacity

- backgroundColor/backgroundTransparency control the element fill.
- imageColor/imageTransparency control ImageRect content independently.
- textColor/textTransparency control text independently.

Colors are normalized RGB triples; a fourth channel is rejected with an error.
Transparency is 0..1 (1 is invisible) and is always a separate property.
Position and size are `position` / `size` UDim2 values only; `x`, `y`, `width`
and `height` are not properties of UI nodes. `transparency` is the whole-element
multiplier; CanvasGroup transparency composites its subtree once. Transparency
channels do not change hit-testing. Use visible/enabled and capture to
control interaction. Ramp color stops are `{ time, color = {r, g, b},
transparency = 0 }`.

## Text

textScaled fits text within the label's padded resolved bounds. minTextSize
(default 8) and maxTextSize (default 72) constrain the logical font size (1..200).
If text cannot fit at the minimum, it is clipped. Scaled/rich layouts are cached
until content, bounds, size limits or density change. Rich text uses glyph-based
wrapping; ordinary unscaled labels retain the existing katsa printf wrapping.

richText enables a documented subset: `<b>`, `<i>`, `<u>`, `<s>`, `<br/>`,
`<font color="#RRGGBB" size="28">` and closing tags. Entities &lt;, &gt;, &amp;,
&quot; and &apos; are decoded. Bold is a bounded emboldened draw; italic is a
sheared draw using the same font. Arbitrary font faces, stroke tags, full Roblox
markup compatibility and automatic localization are not implemented. Unknown
markup is literal; malformed supported nesting raises a clear error. Labels are
limited to 64 KiB of markup and 32 nested levels. No code is evaluated.

```lua
ui:create('Label', {
    size = { 1, 0, 0, 80 },
    textScaled = true,
    richText = true,
    text = '<b>Ready</b> <font color="#55CCFF">player</font>',
    textColor = { 1, 1, 1 },
    textTransparency = 0,
    backgroundTransparency = 1,
}, frame)
```

## Pointer signals

Every UI node emits `enter`, `leave`, `hover`, `press`, `move`, `release`, `cancel` and `click`
(a release over the node that was pressed). Connect to them with `node:connect(name, fn)`;
callbacks receive `(node, x, y, pointerId)` and `connect` returns a connection with `:disconnect()`.
A node with a `press` or `click` connection is an input target for hit-testing.

```lua
local button = ui:labelButton({ text = 'Play', size = { 0, 120, 0, 40 } }, panel)
local hover = button:connect('enter', function() button.backgroundColor = { 0.2, 0.4, 0.6 } end)
button:connect('leave', function() button.backgroundColor = { 0.1, 0.2, 0.3 } end)
button:connect('click', function(_, x, y, id) print('clicked by', id) end)
hover:disconnect()
button:click()   -- the same signals from code (press + release)
```

Mouse hover exposes enter/leave/hover. Touch retains independent captures and press/move/release/cancel. The routing
order is screen UI, reserved joystick, world UI, then camera look. A captured
world panel keeps local UI coordinates through release; focus loss cancels it.

Primary conventions:
https://create.roblox.com/docs/reference/engine/enums/SizeConstraint
https://create.roblox.com/docs/ui/position-and-size

## Measuring a node

`size` and `position` hold what you authored (a UDim2). Four methods return what the layout made of
it. Each returns two numbers (no table), resolves the lazy layout first, and returns `0, 0` for a node
that has no UI yet.

| Method | Returns |
| --- | --- |
| `node:getAbsoluteSize()` | width, height in interface units |
| `node:getAbsolutePosition()` | top-left corner in interface units, from the top-left of the UI, scroll offsets included |
| `node:getPixelSize()` | width, height in window pixels |
| `node:getPixelPosition()` | top-left corner in window pixels, letterbox offset included |

Interface units are the UI's own logical resolution (for example 800x450). The window stretches
that to the screen with `ui.scale` and `ui.offsetX/offsetY`, so pixels = units * scale (+ offset for
positions). With scale 1 and no offset the two pairs are equal.

```lua
-- fragment
-- the UI is 800x450 logical units and the window shows it at scale 2
local button = ui:labelButton({ size = { 0.5, 0, 0, 100 } }, ui.content)

button.size                      --> { 0.5, 0, 0, 100 }  what you wrote
local w, h = button:getAbsoluteSize()   --> 400, 100      half the UI width, 100 units
local pw, ph = button:getPixelSize()    --> 800, 200      the same on the monitor
local x, y = button:getPixelPosition()  --> where a finger would touch its top-left corner
```

The position is absolute: a child at `position = { 0, 5, 0, 5 }` inside a panel at `{ 0, 20, 0, 30 }`
reports `25, 35`, not `5, 5`. Rotation and scale modifiers are not included (the rectangle is the
unrotated layout box). Use the pixel methods for anything outside the UI coordinates (taps, an ImGui
window, a tooltip at the real screen position) and the absolute methods for layout logic inside it.
`getScreenCenter()` is built from the pixel rectangle.

## Reference semantics

The four components and anchor semantics follow [Roblox UDim2](https://create.roblox.com/docs/reference/engine/datatypes/UDim2), [UI positioning](https://create.roblox.com/docs/ui/position-and-size) and [SizeConstraint](https://create.roblox.com/docs/reference/engine/enums/SizeConstraint). Roblox SizeConstraint applies to size; the independent position-relative setting is this engine's extension.

See [ScrollFrame](scrolling.md) for X/Y/XY scrolling, canvas dimensions and scrollbar insets.


See [text rendering and shared widgets](textRendering.md) for physical-pixel glyphs,
CanvasGroup/ViewportFrame density and the common input capture path.

## Interactable cascades

`interactable = false` on a node turns off input for the node **and every descendant**, whatever
their own `interactable` says (an ancestor that is off wins). The editor marks such a setting with
an orange `!` next to its name and explains which ancestor blocks it in the status line. Use it to
make a decorative panel click-through while its buttons stay inside it:

```lua
local panel = ui:create('Frame', { interactable = false }, ui.content)   -- never blocks the mouse
local label = ui:create('Label', { text = 'status' }, panel)                  -- also not interactable
```

`ui:blocksWorldClick(x, y, onlyInteractable)` tells a game whether the cursor is over UI that
should keep a click or wheel away from the world; pass `true` to ignore non-interactable
branches. `ui:wheel(x, y, dy, dx)` returns `true` when a scroll frame consumed the wheel, so a
camera zoom should only act when neither returned true.

## Clipping

`clip = true` clips a node's descendants to its rectangle; ancestor clips always apply on top.
`clipMode = 'ignore'` makes a node drop the clips of all its ancestors, so a popup, drop-down or
tooltip can leave the containers it lives in. The node can still clip its own descendants with
`clip`. A ScrollFrame window stays a hard limit: an ignoring node inside it is never drawn or hit
outside the window. Input follows the same rectangle as drawing. Rounded-corner masks (`UICorner`) of ancestors are lifted for the node and put back after it.
The cost exists only for nodes that set `clipMode` (the mask handling only when an ancestor is
rounded). A `CanvasGroup` with `clip = true` and the canvas of a BillboardUI/SurfaceUI are hard limits like a
ScrollFrame window: they render into a canvas of their own size, so an ignoring descendant stays inside
it (drawing and input agree).

### CanvasGroup

`transparency` fades the whole group once (overlapping children do not add up) and `groupColor`
(white by default) multiplies the colour of the whole group picture. A group renders into its own canvas
only when it is translucent or tinted; an opaque white group is drawn like a Frame, so the properties cost
nothing until they are used. Without `clip` a group is an ordinary element: whatever its descendants draw
beyond its rectangle stays visible, because the canvas then covers the bounds of the descendants (cut to
the screen, allocated in steps of 64 px). With `clip = true` the canvas is exactly the rectangle.

<!-- book:nav -->
---
**Katsa book** · chapter 3, User interface · page 1 of 11

[← Localization](../development/localization.md) · [Contents](../../book/README.md) · [Shared image component and viewport resolution →](images.md)
<!-- /book:nav -->
