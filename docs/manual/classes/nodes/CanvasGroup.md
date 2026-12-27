# CanvasGroup

*Node class*

A frame that draws its children together and applies one transparency or tint to the result.

<!-- generated:begin -->
Base chain: Frame → UINode → Node

## Properties (21)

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
| capture | boolean | false | — | — |  |  | Take pointer input over this rectangle even without click handlers, so nothing under it receives it. |
| transparency | number | 0 | 0 | 1 |  |  | 0 is opaque, 1 is invisible. |
| groupColor | table | {1, 1, 1} | — | — |  |  | Colour multiplied into the whole group picture (white keeps it unchanged). A tinted group renders into its own canvas like a translucent one. |

## Own methods

- `initialize` — source/engine/ui/nodes/canvasGroup.lua:12
- `isTinted` — source/engine/ui/nodes/canvasGroup.lua:23
<!-- generated:end -->
