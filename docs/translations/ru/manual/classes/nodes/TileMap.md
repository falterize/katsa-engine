# TileMap

*Класс узла*

Сетка плиток из атласа с заливкой местности и созданием коллайдеров.

<!-- generated:begin -->
Цепочка базовых классов: Frame → UINode → Node

## Свойства (24)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| visible | boolean | true | — | — |  |  | Скрыть этот узел и потомков; скрытые ветви не получают ввод и не участвуют в автоматической длине прокрутки. |
| enabled | boolean | true | — | — |  |  | Приостановить ввод и время материала в этой ветке интерфейса; модификаторы перестают применяться. BillboardUI сохраняет последний холст. Видимое содержимое остаётся на экране. |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |
| interactable | boolean | true | — | — |  |  | Разрешить ввод мышью/касанием в этой ветви. False отменяет захваты, не останавливая обновления визуальных материалов и работу модификаторов. |
| position | userdata | {0, 0, 0, 0} | — | — |  |  | Позиция в пространстве родителя (Y вверх). У UI-узлов см. позицию UDim2 раскладки. |
| size | userdata | {0, 0, 0, 0} | — | — |  |  | Размер узла. UI-узлы используют UDim2 (масштаб и пиксели). |
| anchorPoint | userdata | Vector2(0, 0) | — | — |  |  | Точка узла в долях 0..1 его собственного размера, к которой относится `position`. |
| relativeTo | nil | — | — | — | XY, XX, YY |  | Пространство раскладки, в котором измеряются позиция и размер. |
| positionRelativeTo | nil | — | — | — | XY, XX, YY |  | Переопределяет пространство раскладки `position`. |
| sizeRelativeTo | nil | — | — | — | XY, XX, YY |  | Переопределяет пространство раскладки `size`. |
| zIndex | number | 0 | — | — |  |  | Порядок отрисовки среди соседей; больший рисуется сверху. |
| backgroundColor | table | {0, 0, 0} | — | — |  |  | Цвет фона. |
| backgroundTransparency | number | 1 | — | — |  |  | Прозрачность фона, 0 — непрозрачный, 1 — невидимый. |
| clip | nil | — | — | — |  |  | Обрезать UI потомков по прямоугольнику этого контейнера. False позволяет потомкам выходить за границы; отсечения предков по-прежнему действуют. |
| clipMode | nil | — | — | — | Inherit, Ignore |  | Inherit сохраняет отсечения предков; Ignore сбрасывает их (всплывающее окно, которое может выйти из своих контейнеров), но никогда не покидает окно ScrollFrame. Узел всё равно может обрезать собственных потомков через clip. |
| layoutStatus | nil | — | — | — |  |  | Диагностика раскладки, только чтение. |
| layerGroup | string | 'Default' | — | — | Default, Player, SceneCamera |  | Именованная группа видимости, выбираемая из матрицы сцены. Прежняя внутренняя маска: camera.layers и маски теней проверяют общие биты. Не группа физических столкновений. Пример: 1, 2 или 3 (обе). |
| tileSet | string | '' | — | — |  |  | Lua-файл, возвращающий набор тайлов: изображение, сетку тайлов, твёрдые тайлы и террейны. |
| mapFile | string | '' | — | — |  |  | Lua-файл с сохранёнными ячейками (TileMap:toData). Загружается при изменении. |
| cellSize | table | {16, 16} | — | — |  |  | Размер одной ячейки на экране в UI-пикселях. |
| pixelate | boolean | true | — | — |  |  | Чёткие пиксели вместо сглаживания; подходит для пиксель-арта. |
| imageColor | nil | — | — | — |  |  | Оттенок, умножаемый на изображение. |
| imageTransparency | nil | — | — | — |  |  | Прозрачность изображения. |

## Собственные методы

- `buildColliders` — source/engine/ui/nodes/tileMap.lua:210
- `cellAt` — source/engine/ui/nodes/tileMap.lua:167
- `cellOrigin` — source/engine/ui/nodes/tileMap.lua:173
- `clear` — source/engine/ui/nodes/tileMap.lua:76
- `drawSelf` — source/engine/ui/nodes/tileMap.lua:300
- `eraseCell` — source/engine/ui/nodes/tileMap.lua:122
- `fill` — source/engine/ui/nodes/tileMap.lua:133
- `fillTerrain` — source/engine/ui/nodes/tileMap.lua:150
- `getCell` — source/engine/ui/nodes/tileMap.lua:127
- `getLayer` — source/engine/ui/nodes/tileMap.lua:50
- `getTileSet` — source/engine/ui/nodes/tileMap.lua:88
- `initialize` — source/engine/ui/nodes/tileMap.lua:37
- `isSolid` — source/engine/ui/nodes/tileMap.lua:178
- `layerNames` — source/engine/ui/nodes/tileMap.lua:62
- `loadData` — source/engine/ui/nodes/tileMap.lua:260
- `pointer` — source/engine/ui/nodes/tileMap.lua:292
- `setCell` — source/engine/ui/nodes/tileMap.lua:117
- `setLayerVisible` — source/engine/ui/nodes/tileMap.lua:71
- `setTerrain` — source/engine/ui/nodes/tileMap.lua:144
- `solidRects` — source/engine/ui/nodes/tileMap.lua:202
- `tileProperty` — source/engine/ui/nodes/tileMap.lua:193
- `toData` — source/engine/ui/nodes/tileMap.lua:239
<!-- generated:end -->
