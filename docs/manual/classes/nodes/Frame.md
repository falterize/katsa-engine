# Frame

*Node class*

A colored rectangle: the base of the UI nodes and the usual visual of a 2D object.

```lua
-- example
local panel = ui:create('Frame', {
    position = { 0.5, -100, 0.5, -50 },
    size = { 0, 200, 0, 100 },
    backgroundColor = { 0.1, 0.1, 0.15 },
    backgroundTransparency = 0.2,
}, ui.content)
ui:create('UICorner', { radius = { 0, 12 } }, panel)
```

On the screen, `size = { 1, 0, 1, 0 }` is the whole parent. Inside a `Collider2D` the parent is the collider, so the same value gives a rectangle exactly as large as the shape. A `UICorner` child rounds the corners.

<!-- generated:begin -->
Base chain: UINode → Node

## Properties (19)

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
| clip | nil | — | — | — |  |  | Clip descendant UI to this container rectangle. False allows descendants outside its bounds; ancestor clips still apply. |
| clipMode | nil | — | — | — | Inherit, Ignore |  | Inherit keeps the clips of the ancestors; Ignore drops them (a popup that may leave its containers) but never leaves a ScrollFrame window. The node can still clip its own descendants with clip. |
| capture | nil | — | — | — |  |  | Take pointer input over this rectangle even without click handlers, so nothing under it receives it. |

## Own methods

- `drawSelf` — source/engine/ui/nodes/frame.lua:38
- `initialize` — source/engine/ui/nodes/frame.lua:16
<!-- generated:end -->
