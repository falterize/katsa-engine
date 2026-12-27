# UIStroke

*Node class*

Draws an outline around its parent UI node.

```lua
-- fragment
ui:create('UIStroke', { thickness = 2, color = { 1, 1, 1 } }, panel)
```

<!-- generated:begin -->
Base chain: UINode → Node

## Properties (7)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| enabled | boolean | true | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| target | string | 'Border' | — | — | Border, Text |  | Border strokes the outline of the node; Text strokes its letters. |
| color | userdata | {0, 0, 0} | — | — |  |  | Colour of the node. |
| transparency | number | 0 | 0 | 1 |  |  | 0 is opaque, 1 is invisible. |
| thickness | userdata | Vector2(0, 2) | 0 | — |  |  | Vector2 Scale/Offset: min(parent width,height)*Scale + pixel Offset. Rendering clamps Border to 64 px and Text to 8 px. |

## Own methods

- `applyLayout` — source/engine/ui/nodes/uiStroke.lua:24
- `drawSelf` — source/engine/ui/nodes/uiStroke.lua:32
- `initialize` — source/engine/ui/nodes/uiStroke.lua:13
<!-- generated:end -->
