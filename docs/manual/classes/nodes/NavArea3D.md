# NavArea3D

*Node class*

A region of a navigation map with a different cost or flag.

<!-- generated:begin -->
Base chain: Node3D → Node

## Properties (11)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| enabled | boolean | true | — | — |  |  | Off: the node is skipped by the per-frame update (update, update3D, update2D). Its children are not disabled by it. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| position | userdata | Vector3(0, 0, 0) | — | — |  |  | Position in the parent space (Y up). For UI nodes see the UDim2 position of the layout. |
| rotation | userdata | Vector3(0, 0, 0) | — | — |  |  | Rotation in degrees. |
| scale | userdata | Vector3(1, 1, 1) | 1e-06 | — |  |  | Scale along each axis. |
| inheritScale | nil | — | — | — |  |  | Include spatial parent scale in this node frame and local translation. False strips parent scale; descendants inherit the resulting frame according to their own setting. Attachment3D defaults false. |
| active | boolean | true | — | — |  |  | Turn the area on and off without removing the node. |
| area | string | 'water' | — | — |  |  | Name of the area. Agents price it with areaCosts; unset areas cost 1. |
| navMap | nil | — | — | — |  |  | NavMap3D this area belongs to. Empty = every NavMap3D of the world. |
| size | userdata | Vector3(1, 1, 1) | — | — |  |  | Width, height and depth (X, Y, Z) of the box, centered on the node. |

## Own methods

- `initialize` — source/engine/nodes/core/specialNode.lua:80
- `scriptUpdate` — source/plugins/world/pathfinding/nodes/navArea3D.lua:55
- `update` — source/plugins/world/pathfinding/nodes/navArea3D.lua:55
<!-- generated:end -->
