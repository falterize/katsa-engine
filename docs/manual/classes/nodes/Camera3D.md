# Camera3D

*Node class*

The eye of a `World3D`. A world draws through its `currentCamera`; the engine does not create one for you.

```lua
-- example
local camera = world:create('Camera3D', {
    position = { 0, 6, -14 },
    rotation = { 20, 0, 0 },
    fov = 70,
})
world.currentCamera = camera
```

`projectionMode` is `'Perspective'` (`fov`, `near`, `far`) or `'Orthographic'` (`orthoSize`, `zoom`). Convert between
the screen and the world with `camera:project`, `camera:screenRay` and `camera:pixelsPerUnitAt`.

<!-- generated:begin -->
Base chain: Node3D → Node

## Properties (14)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | function | function: 0x7f4efa352c40 | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | nil | — | — | — |  |  | Off: the node is skipped by the per-frame update (update, update3D, update2D). Its children are not disabled by it. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| position | userdata | Vector3(0, 0, 0) | — | — |  |  | Position in the parent space (Y up). For UI nodes see the UDim2 position of the layout. |
| rotation | userdata | Vector3(0, 0, 0) | — | — |  |  | Rotation in degrees. |
| inheritScale | boolean | true | — | — |  |  | Include spatial parent scale in this node frame and local translation. False strips parent scale; descendants inherit the resulting frame according to their own setting. Attachment3D defaults false. |
| layerGroup | nil | — | — | — | Default, Player, SceneCamera |  | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| projectionMode | string | 'Perspective' | — | — | Perspective, Orthographic |  | Perspective shrinks distant objects; Orthographic keeps a constant scale. |
| fov | number | 83.974424991633 | 1 | 179 |  | projectionMode = 'Perspective' | Vertical field of view in degrees. |
| near | number | 1 | 0.001 | — |  | projectionMode = 'Perspective' | Perspective near clip distance; must be below far. |
| far | number | 5000 | 0.002 | — |  |  | Far clip distance; must be above near. |
| drawDistance | number | 244.94897427832 | — | — |  |  | Largest distance from the camera that is drawn. |
| followMode | string | 'Free' | — | — | Free, FirstPerson, ThirdPerson |  | Camera follow style. |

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
<!-- generated:end -->
