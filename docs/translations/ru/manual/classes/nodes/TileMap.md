# TileMap

*Класс узла*

Сетка плиток из атласа с заливкой местности и созданием коллайдеров.

<!-- generated:begin -->
Цепочка базовых классов: Frame → UINode → Node

## Свойства (25)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| visible | boolean | true | — | — |  |  | Скрыть этот узел и потомков; скрытые ветви не получают ввод и не участвуют в автоматической длине прокрутки. |
| enabled | boolean | true | — | — |  |  | Приостановить ввод и время материала в этой ветке интерфейса; модификаторы перестают применяться. BillboardUI сохраняет последний холст. Видимое содержимое остаётся на экране. |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |
| position | userdata | {0, 0, 0, 0} | — | — |  |  | Позиция в пространстве родителя (Y вверх). У UI-узлов см. позицию UDim2 раскладки. |
| size | userdata | {0, 0, 0, 0} | — | — |  |  | Размер узла. UI-узлы используют UDim2 (масштаб и пиксели). |
| anchorPoint | userdata | Vector2(0, 0) | 0 | 1 |  |  | Точка узла в долях 0..1 его собственного размера, к которой относится `position`. |
| relativeTo | nil | — | — | — | XY, XX, YY |  | Пространство раскладки, в котором измеряются позиция и размер. |
| positionRelativeTo | nil | — | — | — | XY, XX, YY |  | Переопределяет пространство раскладки `position`. |
| sizeRelativeTo | nil | — | — | — | XY, XX, YY |  | Переопределяет пространство раскладки `size`. |
| zIndex | number | 0 | -100000 | 100000 |  |  | Порядок отрисовки среди соседей; больший рисуется сверху. |
| layoutStatus | nil | — | — | — |  |  | Диагностика раскладки, только чтение. |
| layerGroup | string | 'Default' | — | — | Default, Player, SceneCamera |  | Именованная группа видимости, выбираемая из матрицы сцены. Прежняя внутренняя маска: camera.layers и маски теней проверяют общие биты. Не группа физических столкновений. Пример: 1, 2 или 3 (обе). |
| interactable | boolean | true | — | — |  |  | Разрешить ввод мышью/касанием в этой ветви. False отменяет захваты, не останавливая обновления визуальных материалов и работу модификаторов. |
| backgroundColor | table | {0, 0, 0} | 0 | 1 |  |  | Цвет фона. |
| backgroundTransparency | number | 1 | 0 | 1 |  |  | Прозрачность фона, 0 — непрозрачный, 1 — невидимый. |
| clip | nil | — | — | — |  |  | Обрезать UI потомков по прямоугольнику этого контейнера. False позволяет потомкам выходить за границы; отсечения предков по-прежнему действуют. |
| clipMode | nil | — | — | — | Inherit, Ignore |  | Inherit сохраняет отсечения предков; Ignore сбрасывает их (всплывающее окно, которое может выйти из своих контейнеров), но никогда не покидает окно ScrollFrame. Узел всё равно может обрезать собственных потомков через clip. |
| capture | nil | — | — | — |  |  | Принимать ввод указателя над этим прямоугольником даже без обработчиков щелчков, чтобы ничего под ним его не получило. |
| tileSet | string | '' | — | — |  |  | Lua-файл, возвращающий набор тайлов: изображение, сетку тайлов, твёрдые тайлы и террейны. |
| mapFile | string | '' | — | — |  |  | Lua-файл с сохранёнными ячейками (TileMap:toData). Загружается при изменении. |
| cellSize | table | {16, 16} | — | — |  |  | Размер одной ячейки на экране в UI-пикселях. |
| pixelate | boolean | true | — | — |  |  | Чёткие пиксели вместо сглаживания; подходит для пиксель-арта. |
| imageColor | nil | — | 0 | 1 |  |  | Оттенок, умножаемый на изображение. |
| imageTransparency | nil | — | 0 | 1 |  |  | Прозрачность изображения. |

## Собственные методы

- `buildColliders` — source/engine/ui/nodes/tileMap.lua:221
- `cellAt` — source/engine/ui/nodes/tileMap.lua:178
- `cellOrigin` — source/engine/ui/nodes/tileMap.lua:184
- `clear` — source/engine/ui/nodes/tileMap.lua:79
- `drawSelf` — source/engine/ui/nodes/tileMap.lua:311
- `eraseCell` — source/engine/ui/nodes/tileMap.lua:125
- `fill` — source/engine/ui/nodes/tileMap.lua:147
- `fillTerrain` — source/engine/ui/nodes/tileMap.lua:162
- `getCell` — source/engine/ui/nodes/tileMap.lua:130
- `getLayer` — source/engine/ui/nodes/tileMap.lua:53
- `getTileSet` — source/engine/ui/nodes/tileMap.lua:91
- `initialize` — source/engine/ui/nodes/tileMap.lua:40
- `isSolid` — source/engine/ui/nodes/tileMap.lua:189
- `layerNames` — source/engine/ui/nodes/tileMap.lua:65
- `loadData` — source/engine/ui/nodes/tileMap.lua:271
- `pointer` — source/engine/ui/nodes/tileMap.lua:303
- `setCell` — source/engine/ui/nodes/tileMap.lua:120
- `setLayerVisible` — source/engine/ui/nodes/tileMap.lua:74
- `setTerrain` — source/engine/ui/nodes/tileMap.lua:156
- `solidRects` — source/engine/ui/nodes/tileMap.lua:213
- `tileProperty` — source/engine/ui/nodes/tileMap.lua:204
- `toData` — source/engine/ui/nodes/tileMap.lua:250
<!-- generated:end -->
