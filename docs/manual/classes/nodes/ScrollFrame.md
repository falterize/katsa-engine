# ScrollFrame

*Node class*

A scrolling container with a canvas, scrollbars, inertia and overscroll. Touch always swipes; the mouse swipes only with `dragWithMouse`.

```lua
-- fragment
local list = ui:create('ScrollFrame', { size = { 0, 300, 0, 200 } }, ui.content)
```

<!-- generated:begin -->
Base chain: Frame → UINode → Node

## Properties (42)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | boolean | true | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| position | userdata | {0, 0, 0, 0} | — | — |  |  | Position in the parent space (Y up). For UI nodes see the UDim2 position of the layout. |
| size | userdata | {0, 0, 0, 0} | — | — |  |  | Size of the node. UI nodes use a UDim2 (scale and pixels). |
| anchorPoint | userdata | Vector2(0, 0) | 0 | 1 |  |  | Point of the node, in 0..1 of its own size, that `position` refers to. |
| relativeTo | nil | — | — | — | XY, XX, YY |  | Layout space the position and size are measured in. |
| positionRelativeTo | nil | — | — | — | XY, XX, YY |  | Overrides the layout space of `position`. |
| sizeRelativeTo | nil | — | — | — | XY, XX, YY |  | Overrides the layout space of `size`. |
| zIndex | number | 0 | -100000 | 100000 |  |  | Draw order among siblings; larger draws on top. |
| layoutStatus | nil | — | — | — |  |  | Read-only layout diagnostics. |
| layerGroup | string | 'Default' | — | — | Default, Player, SceneCamera |  | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| interactable | boolean | true | — | — |  |  | Allow mouse/touch input in this branch. False cancels captures without stopping visual material updates or modifier work. |
| backgroundColor | table | {0, 0, 0} | 0 | 1 |  |  | Background colour. |
| backgroundTransparency | number | 1 | 0 | 1 |  |  | Background transparency, 0 opaque to 1 invisible. |
| clip | boolean | true | — | — |  |  | Clip descendant UI to this container rectangle. False allows descendants outside its bounds; ancestor clips still apply. |
| clipMode | nil | — | — | — | Inherit, Ignore |  | Inherit keeps the clips of the ancestors; Ignore drops them (a popup that may leave its containers) but never leaves a ScrollFrame window. The node can still clip its own descendants with clip. |
| capture | nil | — | — | — |  |  | Take pointer input over this rectangle even without click handlers, so nothing under it receives it. |
| scrollingDirection | string | 'Y' | — | — | X, Y, XY |  | Allowed scroll axes: X, Y or XY. Changing direction resets the disabled axis. |
| scrollingEnabled | boolean | true | — | — |  |  | Allow wheel and pointer scrolling and show scrollbars. Programmatic canvasPosition remains available. |
| canvasSize | userdata | {0, 0, 0, 0} | — | — |  |  | UDim2 canvas dimensions relative to the frame plus logical pixels. AutomaticCanvasSize can extend the authored minimum. |
| canvasPosition | userdata | Vector2(0, 0) | — | — |  |  | Logical-pixel scroll offset, clamped to the resolved canvas and viewport. |
| automaticCanvasSize | string | 'None' | — | — | None, X, Y, XY |  | Extend the authored canvas minimum to visible descendant bounds on None, X, Y or XY axes. |
| absoluteCanvasSize | userdata | Vector2(0, 0) | — | — |  |  | Resolved canvas extent in logical pixels, including automatic content bounds. |
| absoluteWindowSize | userdata | Vector2(0, 0) | — | — |  |  | Resolved viewport dimensions after scrollbar insets, in logical pixels. |
| contentPadding | number | 0 | 0 | — |  |  | Padding around the scroll content. |
| scrollX | number | 0 | — | — |  |  | Horizontal scroll offset in pixels. |
| scrollY | number | 0 | 0 | — |  |  | Vertical scroll offset in pixels. |
| dragWithMouse | boolean | false | — | — |  |  | Swipe-scroll with the mouse (hold and drag the content). Touch always swipes; the mouse only does when this is on. The scrollbar thumb and wheel work either way. |
| inertia | number | 0.6 | 0 | 1 |  |  | How far the content keeps gliding after a swipe. 0 stops dead, 1 glides for a long time. |
| overscroll | number | 0.25 | 0 | 1 |  |  | Rubber-band stretch past the ends as a fraction of the window size. 0 hard stops, 0.25 feels like a phone list. |
| bounceSpeed | number | 14 | 1 | 40 |  | function | How quickly the stretch springs back after release (per second). |
| horizontalScrollBarInset | string | 'None' | — | — | None, Always, ScrollBar |  | Reserve vertical viewport space for the horizontal scrollbar: None, Always or ScrollBar (only when visible). |
| verticalScrollBarInset | string | 'None' | — | — | None, Always, ScrollBar |  | Reserve horizontal viewport space for the vertical scrollbar: None, Always or ScrollBar (only when visible). |
| scrollBarThickness | number | 3 | 0 | 64 |  |  | Thickness of the scroll bars in pixels. |
| scrollBarImageColor3 | table | {0.45, 0.7, 0.9} | — | — |  |  | Colour of the scroll bars. |
| scrollBarImageTransparency | number | 0.35 | 0 | 1 |  |  | Transparency of the scroll bars. |
| verticalScrollBarPosition | string | 'Right' | — | — | Left, Right |  | Side of the vertical scroll bar: Left or Right. |
| topImage | string | '' | — | — |  |  | Image drawn at the top end of the scroll bar. |
| midImage | string | '' | — | — |  |  | Image drawn along the middle of the scroll bar. |
| bottomImage | string | '' | — | — |  |  | Image drawn at the bottom end of the scroll bar. |

## Own methods

- `dragBy` — source/engine/ui/nodes/scrollFrame.lua:183
- `drawScrollBar` — source/engine/ui/nodes/scrollFrame.lua:104
- `drawSelf` — source/engine/ui/nodes/scrollFrame.lua:126
- `getChildOffset` — source/engine/ui/nodes/scrollFrame.lua:138
- `getChildOffsetX` — source/engine/ui/nodes/scrollFrame.lua:132
- `hasMotion` — source/engine/ui/nodes/scrollFrame.lua:173
- `initialize` — source/engine/ui/nodes/scrollFrame.lua:44
- `pointer` — source/engine/ui/nodes/scrollFrame.lua:252
- `scrollBarAt` — source/engine/ui/nodes/scrollFrame.lua:246
- `stepMotion` — source/engine/ui/nodes/scrollFrame.lua:196
- `stopMotion` — source/engine/ui/nodes/scrollFrame.lua:178
<!-- generated:end -->
