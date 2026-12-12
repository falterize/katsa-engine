# Node3D

Base chain: Node

## Properties (10)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | NO HINT |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | nil | — | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| replicated | boolean | false | — | — |  |  | NO HINT |
| transparency | number | 0 | — | — |  |  | NO HINT |
| position | userdata | Vector3(0, 0, 0) | — | — |  |  | NO HINT |
| rotation | userdata | Vector3(0, 0, 0) | — | — |  |  | NO HINT |
| scale | userdata | Vector3(1, 1, 1) | — | — |  |  | NO HINT |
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
