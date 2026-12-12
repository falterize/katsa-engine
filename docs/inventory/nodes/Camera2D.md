# Camera2D

Base chain: Node2D → Node

## Properties (14)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | NO HINT |
| enabled | boolean | true | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| replicated | boolean | false | — | — |  |  | NO HINT |
| position | userdata | Vector2(0, 0) | — | — |  |  | NO HINT |
| rotation | number | 0 | — | — |  |  | NO HINT |
| scale | userdata | Vector2(1, 1) | — | — |  |  | NO HINT |
| size | userdata | Vector2(32, 32) | — | — |  |  | NO HINT |
| drawDistance | number | 100000 | 0 | — |  |  | NO HINT |
| followTarget | nil | — | — | — |  |  | NO HINT |
| fov | number | 60 | 1 | 179 |  |  | NO HINT |
| layerGroup | string | 'Default' | — | — | Default, Player, SceneCamera |  | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| offset | table | {0, 0} | — | — |  |  | BillboardUI anchor translation on support-local X/Y/Z axes, in world units. Ramp instead uses UDim2: Scale relative to the content area plus pixels. |
| referenceHeight | number | 720 | 1 | — |  |  | NO HINT |
| zoom | number | 1 | 0.001 | — |  |  | NO HINT |

## Own methods

- `apply` — source/engine/nodes/spatial/camera2D.lua:75
- `getFocalLength` — source/engine/nodes/spatial/camera2D.lua:61
- `getVisibleSize` — source/engine/nodes/spatial/camera2D.lua:70
- `initialize` — source/engine/nodes/spatial/camera2D.lua:15
- `mount` — source/engine/nodes/spatial/camera2D.lua:24
- `project` — source/engine/nodes/spatial/camera2D.lua:100
- `projectionScale` — source/engine/nodes/spatial/camera2D.lua:50
- `screenToWorld` — source/engine/nodes/spatial/camera2D.lua:85
- `setFocalLength` — source/engine/nodes/spatial/camera2D.lua:65
- `unproject` — source/engine/nodes/spatial/camera2D.lua:104
- `updateFollow` — source/engine/nodes/spatial/camera2D.lua:37
- `worldToScreen` — source/engine/nodes/spatial/camera2D.lua:93
