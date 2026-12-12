# NavArea3D

Base chain: Node3D → Node

## Properties (11)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | NO HINT |
| enabled | boolean | true | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| replicated | boolean | false | — | — |  |  | NO HINT |
| position | userdata | Vector3(0, 0, 0) | — | — |  |  | NO HINT |
| rotation | userdata | Vector3(0, 0, 0) | — | — |  |  | NO HINT |
| scale | userdata | Vector3(1, 1, 1) | — | — |  |  | NO HINT |
| inheritScale | nil | — | — | — |  |  | Include spatial parent scale in this node frame and local translation. False strips parent scale; descendants inherit the resulting frame according to their own setting. Attachment3D defaults false. |
| active | boolean | true | — | — |  |  | Turn the area on and off without removing the node. |
| area | string | 'water' | — | — |  |  | Name of the area. Agents price it with areaCosts; unset areas cost 1. |
| navMap | nil | — | — | — |  |  | NavMap3D this area belongs to. Empty = every NavMap3D of the world. |
| size | userdata | Vector3(1, 1, 1) | — | — |  |  | Width, height and depth (X, Y, Z) of the box, centered on the node. |

## Own methods

- `initialize` — source/engine/nodes/core/specialNode.lua:50
- `scriptUpdate` — source/plugins/world/pathfinding/nodes/navArea3D.lua:57
- `update` — source/plugins/world/pathfinding/nodes/navArea3D.lua:57
