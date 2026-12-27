# LODGroup

*Node class*

Switches between detail levels by camera distance, with an optional billboard. Needs the `lod` plugin.

```lua
-- fragment
-- needs plugins = { lod = true }
world:create('LODGroup', { distances = { 20, 60 } })
```

<!-- generated:begin -->
Base chain: Node3D → Node

## Properties (25)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | boolean | true | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Off: the node is skipped by the per-frame update (update, update3D, update2D). Its children are not disabled by it. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| transparency | number | 0 | 0 | 1 |  |  | 0 is opaque, 1 is invisible. |
| position | userdata | Vector3(0, 0, 0) | — | — |  |  | Position in the parent space (Y up). For UI nodes see the UDim2 position of the layout. |
| rotation | userdata | Vector3(0, 0, 0) | — | — |  |  | Rotation in degrees. |
| scale | userdata | Vector3(1, 1, 1) | 1e-06 | — |  |  | Scale along each axis. |
| inheritScale | nil | — | — | — |  |  | Include spatial parent scale in this node frame and local translation. False strips parent scale; descendants inherit the resulting frame according to their own setting. Attachment3D defaults false. |
| layerGroup | nil | — | — | — | Default, Player, SceneCamera |  | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| animationRates | string | '' | — | — |  |  | Animator pose rate (per second) for each level, comma separated (for example 60, 30, 10). Empty leaves the animation rate alone. |
| bias | number | 1 | 0.1 | 10 |  |  | Above 1 lowers the detail sooner (weak devices), below 1 keeps it longer. |
| billboardHeight | number | 0 | 0 | — |  | billboardImage present | Billboard height in world units; 0 uses the group radius. |
| billboardImage | string | '' | — | — |  |  | An image (with transparency) that becomes a last, flat level which turns to face the camera. |
| billboardPivot | string | 'Bottom' | — | — | Bottom, Center | billboardImage present | Bottom puts the group position at the lower edge (trees), Center in the middle. |
| billboardWidth | number | 0 | 0 | — |  | billboardImage present | Billboard width in world units; 0 uses the group radius. |
| distances | string | '' | — | — |  | mode = 'Distance' | Where each next level starts, comma separated (for example 25, 60, 150): level 1 from 25, level 2 from 60, hidden beyond 150. Empty or 0 entries use defaults from the group radius. |
| fadeTime | number | 0 | 0 | 5 |  |  | Seconds the old and the new level cross-fade; 0 switches at once. |
| forceLevel | number | -1 | -1 | — |  |  | Pins one level (0 = most detailed); -1 chooses by the camera. |
| hysteresis | number | 0.1 | 0 | 0.5 |  |  | A finer level returns only after passing its switch point by this fraction, so a group on the border does not flicker. |
| level | nil | — | — | — |  |  | The level shown now; -1 when the group is hidden. |
| mode | string | 'Distance' | — | — | Distance, ScreenSize |  | Distance switches by camera distance in world units; ScreenSize by how tall the group looks (fraction of the screen height). |
| radius | number | 0 | 0 | — |  |  | Size of the group for the defaults and for ScreenSize; 0 measures level 0. |
| referenceFov | number | 83.974424991633 | 0 | 179 |  | mode = 'Distance' | The field of view the distances were set for. A zoomed-in camera counts as nearer, so zoom keeps its detail. 0 turns this off. |
| shadowLevel | number | -1 | -1 | — |  |  | The last level that casts shadows; -1 keeps every level as authored. |

## Own methods

- `getLevel` — source/plugins/world/lod/nodes/lodGroup.lua:131
- `initialize` — source/engine/nodes/core/specialNode.lua:80
- `scriptUpdate` — source/plugins/world/lod/nodes/lodGroup.lua:372
- `update` — source/plugins/world/lod/nodes/lodGroup.lua:372
<!-- generated:end -->
