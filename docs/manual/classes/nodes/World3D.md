# World3D

*Node class*

The 3D world of a scene: it owns the node tree, the physics, the current Camera3D, gravity, the `Environment` and a clock (`timeScale`). Create nodes with `world:create`.

<!-- generated:begin -->
Base chain: Node3D → Node

## Properties (11)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'World3D' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | nil | — | — | — |  |  | Off: the node is skipped by the per-frame update (update, update3D, update2D). Its children are not disabled by it. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| transparency | number | 0 | 0 | 1 |  |  | 0 is opaque, 1 is invisible. |
| inheritScale | nil | — | — | — |  |  | Include spatial parent scale in this node frame and local translation. False strips parent scale; descendants inherit the resulting frame according to their own setting. Attachment3D defaults false. |
| layerGroup | nil | — | — | — | Default, Player, SceneCamera |  | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| currentCamera | nil | — | — | — |  |  | The camera that renders this world. |
| timeScale | number | 1 | 0 | 100 |  |  | Speed of this world clock, 1 is real time, 0 pauses (range 0..100). |
| gravity | number | 9.81 | 0 | — |  |  | Acceleration magnitude in world units per second squared. |
| gravityDirection | userdata | Vector3(0, -1, 0) | — | — |  |  | World-space direction; normalized by the solver. Zero disables gravity. |

## Own methods

- `advance` — source/engine/nodes/spatial/world3D.lua:139
- `configure` — source/engine/nodes/spatial/world3D.lua:127
- `create` — source/engine/nodes/spatial/world3D.lua:95
- `initialize` — source/engine/nodes/spatial/world3D.lua:48
- `loadModel` — source/engine/nodes/spatial/world3D.lua:102
- `mount` — source/engine/nodes/spatial/world3D.lua:53
- `registerNodeType` — source/engine/nodes/spatial/world3D.lua:122
- `setCurrentCamera` — source/engine/nodes/spatial/world3D.lua:113
- `setInteractionSource` — source/engine/nodes/spatial/world3D.lua:133
- `updateNodes` — source/engine/nodes/spatial/world3D.lua:108
<!-- generated:end -->
