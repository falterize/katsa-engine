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
| size | userdata | Vector2(32, 32) | — | — |  |  | Size of the node. UI nodes use a UDim2 (scale and pixels). |
| scale | userdata | Vector2(1, 1) | 1e-06 | — |  |  | Scale along each axis. |
| transparency | number | 0 | 0 | 1 |  |  | 0 is opaque, 1 is invisible. |

## Own methods

- `getRenderWorldPose` — source/engine/nodes/spatial/node2D.lua:84
- `getWorldPose` — source/engine/nodes/spatial/node2D.lua:76
- `getWorldTransform` — source/engine/nodes/spatial/node2D.lua:45
- `initialize` — source/engine/nodes/spatial/node2D.lua:14
- `isVisible` — source/engine/nodes/spatial/node2D.lua:143
- `mount` — source/engine/nodes/spatial/node2D.lua:31
- `pointToLocalSpace` — source/engine/nodes/spatial/node2D.lua:115
- `pointToWorldSpace` — source/engine/nodes/spatial/node2D.lua:107
- `setWorldPose` — source/engine/nodes/spatial/node2D.lua:91
- `vectorToLocalSpace` — source/engine/nodes/spatial/node2D.lua:132
- `vectorToWorldSpace` — source/engine/nodes/spatial/node2D.lua:124
<!-- generated:end -->
