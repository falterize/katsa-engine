# NavObstacle3D

*Node class*

A moving obstacle that blocks cells of a navigation map.

<!-- generated:begin -->
Base chain: Node3D → Node

## Properties (12)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| enabled | boolean | true | — | — |  |  | Off: the node is skipped by the per-frame update (update, update3D, update2D). Its children are not disabled by it. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| position | userdata | Vector3(0, 0, 0) | — | — |  |  | Position in the parent space (Y up). For UI nodes see the UDim2 position of the layout. |
| rotation | userdata | Vector3(0, 0, 0) | — | — |  |  | Rotation in degrees. |
| scale | userdata | Vector3(1, 1, 1) | 1e-06 | — |  |  | Scale along each axis. |
| inheritScale | nil | — | — | — |  |  | Include spatial parent scale in this node frame and local translation. False strips parent scale; descendants inherit the resulting frame according to their own setting. Attachment3D defaults false. |
| blocking | boolean | true | — | — |  |  | Turn the obstacle on and off without removing the node. |
| height | number | 0 | 0 | — |  |  | Only block floors whose surface is within this height of the node (0 = every floor). |
| navMap | nil | — | — | — |  |  | NavMap3D to block. Empty = the first baked NavMap3D of the world. |
| radius | number | 1 | 0.05 | — |  | shape = 'Circle' | Radius of the circle. |
| shape | string | 'Circle' | — | — | Circle, Box |  | Footprint on the ground. |

## Own methods

- `initialize` — source/engine/nodes/core/specialNode.lua:80
- `scriptUpdate` — source/plugins/world/pathfinding/nodes/navObstacle3D.lua:92
- `update` — source/plugins/world/pathfinding/nodes/navObstacle3D.lua:92
<!-- generated:end -->
