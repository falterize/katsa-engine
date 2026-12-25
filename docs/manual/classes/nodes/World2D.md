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
| currentCamera | nil | — | — | — |  |  | The camera that renders this world. |
| gravity | number | 9.81 | 0 | — |  |  | Acceleration magnitude in world units per second squared. |
| gravityDirection | userdata | Vector2(0, -1) | — | — |  |  | World-space direction; normalized by the solver. Zero disables gravity. |
| layerGroup | string | 'Default' | — | — | Default, Player, SceneCamera |  | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| timeScale | number | 1 | 0 | 100 |  |  | Speed of this world clock, 1 is real time, 0 pauses (range 0..100). |
| transparency | number | 0 | 0 | 1 |  |  | 0 is opaque, 1 is invisible. |

## Own methods

- `add` — source/engine/ui/init.lua:115
- `advance` — source/engine/ui/init.lua:434
- `bindBillboard` — source/engine/ui/init.lua:144
- `bindWorld` — source/engine/ui/init.lua:195
- `blocksWorldClick` — source/engine/ui/input/interaction.lua:102
- `buttonOf` — source/engine/ui/input/interaction.lua:29
- `canInteract` — source/engine/ui/init.lua:368
- `changed` — source/engine/ui/layout/changeTracking.lua:309
- `contains` — source/engine/ui/input/interaction.lua:13
- `create` — source/engine/ui/init.lua:227
- `createPhysics` — source/engine/ui/init.lua:278
- `draw` — source/engine/ui/drawing/drawing.lua:444
- `drawCanvasGroup` — source/engine/ui/drawing/drawing.lua:143
- `drawNode` — source/engine/ui/drawing/drawing.lua:246
- `drawRaw` — source/engine/ui/drawing/drawing.lua:391
- `drawText` — source/engine/ui/drawing/drawing.lua:64
- `fit` — source/engine/ui/layout/arrangement.lua:245
- `fontData` — source/engine/ui/init.lua:296
- `groupBounds` — source/engine/ui/drawing/drawing.lua:124
- `hasAnimatedMaterial` — source/engine/ui/layout/changeTracking.lua:325
- `hit` — source/engine/ui/input/interaction.lua:161
- `initialize` — source/engine/nodes/ui/screenUI.lua:16
- `invalidate` — source/engine/ui/init.lua:44
- `invalidatePaint` — source/engine/ui/init.lua:50
- `isWorking` — source/engine/ui/init.lua:353
- `labelButton` — source/engine/ui/init.lua:159
- `layerVisible` — source/engine/ui/init.lua:60
- `layout` — source/engine/ui/layout/arrangement.lua:124
- `layoutOnce` — source/engine/ui/layout/arrangement.lua:181
- `mount` — source/engine/nodes/ui/screenUI.lua:23
- `new` — source/engine/ui/init.lua:11
- `pointer` — source/engine/ui/input/interaction.lua:183
- `position` — source/engine/ui/input/interaction.lua:176
- `rasterFont` — source/engine/ui/init.lua:318
- `release` — source/engine/ui/init.lua:464
- `remove` — source/engine/ui/init.lua:183
- `screenToLayout` — source/engine/ui/init.lua:251
- `screenToWorld2D` — source/engine/ui/init.lua:257
- `scrollBy` — source/engine/ui/layout/arrangement.lua:197
- `set` — source/engine/ui/init.lua:174
- `setCurrentCamera` — source/engine/ui/init.lua:240
- `setDensity` — source/engine/ui/layout/arrangement.lua:233
- `udim2` — source/engine/ui/init.lua:189
- `update` — source/engine/ui/init.lua:410
- `updateCameras` — source/engine/ui/init.lua:401
- `updateNodes` — source/engine/ui/init.lua:390
- `updateScrolling` — source/engine/ui/init.lua:452
- `validateParent` — source/engine/ui/init.lua:72
- `wake` — source/engine/ui/init.lua:445
- `wheel` — source/engine/ui/layout/arrangement.lua:216
- `worldToScreen2D` — source/engine/ui/init.lua:267
<!-- generated:end -->
