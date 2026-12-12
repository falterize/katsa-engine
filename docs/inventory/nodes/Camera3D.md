# Camera3D

Base chain: Node3D → Node

## Properties (14)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | NO HINT |
| visible | function | function: 0x7feb5cabad20 | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | nil | — | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| replicated | boolean | false | — | — |  |  | NO HINT |
| position | userdata | Vector3(0, 0, 0) | — | — |  |  | NO HINT |
| rotation | userdata | Vector3(0, 0, 0) | — | — |  |  | NO HINT |
| inheritScale | boolean | true | — | — |  |  | Include spatial parent scale in this node frame and local translation. False strips parent scale; descendants inherit the resulting frame according to their own setting. Attachment3D defaults false. |
| layerGroup | nil | — | — | — | Default, Player, SceneCamera |  | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| projectionMode | string | 'Perspective' | — | — | Perspective, Orthographic |  | Perspective shrinks distant objects; Orthographic keeps a constant scale. |
| fov | number | 83.974424991633 | 1 | 179 |  | projectionMode = 'Perspective' | Vertical field of view in degrees. |
| near | number | 1 | 0.001 | — |  | projectionMode = 'Perspective' | Perspective near clip distance; must be below far. |
| far | number | 5000 | 0.002 | — |  |  | Far clip distance; must be above near. |
| drawDistance | number | 244.94897427832 | — | — |  |  | NO HINT |
| followMode | string | 'Free' | — | — | Free, FirstPerson, ThirdPerson |  | NO HINT |

## Own methods

- `checkFov` — source/engine/cameras/camera.lua:62
- `getLookRotation` — source/engine/cameras/camera.lua:233
- `isOrthographic` — source/engine/cameras/camera.lua:76
- `look` — source/engine/cameras/camera.lua:242
- `mount` — source/engine/nodes/spatial/camera3D.lua:5
- `move` — source/engine/cameras/camera.lua:250
- `new` — source/engine/cameras/camera.lua:14
- `pixelsPerUnitAt` — source/engine/cameras/camera.lua:196
- `project` — source/engine/cameras/camera.lua:174
- `screenRay` — source/engine/cameras/camera.lua:206
- `update` — source/engine/cameras/camera.lua:80
- `viewToScreen` — source/engine/cameras/camera.lua:187
- `visible` — source/engine/cameras/camera.lua:228
- `zoomBy` — source/engine/cameras/camera.lua:70
