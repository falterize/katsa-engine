# UINode

*Node class*

The base of every user-interface node: layout (`position`, `size`, `anchorPoint`), background, clipping, layer groups and pointer events.

<!-- generated:begin -->
Base chain: Node

## Properties (18)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| interactable | nil | — | — | — |  |  | Allow mouse/touch input in this branch. False cancels captures without stopping visual material updates or modifier work. |
| position | userdata | {0, 0, 0, 0} | — | — |  |  | Position in the parent space (Y up). For UI nodes see the UDim2 position of the layout. |
| size | userdata | {0, 0, 0, 0} | — | — |  |  | Size of the node. UI nodes use a UDim2 (scale and pixels). |
| anchorPoint | userdata | Vector2(0, 0) | — | — |  |  | Point of the node, in 0..1 of its own size, that `position` refers to. |
| relativeTo | nil | — | — | — | XY, XX, YY |  | Layout space the position and size are measured in. |
| positionRelativeTo | nil | — | — | — | XY, XX, YY |  | Overrides the layout space of `position`. |
| sizeRelativeTo | nil | — | — | — | XY, XX, YY |  | Overrides the layout space of `size`. |
| zIndex | number | 0 | — | — |  |  | Draw order among siblings; larger draws on top. |
| backgroundColor | nil | — | — | — |  |  | Background colour. |
| backgroundTransparency | nil | — | — | — |  |  | Background transparency, 0 opaque to 1 invisible. |
| clip | nil | — | — | — |  |  | Clip descendant UI to this container rectangle. False allows descendants outside its bounds; ancestor clips still apply. |
| clipMode | nil | — | — | — | Inherit, Ignore |  | Inherit keeps the clips of the ancestors; Ignore drops them (a popup that may leave its containers) but never leaves a ScrollFrame window. The node can still clip its own descendants with clip. |
| layoutStatus | nil | — | — | — |  |  | Read-only layout diagnostics. |
| layerGroup | string | 'Default' | — | — | Default, Player, SceneCamera |  | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |

## Own methods

- `drawSelf` — source/engine/ui/nodes/uiNode.lua:33
- `getAbsolutePosition` — source/engine/ui/nodes/uiNode.lua:52
- `getAbsoluteSize` — source/engine/ui/nodes/uiNode.lua:42
- `getChildOffset` — source/engine/ui/nodes/uiNode.lua:112
- `getChildOffsetX` — source/engine/ui/nodes/uiNode.lua:106
- `getPixelPosition` — source/engine/ui/nodes/uiNode.lua:68
- `getPixelSize` — source/engine/ui/nodes/uiNode.lua:61
- `getScreenCenter` — source/engine/ui/nodes/uiNode.lua:78
- `initialize` — source/engine/ui/nodes/uiNode.lua:20
- `mount` — source/engine/ui/nodes/uiNode.lua:28
- `pointer` — source/engine/ui/nodes/uiNode.lua:37
- `pointerDown` — source/engine/ui/nodes/uiNode.lua:88
- `pointerUp` — source/engine/ui/nodes/uiNode.lua:94
- `tap` — source/engine/ui/nodes/uiNode.lua:100
<!-- generated:end -->
