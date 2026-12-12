# World3D

Base chain: Node3D → Node

## Properties (11)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'World3D' | — | — |  |  | NO HINT |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | nil | — | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| replicated | boolean | false | — | — |  |  | NO HINT |
| transparency | number | 0 | — | — |  |  | NO HINT |
| inheritScale | nil | — | — | — |  |  | Include spatial parent scale in this node frame and local translation. False strips parent scale; descendants inherit the resulting frame according to their own setting. Attachment3D defaults false. |
| layerGroup | nil | — | — | — | Default, Player, SceneCamera |  | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| currentCamera | nil | — | — | — |  |  | NO HINT |
| timeScale | number | 1 | — | — |  |  | NO HINT |
| gravity | number | 9.81 | 0 | — |  |  | Acceleration magnitude in world units per second squared. |
| gravityDirection | userdata | Vector3(0, -1, 0) | — | — |  |  | World-space direction; normalized by the solver. Zero disables gravity. |

## Own methods

- `advance` — source/engine/nodes/spatial/world3D.lua:125
- `configure` — source/engine/nodes/spatial/world3D.lua:113
- `create` — source/engine/nodes/spatial/world3D.lua:88
- `initialize` — source/engine/nodes/spatial/world3D.lua:43
- `mount` — source/engine/nodes/spatial/world3D.lua:48
- `registerNodeType` — source/engine/nodes/spatial/world3D.lua:108
- `setCurrentCamera` — source/engine/nodes/spatial/world3D.lua:99
- `setInteractionSource` — source/engine/nodes/spatial/world3D.lua:119
- `updateNodes` — source/engine/nodes/spatial/world3D.lua:94
