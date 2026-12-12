# UINode

Base chain: Node

## Properties (18)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | NO HINT |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| replicated | boolean | false | — | — |  |  | NO HINT |
| interactable | nil | — | — | — |  |  | Allow mouse/touch input in this branch. False cancels captures without stopping visual material updates or modifier work. |
| position | userdata | userdata: 0x7faa3d902d68 | — | — |  |  | NO HINT |
| size | userdata | userdata: 0x7faa3d903020 | — | — |  |  | NO HINT |
| anchorPoint | userdata | Vector2(0, 0) | — | — |  |  | NO HINT |
| relativeTo | nil | — | — | — | XY, XX, YY |  | NO HINT |
| positionRelativeTo | nil | — | — | — | XY, XX, YY |  | NO HINT |
| sizeRelativeTo | nil | — | — | — | XY, XX, YY |  | NO HINT |
| zIndex | number | 0 | — | — |  |  | NO HINT |
| backgroundColor | nil | — | — | — |  |  | NO HINT |
| backgroundTransparency | nil | — | — | — |  |  | NO HINT |
| clip | nil | — | — | — |  |  | Clip descendant UI to this container rectangle. False allows descendants outside its bounds; ancestor clips still apply. |
| clipMode | nil | — | — | — | Inherit, Ignore |  | Inherit keeps the clips of the ancestors; Ignore drops them (a popup that may leave its containers) but never leaves a ScrollFrame window. The node can still clip its own descendants with clip. |
| layoutStatus | nil | — | — | — |  |  | NO HINT |
| layerGroup | string | 'Default' | — | — | Default, Player, SceneCamera |  | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |

## Own methods

- `click` — source/engine/ui/nodes/uiNode.lua:85
- `drawSelf` — source/engine/ui/nodes/uiNode.lua:22
- `getAbsolutePosition` — source/engine/ui/nodes/uiNode.lua:39
- `getAbsoluteSize` — source/engine/ui/nodes/uiNode.lua:29
- `getChildOffset` — source/engine/ui/nodes/uiNode.lua:94
- `getChildOffsetX` — source/engine/ui/nodes/uiNode.lua:90
- `getPixelPosition` — source/engine/ui/nodes/uiNode.lua:55
- `getPixelSize` — source/engine/ui/nodes/uiNode.lua:48
- `getScreenCenter` — source/engine/ui/nodes/uiNode.lua:65
- `initialize` — source/engine/ui/nodes/uiNode.lua:9
- `mount` — source/engine/ui/nodes/uiNode.lua:17
- `pointer` — source/engine/ui/nodes/uiNode.lua:24
- `press` — source/engine/ui/nodes/uiNode.lua:75
- `release` — source/engine/ui/nodes/uiNode.lua:80
