# Node3D

*Node class*

A spatial group for 3D: position, rotation and scale that children inherit. The base of every node that has a place in the 3D world.

```lua
-- fragment
local pivot = world:create('Node3D', { position = { 0, 1, 0 }, rotation = { 0, 45, 0 } })
world:create('Mesh3D', { shape = 'Box' }, pivot)
```

<!-- generated:begin -->
Base chain: Node

## Properties (10)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | nil | — | — | — |  |  | Off: the node is skipped by the per-frame update (update, update3D, update2D). Its children are not disabled by it. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| transparency | number | 0 | 0 | 1 |  |  | 0 is opaque, 1 is invisible. |
| position | userdata | Vector3(0, 0, 0) | — | — |  |  | Position in the parent space (Y up). For UI nodes see the UDim2 position of the layout. |
| rotation | userdata | Vector3(0, 0, 0) | — | — |  |  | Rotation in degrees. |
| scale | userdata | Vector3(1, 1, 1) | 1e-06 | — |  |  | Scale along each axis. |
| inheritScale | nil | — | — | — |  |  | Include spatial parent scale in this node frame and local translation. False strips parent scale; descendants inherit the resulting frame according to their own setting. Attachment3D defaults false. |
| layerGroup | nil | — | — | — | Default, Player, SceneCamera |  | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |

## Own methods

- `decomposeMatrix` — source/engine/nodes/spatial/transformApi.lua:61
- `getCFrame` — source/engine/nodes/spatial/node3D.lua:332
- `getEffectiveOpacity` — source/engine/nodes/spatial/node3D.lua:55
- `getLocalMatrix` — source/engine/nodes/spatial/transformApi.lua:42
- `getLocalTransform` — source/engine/nodes/spatial/transformApi.lua:49
- `getRenderWorldCFrame` — source/engine/nodes/spatial/node3D.lua:328
- `getRenderWorldMatrix` — source/engine/nodes/spatial/node3D.lua:237
- `getRenderWorldPosition` — source/engine/nodes/spatial/node3D.lua:301
- `getVisibilityState` — source/engine/nodes/spatial/node3D.lua:71
- `getWorldCFrame` — source/engine/nodes/spatial/node3D.lua:321
- `getWorldMatrix` — source/engine/nodes/spatial/node3D.lua:102
- `getWorldPosition` — source/engine/nodes/spatial/node3D.lua:309
- `getWorldTransform` — source/engine/nodes/spatial/transformApi.lua:55
- `initialize` — source/engine/nodes/spatial/node3D.lua:24
- `isVisible` — source/engine/nodes/spatial/node3D.lua:89
- `pointToLocalSpace` — source/engine/nodes/spatial/transformApi.lua:139
- `pointToWorldSpace` — source/engine/nodes/spatial/transformApi.lua:132
- `setCFrame` — source/engine/nodes/spatial/node3D.lua:337
- `setLocalMatrix` — source/engine/nodes/spatial/transformApi.lua:95
- `setLocalTransform` — source/engine/nodes/spatial/transformApi.lua:67
- `setParent` — source/engine/nodes/spatial/transformApi.lua:169
- `setWorldCFrame` — source/engine/nodes/spatial/transformApi.lua:125
- `setWorldMatrix` — source/engine/nodes/spatial/transformApi.lua:101
- `setWorldTransform` — source/engine/nodes/spatial/transformApi.lua:112
- `vectorToLocalSpace` — source/engine/nodes/spatial/transformApi.lua:155
- `vectorToWorldSpace` — source/engine/nodes/spatial/transformApi.lua:147
<!-- generated:end -->
