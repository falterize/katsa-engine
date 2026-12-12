# ScrollFrame

Base chain: Frame → UINode → Node

## Properties (41)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | NO HINT |
| visible | boolean | true | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| replicated | boolean | false | — | — |  |  | NO HINT |
| interactable | boolean | true | — | — |  |  | Allow mouse/touch input in this branch. False cancels captures without stopping visual material updates or modifier work. |
| position | userdata | userdata: 0x7faa3db0bf68 | — | — |  |  | NO HINT |
| size | userdata | userdata: 0x7faa3db0c220 | — | — |  |  | NO HINT |
| anchorPoint | userdata | Vector2(0, 0) | — | — |  |  | NO HINT |
| relativeTo | nil | — | — | — | XY, XX, YY |  | NO HINT |
| positionRelativeTo | nil | — | — | — | XY, XX, YY |  | NO HINT |
| sizeRelativeTo | nil | — | — | — | XY, XX, YY |  | NO HINT |
| zIndex | number | 0 | — | — |  |  | NO HINT |
| backgroundColor | table | {0, 0, 0} | — | — |  |  | NO HINT |
| backgroundTransparency | number | 1 | — | — |  |  | NO HINT |
| clip | boolean | true | — | — |  |  | Clip descendant UI to this container rectangle. False allows descendants outside its bounds; ancestor clips still apply. |
| clipMode | nil | — | — | — | Inherit, Ignore |  | Inherit keeps the clips of the ancestors; Ignore drops them (a popup that may leave its containers) but never leaves a ScrollFrame window. The node can still clip its own descendants with clip. |
| layoutStatus | nil | — | — | — |  |  | NO HINT |
| layerGroup | string | 'Default' | — | — | Default, Player, SceneCamera |  | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| scrollingDirection | string | 'Y' | — | — | X, Y, XY |  | Allowed scroll axes: X, Y or XY. Changing direction resets the disabled axis. |
| scrollingEnabled | boolean | true | — | — |  |  | Allow wheel and pointer scrolling and show scrollbars. Programmatic CanvasPosition remains available. |
| canvasSize | userdata | userdata: 0x7faa3ecc1ac0 | — | — |  |  | UDim2 canvas dimensions relative to the frame plus logical pixels. AutomaticCanvasSize can extend the authored minimum. |
| canvasPosition | userdata | Vector2(0, 0) | — | — |  |  | Logical-pixel scroll offset, clamped to the resolved canvas and viewport. |
| automaticCanvasSize | string | 'None' | — | — | None, X, Y, XY |  | Extend the authored canvas minimum to visible descendant bounds on None, X, Y or XY axes. |
| absoluteCanvasSize | userdata | Vector2(0, 0) | — | — |  |  | Resolved canvas extent in logical pixels, including automatic content bounds. |
| absoluteWindowSize | userdata | Vector2(0, 0) | — | — |  |  | Resolved viewport dimensions after scrollbar insets, in logical pixels. |
| contentPadding | number | 0 | — | — |  |  | NO HINT |
| scrollX | number | 0 | — | — |  |  | NO HINT |
| scrollY | number | 0 | — | — |  |  | NO HINT |
| dragWithMouse | boolean | false | — | — |  |  | Swipe-scroll with the mouse (hold and drag the content). Touch always swipes; the mouse only does when this is on. The scrollbar thumb and wheel work either way. |
| inertia | number | 0.6 | 0 | 1 |  |  | How far the content keeps gliding after a swipe. 0 stops dead, 1 glides for a long time. |
| overscroll | number | 0.25 | 0 | 1 |  |  | Rubber-band stretch past the ends as a fraction of the window size. 0 hard stops, 0.25 feels like a phone list. |
| bounceSpeed | number | 14 | 1 | 40 |  | function | How quickly the stretch springs back after release (per second). |
| bottomImage | string | '' | — | — |  |  | NO HINT |
| horizontalScrollBarInset | string | 'None' | — | — | None, Always, ScrollBar |  | Reserve vertical viewport space for the horizontal scrollbar: None, Always or ScrollBar (only when visible). |
| midImage | string | '' | — | — |  |  | NO HINT |
| scrollBarImageColor3 | table | {0.45, 0.7, 0.9} | — | — |  |  | NO HINT |
| scrollBarImageTransparency | number | 0.35 | 0 | 1 |  |  | NO HINT |
| scrollBarThickness | number | 3 | 0 | 64 |  |  | NO HINT |
| topImage | string | '' | — | — |  |  | NO HINT |
| verticalScrollBarInset | string | 'None' | — | — | None, Always, ScrollBar |  | Reserve horizontal viewport space for the vertical scrollbar: None, Always or ScrollBar (only when visible). |
| verticalScrollBarPosition | string | 'Right' | — | — | Left, Right |  | NO HINT |

## Own methods

- `dragBy` — source/engine/ui/nodes/scrollFrame.lua:175
- `drawScrollBar` — source/engine/ui/nodes/scrollFrame.lua:103
- `drawSelf` — source/engine/ui/nodes/scrollFrame.lua:124
- `getChildOffset` — source/engine/ui/nodes/scrollFrame.lua:132
- `getChildOffsetX` — source/engine/ui/nodes/scrollFrame.lua:128
- `hasMotion` — source/engine/ui/nodes/scrollFrame.lua:166
- `initialize` — source/engine/ui/nodes/scrollFrame.lua:44
- `pointer` — source/engine/ui/nodes/scrollFrame.lua:241
- `scrollBarAt` — source/engine/ui/nodes/scrollFrame.lua:237
- `stepMotion` — source/engine/ui/nodes/scrollFrame.lua:188
- `stopMotion` — source/engine/ui/nodes/scrollFrame.lua:170
