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
