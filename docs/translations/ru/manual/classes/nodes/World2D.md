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

- `add` — source/engine/ui/init.lua:113
- `advance` — source/engine/ui/init.lua:433
- `bindBillboard` — source/engine/ui/init.lua:142
- `bindWorld` — source/engine/ui/init.lua:193
- `blocksWorldClick` — source/engine/ui/input/interaction.lua:105
- `buttonOf` — source/engine/ui/input/interaction.lua:29
- `canInteract` — source/engine/ui/init.lua:367
- `changed` — source/engine/ui/layout/changeTracking.lua:309
- `contains` — source/engine/ui/input/interaction.lua:13
- `create` — source/engine/ui/init.lua:225
- `createPhysics` — source/engine/ui/init.lua:277
- `draw` — source/engine/ui/drawing/drawing.lua:444
- `drawCanvasGroup` — source/engine/ui/drawing/drawing.lua:143
- `drawNode` — source/engine/ui/drawing/drawing.lua:246
- `drawRaw` — source/engine/ui/drawing/drawing.lua:391
- `drawText` — source/engine/ui/drawing/drawing.lua:64
- `fit` — source/engine/ui/layout/arrangement.lua:245
- `fontData` — source/engine/ui/init.lua:295
- `groupBounds` — source/engine/ui/drawing/drawing.lua:124
- `hasAnimatedMaterial` — source/engine/ui/layout/changeTracking.lua:325
- `hit` — source/engine/ui/input/interaction.lua:164
- `initialize` — source/engine/nodes/ui/screenUI.lua:16
- `invalidate` — source/engine/ui/init.lua:44
- `invalidatePaint` — source/engine/ui/init.lua:50
- `isWorking` — source/engine/ui/init.lua:352
- `labelButton` — source/engine/ui/init.lua:157
- `layerVisible` — source/engine/ui/init.lua:59
- `layout` — source/engine/ui/layout/arrangement.lua:124
- `layoutOnce` — source/engine/ui/layout/arrangement.lua:181
- `mount` — source/engine/nodes/ui/screenUI.lua:23
- `new` — source/engine/ui/init.lua:11
- `pointer` — source/engine/ui/input/interaction.lua:186
- `position` — source/engine/ui/input/interaction.lua:179
- `rasterFont` — source/engine/ui/init.lua:317
- `raycast` — source/engine/ui/init.lua:270
- `release` — source/engine/ui/init.lua:463
- `remove` — source/engine/ui/init.lua:181
- `screenToWorld2D` — source/engine/ui/init.lua:249
- `scrollBy` — source/engine/ui/layout/arrangement.lua:197
- `set` — source/engine/ui/init.lua:172
- `setCurrentCamera` — source/engine/ui/init.lua:238
- `setDensity` — source/engine/ui/layout/arrangement.lua:233
- `udim2` — source/engine/ui/init.lua:187
- `update` — source/engine/ui/init.lua:409
- `updateCameras` — source/engine/ui/init.lua:400
- `updateNodes` — source/engine/ui/init.lua:389
- `updateScrolling` — source/engine/ui/init.lua:451
- `validateParent` — source/engine/ui/init.lua:67
- `wake` — source/engine/ui/init.lua:444
- `wheel` — source/engine/ui/layout/arrangement.lua:216
- `worldToScreen2D` — source/engine/ui/init.lua:259
<!-- generated:end -->
