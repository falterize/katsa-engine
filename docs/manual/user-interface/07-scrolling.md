# Scrolling

A `ScrollFrame` shows a window onto a larger canvas and lets the player move it.

**You will learn**

- the canvas and the window,
- scrolling directions and automatic canvas size,
- inertia, overscroll, and who may drag with the mouse.

## ScrollFrame

```lua
-- example
local list = ui:create('ScrollFrame', {
    position = { 0, 20, 0, 20 },
    size = { 0, 320, 0, 200 },
    canvasSize = { 0, 0, 0, 600 },     -- the content is 600 units high
    scrollingDirection = 'Y',
    scrollBarThickness = 6,
}, ui.content)
for i = 1, 12 do
    ui:create('Label', {
        text = 'Item ' .. i,
        position = { 0, 0, 0, (i - 1) * 50 },
        size = { 1, 0, 0, 46 },
        backgroundColor = { 0.15, 0.2, 0.3 },
        backgroundTransparency = 0,
    }, list)
end
list.canvasPosition = { 0, 100 }       -- scroll from code
```

The frame itself is the *window*; `canvasSize` (a UDim2 of the window) is the whole content, and `canvasPosition` is the scroll offset in units. Put the content as children and place them as if the canvas were the frame.

| Property | Meaning |
| --- | --- |
| `scrollingDirection` | `X`, `Y` (default) or `XY` |
| `canvasSize` | size of the content; must not be negative |
| `automaticCanvasSize` | `None`, `X`, `Y` or `XY`: the canvas grows to hold the visible children, and `contentPadding` adds room at the end |
| `scrollingEnabled` | false blocks the player but code can still scroll |
| `scrollBarThickness` | 0 hides the bars |
| `verticalScrollBarInset`, `horizontalScrollBarInset` | `None`, `Always` or `ScrollBar`: reserve room for the bar |
| `verticalScrollBarPosition` | `Left` or `Right` |

## Gestures

- The **wheel** scrolls Y; on an X-only frame it scrolls X; Shift turns the vertical wheel into X on an `XY` frame.
- A **finger** always swipes the content. A mouse swipes only when `dragWithMouse = true`, so that dragging with the mouse still selects text and moves sliders.
- Dragging a **scroll bar** thumb follows the pointer; clicking the track jumps there.
- A button inside a list defers its press until the tap is confirmed, so swiping over a button scrolls instead of clicking it.

## Feel

| Property | Default | Meaning |
| --- | --- | --- |
| `inertia` | 0.6 | how long the content glides after a swipe, 0 to 1 |
| `overscroll` | 0.25 | how far the finger may pull past the end, as a fraction of the window; 0 is a hard stop |
| `bounceSpeed` | 14 | how fast it springs back (matters when `overscroll` is above 0) |

A frame that is moving keeps updating by itself until it stops. `ui:scrollBy` and the wheel stop a running glide. `ui:wheel(x, y, dy, dx)` returns `true` when a scroll frame took the wheel, so a camera zoom should act only when it did not.

**Next:** [Styling](08-styling.md).
