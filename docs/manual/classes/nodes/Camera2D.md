# Camera2D

*Node class*

The eye of a `World2D`. The world is drawn through its `currentCamera`; spatial nodes move with the camera and screen widgets do not.

```lua
-- example
local player = ui:create('Body2D', { position = { 100, 50 } })
local camera = ui:create('Camera2D', {
    followTarget = player,
    offset = { 0, 120 },
    zoom = 1.5,
})
ui.currentCamera = camera
```

`followTarget` makes the camera look at a node; `offset` shifts the look point (world units). `zoom` magnifies the view; `referenceHeight` is the height in pixels that corresponds to zoom 1. The camera has no smoothing: it follows the interpolated pose of its target exactly. Convert with `camera:worldToScreen(x, y)` and `camera:screenToWorld(x, y)`.

<!-- generated:begin -->
Base chain: Node2D → Node

## Properties (14)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| enabled | boolean | true | — | — |  |  | Off: the node is skipped by the per-frame update (update, update3D, update2D). Its children are not disabled by it. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| position | userdata | Vector2(0, 0) | — | — |  |  | Position in the parent space (Y up). For UI nodes see the UDim2 position of the layout. |
| rotation | number | 0 | — | — |  |  | Rotation in degrees. |
| size | userdata | Vector2(32, 32) | — | — |  |  | Size of the node. UI nodes use a UDim2 (scale and pixels). |
| scale | userdata | Vector2(1, 1) | 1e-06 | — |  |  | Scale along each axis. |
| layerGroup | string | 'Default' | — | — | Default, Player, SceneCamera |  | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| zoom | number | 1 | 0.001 | — |  |  | Zoom factor, 1 is no zoom. |
| followTarget | nil | — | — | — |  |  | Node the camera follows. |
| fov | number | 60 | 1 | 179 |  |  | Field of view in degrees. |
| referenceHeight | number | 720 | 1 | — |  |  | Height in pixels that corresponds to a zoom of 1. |
| drawDistance | number | 100000 | 0 | — |  |  | Largest distance from the camera that is drawn. |
| offset | table | {0, 0} | — | — |  |  | Added to the followed position, in world units {x, y}: the camera looks this far from its target (or from its own position without a target). |

## Own methods

- `apply` — source/engine/nodes/spatial/camera2D.lua:123
- `getFocalLength` — source/engine/nodes/spatial/camera2D.lua:97
- `getVisibleSize` — source/engine/nodes/spatial/camera2D.lua:116
- `initialize` — source/engine/nodes/spatial/camera2D.lua:18
- `mount` — source/engine/nodes/spatial/camera2D.lua:27
- `project` — source/engine/nodes/spatial/camera2D.lua:152
- `projectionScale` — source/engine/nodes/spatial/camera2D.lua:64
- `screenToWorld` — source/engine/nodes/spatial/camera2D.lua:134
- `setFocalLength` — source/engine/nodes/spatial/camera2D.lua:102
- `unproject` — source/engine/nodes/spatial/camera2D.lua:159
- `updateFollow` — source/engine/nodes/spatial/camera2D.lua:42
- `worldToScreen` — source/engine/nodes/spatial/camera2D.lua:143
<!-- generated:end -->
