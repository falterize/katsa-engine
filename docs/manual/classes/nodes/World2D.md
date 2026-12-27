# World2D

*Node class*

The 2D world and screen UI of a scene: it owns the HUD, the optional Box2D simulation, the current Camera2D, gravity and its own clock (`timeScale`).

<!-- generated:begin -->
Base chain: Node

## Properties (10)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | nil | — | — | — |  |  | Off: the node is skipped by the per-frame update (update, update3D, update2D). Its children are not disabled by it. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| layerGroup | string | 'Default' | — | — | Default, Player, SceneCamera |  | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| gravity | number | 9.81 | 0 | — |  |  | Acceleration magnitude in world units per second squared. |
| gravityDirection | userdata | Vector2(0, -1) | — | — |  |  | World-space direction; normalized by the solver. Zero disables gravity. |
| timeScale | number | 1 | 0 | 100 |  |  | Speed of this world clock, 1 is real time, 0 pauses (range 0..100). |
| transparency | number | 0 | 0 | 1 |  |  | 0 is opaque, 1 is invisible. |
| currentCamera | nil | — | — | — |  |  | The camera that renders this world. |

## Own methods

- `add` — source/engine/ui/init.lua:131
- `advance` — source/engine/ui/init.lua:452
- `bindBillboard` — source/engine/ui/init.lua:162
- `bindWorld` — source/engine/ui/init.lua:213
- `blocksWorldClick` — source/engine/ui/input/interaction.lua:102
- `buttonOf` — source/engine/ui/input/interaction.lua:29
- `canInteract` — source/engine/ui/init.lua:386
- `changed` — source/engine/ui/layout/changeTracking.lua:308
- `contains` — source/engine/ui/input/interaction.lua:13
- `create` — source/engine/ui/init.lua:245
- `createPhysics` — source/engine/ui/init.lua:296
- `draw` — source/engine/ui/drawing/drawing.lua:491
- `drawCanvasGroup` — source/engine/ui/drawing/drawing.lua:143
- `drawNode` — source/engine/ui/drawing/drawing.lua:259
- `drawRaw` — source/engine/ui/drawing/drawing.lua:438
- `drawText` — source/engine/ui/drawing/drawing.lua:63
- `fit` — source/engine/ui/layout/arrangement.lua:248
- `fontData` — source/engine/ui/init.lua:314
- `groupBounds` — source/engine/ui/drawing/drawing.lua:124
- `hasAnimatedMaterial` — source/engine/ui/layout/changeTracking.lua:324
- `hit` — source/engine/ui/input/interaction.lua:161
- `initialize` — source/engine/nodes/ui/screenUI.lua:19
- `invalidate` — source/engine/ui/init.lua:46
- `invalidatePaint` — source/engine/ui/init.lua:52
- `isWorking` — source/engine/ui/init.lua:371
- `labelButton` — source/engine/ui/init.lua:177
- `layerVisible` — source/engine/ui/init.lua:62
- `layout` — source/engine/ui/layout/arrangement.lua:127
- `layoutOnce` — source/engine/ui/layout/arrangement.lua:184
- `mount` — source/engine/nodes/ui/screenUI.lua:26
- `new` — source/engine/ui/init.lua:13
- `pointer` — source/engine/ui/input/interaction.lua:183
- `position` — source/engine/ui/input/interaction.lua:176
- `rasterFont` — source/engine/ui/init.lua:336
- `release` — source/engine/ui/init.lua:482
- `remove` — source/engine/ui/init.lua:201
- `screenToLayout` — source/engine/ui/init.lua:269
- `screenToWorld2D` — source/engine/ui/init.lua:275
- `scrollBy` — source/engine/ui/layout/arrangement.lua:200
- `set` — source/engine/ui/init.lua:192
- `setCurrentCamera` — source/engine/ui/init.lua:258
- `setDensity` — source/engine/ui/layout/arrangement.lua:236
- `udim2` — source/engine/ui/init.lua:207
- `update` — source/engine/ui/init.lua:428
- `updateCameras` — source/engine/ui/init.lua:419
- `updateNodes` — source/engine/ui/init.lua:408
- `updateScrolling` — source/engine/ui/init.lua:470
- `validateParent` — source/engine/ui/init.lua:74
- `wake` — source/engine/ui/init.lua:463
- `wheel` — source/engine/ui/layout/arrangement.lua:219
- `worldToScreen2D` — source/engine/ui/init.lua:285
<!-- generated:end -->
