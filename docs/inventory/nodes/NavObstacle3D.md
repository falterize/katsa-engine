# NavObstacle3D

Base chain: Node3D → Node

## Properties (12)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | NO HINT |
| enabled | boolean | true | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| replicated | boolean | false | — | — |  |  | NO HINT |
| position | userdata | Vector3(0, 0, 0) | — | — |  |  | NO HINT |
| rotation | userdata | Vector3(0, 0, 0) | — | — |  |  | NO HINT |
| scale | userdata | Vector3(1, 1, 1) | — | — |  |  | NO HINT |
| inheritScale | nil | — | — | — |  |  | Include spatial parent scale in this node frame and local translation. False strips parent scale; descendants inherit the resulting frame according to their own setting. Attachment3D defaults false. |
| blocking | boolean | true | — | — |  |  | Turn the obstacle on and off without removing the node. |
| height | number | 0 | 0 | — |  |  | Only block floors whose surface is within this height of the node (0 = every floor). |
| navMap | nil | — | — | — |  |  | NavMap3D to block. Empty = the first baked NavMap3D of the world. |
| radius | number | 1 | 0.05 | — |  | shape = 'Circle' | Radius of the circle. |
| shape | string | 'Circle' | — | — | Circle, Box |  | Footprint on the ground. |

## Own methods

- `initialize` — source/engine/nodes/core/specialNode.lua:50
- `scriptUpdate` — source/plugins/world/pathfinding/nodes/navObstacle3D.lua:95
- `update` — source/plugins/world/pathfinding/nodes/navObstacle3D.lua:95
