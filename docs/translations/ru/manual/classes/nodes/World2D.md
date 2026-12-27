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
| currentCamera | nil | — | — | — |  |  | Камера, которая рисует этот мир. |
| gravity | number | 9.81 | 0 | — |  |  | Величина ускорения в мировых единицах в секунду в квадрате. |
| gravityDirection | userdata | Vector2(0, -1) | — | — |  |  | Направление в мировых координатах; решатель его нормализует. Ноль отключает гравитацию. |
| layerGroup | string | 'Default' | — | — | Default, Player, SceneCamera |  | Именованная группа видимости, выбираемая из матрицы сцены. Прежняя внутренняя маска: camera.layers и маски теней проверяют общие биты. Не группа физических столкновений. Пример: 1, 2 или 3 (обе). |
| timeScale | number | 1 | 0 | 100 |  |  | Скорость часов этого мира, 1 — реальное время, 0 — пауза (диапазон 0..100). |
| transparency | number | 0 | 0 | 1 |  |  | 0 — непрозрачно, 1 — невидимо. |

## Собственные методы

- `add` — source/engine/ui/init.lua:130
- `advance` — source/engine/ui/init.lua:451
- `bindBillboard` — source/engine/ui/init.lua:161
- `bindWorld` — source/engine/ui/init.lua:212
- `blocksWorldClick` — source/engine/ui/input/interaction.lua:102
- `buttonOf` — source/engine/ui/input/interaction.lua:29
- `canInteract` — source/engine/ui/init.lua:385
- `changed` — source/engine/ui/layout/changeTracking.lua:308
- `contains` — source/engine/ui/input/interaction.lua:13
- `create` — source/engine/ui/init.lua:244
- `createPhysics` — source/engine/ui/init.lua:295
- `draw` — source/engine/ui/drawing/drawing.lua:457
- `drawCanvasGroup` — source/engine/ui/drawing/drawing.lua:143
- `drawNode` — source/engine/ui/drawing/drawing.lua:259
- `drawRaw` — source/engine/ui/drawing/drawing.lua:404
- `drawText` — source/engine/ui/drawing/drawing.lua:63
- `fit` — source/engine/ui/layout/arrangement.lua:248
- `fontData` — source/engine/ui/init.lua:313
- `groupBounds` — source/engine/ui/drawing/drawing.lua:124
- `hasAnimatedMaterial` — source/engine/ui/layout/changeTracking.lua:324
- `hit` — source/engine/ui/input/interaction.lua:161
- `initialize` — source/engine/nodes/ui/screenUI.lua:17
- `invalidate` — source/engine/ui/init.lua:45
- `invalidatePaint` — source/engine/ui/init.lua:51
- `isWorking` — source/engine/ui/init.lua:370
- `labelButton` — source/engine/ui/init.lua:176
- `layerVisible` — source/engine/ui/init.lua:61
- `layout` — source/engine/ui/layout/arrangement.lua:127
- `layoutOnce` — source/engine/ui/layout/arrangement.lua:184
- `mount` — source/engine/nodes/ui/screenUI.lua:24
- `new` — source/engine/ui/init.lua:12
- `pointer` — source/engine/ui/input/interaction.lua:183
- `position` — source/engine/ui/input/interaction.lua:176
- `rasterFont` — source/engine/ui/init.lua:335
- `release` — source/engine/ui/init.lua:481
- `remove` — source/engine/ui/init.lua:200
- `screenToLayout` — source/engine/ui/init.lua:268
- `screenToWorld2D` — source/engine/ui/init.lua:274
- `scrollBy` — source/engine/ui/layout/arrangement.lua:200
- `set` — source/engine/ui/init.lua:191
- `setCurrentCamera` — source/engine/ui/init.lua:257
- `setDensity` — source/engine/ui/layout/arrangement.lua:236
- `udim2` — source/engine/ui/init.lua:206
- `update` — source/engine/ui/init.lua:427
- `updateCameras` — source/engine/ui/init.lua:418
- `updateNodes` — source/engine/ui/init.lua:407
- `updateScrolling` — source/engine/ui/init.lua:469
- `validateParent` — source/engine/ui/init.lua:73
- `wake` — source/engine/ui/init.lua:462
- `wheel` — source/engine/ui/layout/arrangement.lua:219
- `worldToScreen2D` — source/engine/ui/init.lua:284
<!-- generated:end -->
