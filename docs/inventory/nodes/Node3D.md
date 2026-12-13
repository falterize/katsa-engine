# Node3D

Base chain: Node

## Properties (10)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | nil | — | — | — |  |  | Off: the node is skipped by the per-frame update (update, update3D, update2D). Its children are not disabled by it. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| transparency | number | 0 | — | — |  |  | 0 is opaque, 1 is invisible. |
| position | userdata | Vector3(0, 0, 0) | — | — |  |  | Position in the parent space (Y up). For UI nodes see the UDim2 position of the layout. |
| rotation | userdata | Vector3(0, 0, 0) | — | — |  |  | Rotation in degrees. |
| scale | userdata | Vector3(1, 1, 1) | — | — |  |  | Scale along each axis. |
| inheritScale | nil | — | — | — |  |  | Include spatial parent scale in this node frame and local translation. False strips parent scale; descendants inherit the resulting frame according to their own setting. Attachment3D defaults false. |
| layerGroup | nil | — | — | — | Default, Player, SceneCamera |  | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |

## Own methods

- `getCFrame` — source/engine/nodes/spatial/node3D.lua:301
- `getEffectiveOpacity` — source/engine/nodes/spatial/node3D.lua:42
- `getLocalMatrix` — source/engine/nodes/spatial/transformApi.lua:42
- `getLocalTransform` — source/engine/nodes/spatial/transformApi.lua:47
- `getRenderWorldMatrix` — source/engine/nodes/spatial/node3D.lua:217
- `getRenderWorldPosition` — source/engine/nodes/spatial/node3D.lua:279
- `getVisibilityState` — source/engine/nodes/spatial/node3D.lua:58
- `getWorldCFrame` — source/engine/nodes/spatial/node3D.lua:297
- `getWorldMatrix` — source/engine/nodes/spatial/node3D.lua:86
- `getWorldPosition` — source/engine/nodes/spatial/node3D.lua:286
- `getWorldTransform` — source/engine/nodes/spatial/transformApi.lua:51
- `initialize` — source/engine/nodes/spatial/node3D.lua:12
- `isVisible` — source/engine/nodes/spatial/node3D.lua:75
- `pointToLocalSpace` — source/engine/nodes/spatial/transformApi.lua:120
- `pointToWorldSpace` — source/engine/nodes/spatial/transformApi.lua:114
- `setCFrame` — source/engine/nodes/spatial/node3D.lua:305
- `setLocalMatrix` — source/engine/nodes/spatial/transformApi.lua:80
- `setLocalTransform` — source/engine/nodes/spatial/transformApi.lua:55
- `setParent` — source/engine/nodes/spatial/transformApi.lua:146
- `setWorldCFrame` — source/engine/nodes/spatial/transformApi.lua:108
- `setWorldMatrix` — source/engine/nodes/spatial/transformApi.lua:84
- `setWorldTransform` — source/engine/nodes/spatial/transformApi.lua:93
- `vectorToLocalSpace` — source/engine/nodes/spatial/transformApi.lua:134
- `vectorToWorldSpace` — source/engine/nodes/spatial/transformApi.lua:127
