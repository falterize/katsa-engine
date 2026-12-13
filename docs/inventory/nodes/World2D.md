# World2D

Base chain: Node

## Properties (10)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | nil | — | — | — |  |  | Off: the node is skipped by the per-frame update (update, update3D, update2D). Its children are not disabled by it. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| currentCamera | nil | — | — | — |  |  | The camera that renders this world. |
| gravity | number | 9.81 | 0 | — |  |  | Acceleration magnitude in world units per second squared. |
| gravityDirection | userdata | Vector2(0, -1) | — | — |  |  | World-space direction; normalized by the solver. Zero disables gravity. |
| layerGroup | string | 'Default' | — | — | Default, Player, SceneCamera |  | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| timeScale | number | 1 | 0 | 100 |  |  | Speed of this world clock, 1 is real time, 0 pauses (range 0..100). |
| transparency | number | 0 | 0 | 1 |  |  | 0 is opaque, 1 is invisible. |

## Own methods

- `add` — source/engine/ui/init.lua:105
- `advance` — source/engine/ui/init.lua:403
- `bindBillboard` — source/engine/ui/init.lua:132
- `bindWorld` — source/engine/ui/init.lua:177
- `blocksWorldClick` — source/engine/ui/input/interaction.lua:99
- `buttonOf` — source/engine/ui/input/interaction.lua:27
- `canInteract` — source/engine/ui/init.lua:337
- `changed` — source/engine/ui/layout/changeTracking.lua:308
- `contains` — source/engine/ui/input/interaction.lua:11
- `create` — source/engine/ui/init.lua:206
- `createPhysics` — source/engine/ui/init.lua:253
- `draw` — source/engine/ui/drawing/drawing.lua:433
- `drawCanvasGroup` — source/engine/ui/drawing/drawing.lua:137
- `drawNode` — source/engine/ui/drawing/drawing.lua:238
- `drawRaw` — source/engine/ui/drawing/drawing.lua:381
- `drawText` — source/engine/ui/drawing/drawing.lua:62
- `fit` — source/engine/ui/layout/arrangement.lua:237
- `fontData` — source/engine/ui/init.lua:271
- `groupBounds` — source/engine/ui/drawing/drawing.lua:120
- `hasAnimatedMaterial` — source/engine/ui/layout/changeTracking.lua:322
- `hit` — source/engine/ui/input/interaction.lua:157
- `initialize` — source/engine/nodes/ui/screenUI.lua:16
- `invalidate` — source/engine/ui/init.lua:42
- `invalidatePaint` — source/engine/ui/init.lua:46
- `isWorking` — source/engine/ui/init.lua:324
- `labelButton` — source/engine/ui/init.lua:147
- `layerVisible` — source/engine/ui/init.lua:54
- `layout` — source/engine/ui/layout/arrangement.lua:122
- `layoutOnce` — source/engine/ui/layout/arrangement.lua:179
- `mount` — source/engine/nodes/ui/screenUI.lua:23
- `new` — source/engine/ui/init.lua:11
- `pointer` — source/engine/ui/input/interaction.lua:176
- `position` — source/engine/ui/input/interaction.lua:171
- `rasterFont` — source/engine/ui/init.lua:291
- `raycast` — source/engine/ui/init.lua:248
- `release` — source/engine/ui/init.lua:429
- `remove` — source/engine/ui/init.lua:168
- `screenToWorld2D` — source/engine/ui/init.lua:229
- `scrollBy` — source/engine/ui/layout/arrangement.lua:193
- `set` — source/engine/ui/init.lua:160
- `setCamera2D` — source/engine/ui/init.lua:218
- `setCurrentCamera` — source/engine/ui/init.lua:218
- `setDensity` — source/engine/ui/layout/arrangement.lua:227
- `udim2` — source/engine/ui/init.lua:173
- `update` — source/engine/ui/init.lua:379
- `updateCameras` — source/engine/ui/init.lua:370
- `updateNodes` — source/engine/ui/init.lua:359
- `updateScrolling` — source/engine/ui/init.lua:419
- `validateParent` — source/engine/ui/init.lua:60
- `wake` — source/engine/ui/init.lua:414
- `wheel` — source/engine/ui/layout/arrangement.lua:211
- `worldToScreen2D` — source/engine/ui/init.lua:237
