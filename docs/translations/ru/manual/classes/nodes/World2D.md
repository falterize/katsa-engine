# World2D

*Класс узла*

2D-мир и экранный интерфейс сцены: владеет HUD, необязательной симуляцией Box2D, текущей Camera2D, гравитацией и собственными часами (`timeScale`).

<!-- generated:begin -->
Цепочка базовых классов: Node

## Свойства (10)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| visible | nil | — | — | — |  |  | Скрыть этот узел и потомков; скрытые ветви не получают ввод и не участвуют в автоматической длине прокрутки. |
| enabled | nil | — | — | — |  |  | Выкл.: узел пропускается покадровым обновлением (update, update3D, update2D). Его дети от этого не отключаются. |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |
| layerGroup | string | 'Default' | — | — | Default, Player, SceneCamera |  | Именованная группа видимости, выбираемая из матрицы сцены. Прежняя внутренняя маска: camera.layers и маски теней проверяют общие биты. Не группа физических столкновений. Пример: 1, 2 или 3 (обе). |
| gravity | number | 9.81 | 0 | — |  |  | Величина ускорения в мировых единицах в секунду в квадрате. |
| gravityDirection | userdata | Vector2(0, -1) | — | — |  |  | Направление в мировых координатах; решатель его нормализует. Ноль отключает гравитацию. |
| timeScale | number | 1 | 0 | 100 |  |  | Скорость часов этого мира, 1 — реальное время, 0 — пауза (диапазон 0..100). |
| transparency | number | 0 | 0 | 1 |  |  | 0 — непрозрачно, 1 — невидимо. |
| currentCamera | nil | — | — | — |  |  | Камера, которая рисует этот мир. |

## Собственные методы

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
