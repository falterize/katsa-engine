# World2D

Base chain: Node

## Properties (10)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | NO HINT |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | nil | — | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| replicated | boolean | false | — | — |  |  | NO HINT |
| currentCamera | nil | — | — | — |  |  | NO HINT |
| gravity | number | 9.81 | 0 | — |  |  | Acceleration magnitude in world units per second squared. |
| gravityDirection | userdata | Vector2(0, -1) | — | — |  |  | World-space direction; normalized by the solver. Zero disables gravity. |
| layerGroup | string | 'Default' | — | — | Default, Player, SceneCamera |  | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| timeScale | number | 1 | 0 | 100 |  |  | NO HINT |
| transparency | number | 0 | 0 | 1 |  |  | NO HINT |

## Own methods

- `add` — source/engine/ui/init.lua:105
- `advance` — source/engine/ui/init.lua:432
- `bindBillboard` — source/engine/ui/init.lua:136
- `bindWorld` — source/engine/ui/init.lua:205
- `blocksWorldClick` — source/engine/ui/input/interaction.lua:99
- `buttonOf` — source/engine/ui/input/interaction.lua:27
- `canInteract` — source/engine/ui/init.lua:366
- `canvasGroup` — source/engine/ui/init.lua:132
- `changed` — source/engine/ui/layout/changeTracking.lua:308
- `container` — source/engine/ui/init.lua:149
- `contains` — source/engine/ui/input/interaction.lua:11
- `create` — source/engine/ui/init.lua:234
- `createPhysics` — source/engine/ui/init.lua:282
- `draw` — source/engine/ui/drawing/drawing.lua:432
- `drawCanvasGroup` — source/engine/ui/drawing/drawing.lua:137
- `drawNode` — source/engine/ui/drawing/drawing.lua:238
- `drawRaw` — source/engine/ui/drawing/drawing.lua:380
- `drawText` — source/engine/ui/drawing/drawing.lua:62
- `fit` — source/engine/ui/layout/arrangement.lua:237
- `fontData` — source/engine/ui/init.lua:300
- `groupBounds` — source/engine/ui/drawing/drawing.lua:120
- `hasAnimatedMaterial` — source/engine/ui/layout/changeTracking.lua:322
- `hit` — source/engine/ui/input/interaction.lua:157
- `image` — source/engine/ui/init.lua:157
- `initialize` — source/engine/nodes/ui/screenUI.lua:16
- `invalidate` — source/engine/ui/init.lua:42
- `invalidatePaint` — source/engine/ui/init.lua:46
- `isWorking` — source/engine/ui/init.lua:353
- `labelButton` — source/engine/ui/init.lua:167
- `layerVisible` — source/engine/ui/init.lua:54
- `layout` — source/engine/ui/layout/arrangement.lua:122
- `layoutOnce` — source/engine/ui/layout/arrangement.lua:179
- `mount` — source/engine/nodes/ui/screenUI.lua:23
- `new` — source/engine/ui/init.lua:11
- `pointer` — source/engine/ui/input/interaction.lua:176
- `position` — source/engine/ui/input/interaction.lua:171
- `rasterFont` — source/engine/ui/init.lua:320
- `raycast` — source/engine/ui/init.lua:277
- `release` — source/engine/ui/init.lua:458
- `remove` — source/engine/ui/init.lua:196
- `screenToWorld2D` — source/engine/ui/init.lua:258
- `scroll` — source/engine/ui/init.lua:184
- `scrollBy` — source/engine/ui/layout/arrangement.lua:193
- `set` — source/engine/ui/init.lua:188
- `setCamera2D` — source/engine/ui/init.lua:247
- `setCurrentCamera` — source/engine/ui/init.lua:247
- `setDensity` — source/engine/ui/layout/arrangement.lua:227
- `slider` — source/engine/ui/init.lua:180
- `text` — source/engine/ui/init.lua:153
- `udim2` — source/engine/ui/init.lua:201
- `update` — source/engine/ui/init.lua:408
- `updateCameras` — source/engine/ui/init.lua:399
- `updateNodes` — source/engine/ui/init.lua:388
- `updateScrolling` — source/engine/ui/init.lua:448
- `validateParent` — source/engine/ui/init.lua:60
- `video` — source/engine/ui/init.lua:161
- `wake` — source/engine/ui/init.lua:443
- `wheel` — source/engine/ui/layout/arrangement.lua:211
- `worldToScreen2D` — source/engine/ui/init.lua:266
