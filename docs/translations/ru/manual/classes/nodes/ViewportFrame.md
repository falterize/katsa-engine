# ViewportFrame

*Класс узла*

Рамка, показывающая отдельный 3D-мир, отрисованный в текстуру.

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
| clip | boolean | true | — | — |  |  | Обрезать UI потомков по прямоугольнику этого контейнера. False позволяет потомкам выходить за границы; отсечения предков по-прежнему действуют. |
| clipMode | nil | — | — | — | Inherit, Ignore |  | Inherit сохраняет отсечения предков; Ignore сбрасывает их (всплывающее окно, которое может выйти из своих контейнеров), но никогда не покидает окно ScrollFrame. Узел всё равно может обрезать собственных потомков через clip. |
| layoutStatus | nil | — | — | — |  |  | Диагностика раскладки, только чтение. |
| layerGroup | string | 'Default' | — | — | Default, Player, SceneCamera |  | Именованная группа видимости, выбираемая из матрицы сцены. Прежняя внутренняя маска: camera.layers и маски теней проверяют общие биты. Не группа физических столкновений. Пример: 1, 2 или 3 (обе). |
| canvasSize | userdata | {1, 0, 1, 0} | — | — |  |  | UDim2 относительно рассчитанного Size. Экранная база использует логические пиксели; база World3D — мировые размеры, умноженные на canvasPixelsPerUnit. Ограничения GPU могут пропорционально уменьшить канвас. |
| autoUpdate | boolean | true | — | — |  |  | Перерисовывать viewport каждый кадр. |
| contentAspect | string | 'Ignore' | — | — | Ignore, Keep, KeepWidth, KeepHeight, Expand |  | Что происходит, когда форма области отличается от базового размера: Ignore искажает, Keep добавляет полосы, KeepWidth/KeepHeight сохраняют одну сторону и показывают больше другой, Expand растёт в обе. |
| contentFactor | number | 1 | 0.1 | 16 |  |  | Приближает содержимое: оно видит размер, делённый на это значение. |
| contentScaleMode | string | 'Fractional' | — | — | Fractional, Integer |  | Integer округляет масштаб вниз, чтобы каждый пиксель был одного размера. |
| pixelate | nil | — | — | — |  |  | Рисовать с выборкой по ближайшему соседу вместо сглаживания. |

## Собственные методы

- `drawSelf` — source/engine/ui/nodes/viewportFrame.lua:60
- `getTexture` — source/engine/ui/nodes/viewportFrame.lua:47
- `getWorld` — source/engine/ui/nodes/viewportFrame.lua:37
- `initialize` — source/engine/ui/nodes/viewportFrame.lua:27
- `pointer` — source/engine/ui/nodes/viewportFrame.lua:163
- `updateContents` — source/engine/ui/nodes/viewportFrame.lua:52
<!-- generated:end -->
