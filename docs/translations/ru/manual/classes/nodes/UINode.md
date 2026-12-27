# UINode

*Класс узла*

Основа каждого узла интерфейса: раскладка (`position`, `size`, `anchorPoint`), фон, обрезка, группы слоёв и события указателя.

<!-- generated:begin -->
Цепочка базовых классов: Node

## Свойства (13)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| visible | nil | — | — | — |  |  | Скрыть этот узел и потомков; скрытые ветви не получают ввод и не участвуют в автоматической длине прокрутки. |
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

## Собственные методы

- `drawSelf` — source/engine/ui/nodes/uiNode.lua:48
- `getAbsolutePosition` — source/engine/ui/nodes/uiNode.lua:67
- `getAbsoluteSize` — source/engine/ui/nodes/uiNode.lua:57
- `getChildOffset` — source/engine/ui/nodes/uiNode.lua:127
- `getChildOffsetX` — source/engine/ui/nodes/uiNode.lua:121
- `getPixelPosition` — source/engine/ui/nodes/uiNode.lua:83
- `getPixelSize` — source/engine/ui/nodes/uiNode.lua:76
- `getScreenCenter` — source/engine/ui/nodes/uiNode.lua:93
- `initialize` — source/engine/ui/nodes/uiNode.lua:33
- `mount` — source/engine/ui/nodes/uiNode.lua:43
- `pointer` — source/engine/ui/nodes/uiNode.lua:52
- `pointerDown` — source/engine/ui/nodes/uiNode.lua:103
- `pointerUp` — source/engine/ui/nodes/uiNode.lua:109
- `tap` — source/engine/ui/nodes/uiNode.lua:115
<!-- generated:end -->
