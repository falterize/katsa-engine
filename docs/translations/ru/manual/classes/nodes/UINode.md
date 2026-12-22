# UINode

*Класс узла*

Основа каждого узла интерфейса: раскладка (`position`, `size`, `anchorPoint`), фон, обрезка, группы слоёв и события указателя.

<!-- generated:begin -->
Цепочка базовых классов: Node

## Свойства (18)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| visible | nil | — | — | — |  |  | Скрыть этот узел и потомков; скрытые ветви не получают ввод и не участвуют в автоматической длине прокрутки. |
| enabled | boolean | true | — | — |  |  | Приостановить ввод и время материала в этой ветке интерфейса; модификаторы перестают применяться. BillboardUI сохраняет последний холст. Видимое содержимое остаётся на экране. |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |
| interactable | nil | — | — | — |  |  | Разрешить ввод мышью/касанием в этой ветви. False отменяет захваты, не останавливая обновления визуальных материалов и работу модификаторов. |
| position | userdata | {0, 0, 0, 0} | — | — |  |  | Позиция в пространстве родителя (Y вверх). У UI-узлов см. позицию UDim2 раскладки. |
| size | userdata | {0, 0, 0, 0} | — | — |  |  | Размер узла. UI-узлы используют UDim2 (масштаб и пиксели). |
| anchorPoint | userdata | Vector2(0, 0) | — | — |  |  | Точка узла в долях 0..1 его собственного размера, к которой относится `position`. |
| relativeTo | nil | — | — | — | XY, XX, YY |  | Пространство раскладки, в котором измеряются позиция и размер. |
| positionRelativeTo | nil | — | — | — | XY, XX, YY |  | Переопределяет пространство раскладки `position`. |
| sizeRelativeTo | nil | — | — | — | XY, XX, YY |  | Переопределяет пространство раскладки `size`. |
| zIndex | number | 0 | — | — |  |  | Порядок отрисовки среди соседей; больший рисуется сверху. |
| backgroundColor | nil | — | — | — |  |  | Цвет фона. |
| backgroundTransparency | nil | — | — | — |  |  | Прозрачность фона, 0 — непрозрачный, 1 — невидимый. |
| clip | nil | — | — | — |  |  | Обрезать UI потомков по прямоугольнику этого контейнера. False позволяет потомкам выходить за границы; отсечения предков по-прежнему действуют. |
| clipMode | nil | — | — | — | Inherit, Ignore |  | Inherit сохраняет отсечения предков; Ignore сбрасывает их (всплывающее окно, которое может выйти из своих контейнеров), но никогда не покидает окно ScrollFrame. Узел всё равно может обрезать собственных потомков через clip. |
| layoutStatus | nil | — | — | — |  |  | Диагностика раскладки, только чтение. |
| layerGroup | string | 'Default' | — | — | Default, Player, SceneCamera |  | Именованная группа видимости, выбираемая из матрицы сцены. Прежняя внутренняя маска: camera.layers и маски теней проверяют общие биты. Не группа физических столкновений. Пример: 1, 2 или 3 (обе). |

## Собственные методы

- `drawSelf` — source/engine/ui/nodes/uiNode.lua:33
- `getAbsolutePosition` — source/engine/ui/nodes/uiNode.lua:52
- `getAbsoluteSize` — source/engine/ui/nodes/uiNode.lua:42
- `getChildOffset` — source/engine/ui/nodes/uiNode.lua:112
- `getChildOffsetX` — source/engine/ui/nodes/uiNode.lua:106
- `getPixelPosition` — source/engine/ui/nodes/uiNode.lua:68
- `getPixelSize` — source/engine/ui/nodes/uiNode.lua:61
- `getScreenCenter` — source/engine/ui/nodes/uiNode.lua:78
- `initialize` — source/engine/ui/nodes/uiNode.lua:20
- `mount` — source/engine/ui/nodes/uiNode.lua:28
- `pointer` — source/engine/ui/nodes/uiNode.lua:37
- `pointerDown` — source/engine/ui/nodes/uiNode.lua:88
- `pointerUp` — source/engine/ui/nodes/uiNode.lua:94
- `tap` — source/engine/ui/nodes/uiNode.lua:100
<!-- generated:end -->
