# Node2D

*Node class*

A spatial group for 2D: position, rotation and scale (Y up, degrees counterclockwise) that children inherit. It is not a folder.

<!-- generated:begin -->
Base chain: Node

## Properties (9)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | boolean | true | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Off: the node is skipped by the per-frame update (update, update3D, update2D). Its children are not disabled by it. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| position | userdata | Vector2(0, 0) | — | — |  |  | Position in the parent space (Y up). For UI nodes see the UDim2 position of the layout. |
| rotation | number | 0 | — | — |  |  | Rotation in degrees. |
| scale | userdata | Vector2(1, 1) | — | — |  |  | Scale along each axis. |
| size | userdata | Vector2(32, 32) | — | — |  |  | Size of the node. UI nodes use a UDim2 (scale and pixels). |
| transparency | number | 0 | 0 | 1 |  |  | 0 is opaque, 1 is invisible. |

## Own methods

- `getRenderWorldPose` — source/engine/nodes/spatial/node2D.lua:83
- `getWorldPose` — source/engine/nodes/spatial/node2D.lua:75
- `getWorldTransform` — source/engine/nodes/spatial/node2D.lua:44
- `initialize` — source/engine/nodes/spatial/node2D.lua:13
- `isVisible` — source/engine/nodes/spatial/node2D.lua:142
- `mount` — source/engine/nodes/spatial/node2D.lua:30
- `pointToLocalSpace` — source/engine/nodes/spatial/node2D.lua:114
- `pointToWorldSpace` — source/engine/nodes/spatial/node2D.lua:106
- `setWorldPose` — source/engine/nodes/spatial/node2D.lua:90
- `vectorToLocalSpace` — source/engine/nodes/spatial/node2D.lua:131
- `vectorToWorldSpace` — source/engine/nodes/spatial/node2D.lua:123
<!-- generated:end -->
