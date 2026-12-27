# ScrollFrame

*Класс узла*

Прокручиваемый контейнер с холстом, полосами прокрутки, инерцией и перетяжкой. Касание всегда прокручивает; мышь — только при `dragWithMouse`.

```lua
-- fragment
local list = ui:create('ScrollFrame', { size = { 0, 300, 0, 200 } }, ui.content)
```

<!-- generated:begin -->
Цепочка базовых классов: Frame → UINode → Node

## Свойства (42)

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
| clip | boolean | true | — | — |  |  | Обрезать UI потомков по прямоугольнику этого контейнера. False позволяет потомкам выходить за границы; отсечения предков по-прежнему действуют. |
| clipMode | nil | — | — | — | Inherit, Ignore |  | Inherit сохраняет отсечения предков; Ignore сбрасывает их (всплывающее окно, которое может выйти из своих контейнеров), но никогда не покидает окно ScrollFrame. Узел всё равно может обрезать собственных потомков через clip. |
| capture | nil | — | — | — |  |  | Принимать ввод указателя над этим прямоугольником даже без обработчиков щелчков, чтобы ничего под ним его не получило. |
| scrollingDirection | string | 'Y' | — | — | X, Y, XY |  | Допустимые оси прокрутки: X, Y или XY. Смена направления сбрасывает отключённую ось. |
| scrollingEnabled | boolean | true | — | — |  |  | Разрешить прокрутку колесом и указателем и показывать полосы. Программный canvasPosition остаётся доступным. |
| canvasSize | userdata | {0, 0, 0, 0} | — | — |  |  | Размеры канваса UDim2 относительно фрейма плюс логические пиксели. AutomaticCanvasSize может расширить заданный минимум. |
| canvasPosition | userdata | Vector2(0, 0) | — | — |  |  | Смещение прокрутки в логических пикселях, ограниченное рассчитанным канвасом и окном. |
| automaticCanvasSize | string | 'None' | — | — | None, X, Y, XY |  | Расширять заданный минимум канваса до границ видимых потомков по осям None, X, Y или XY. |
| absoluteCanvasSize | userdata | Vector2(0, 0) | — | — |  |  | Рассчитанный размер канваса в логических пикселях, включая автоматические границы содержимого. |
| absoluteWindowSize | userdata | Vector2(0, 0) | — | — |  |  | Рассчитанные размеры окна после отступов полос прокрутки, в логических пикселях. |
| contentPadding | number | 0 | 0 | — |  |  | Отступы вокруг содержимого прокрутки. |
| scrollX | number | 0 | — | — |  |  | Горизонтальное смещение прокрутки в пикселях. |
| scrollY | number | 0 | 0 | — |  |  | Вертикальное смещение прокрутки в пикселях. |
| dragWithMouse | boolean | false | — | — |  |  | Прокрутка свайпом мышью (зажать и тянуть содержимое). Касание всегда свайпает; мышь — только когда это включено. Бегунок полосы и колесо работают в любом случае. |
| inertia | number | 0.6 | 0 | 1 |  |  | Как долго содержимое продолжает скользить после свайпа. 0 останавливает сразу, 1 скользит долго. |
| overscroll | number | 0.25 | 0 | 1 |  |  | Резиновое растяжение за концами как доля размера окна. 0 — жёсткий упор, 0.25 — как список в телефоне. |
| bounceSpeed | number | 14 | 1 | 40 |  | function | Как быстро растяжение возвращается после отпускания (в секунду). |
| horizontalScrollBarInset | string | 'None' | — | — | None, Always, ScrollBar |  | Резервировать вертикальное место окна под горизонтальную полосу: None, Always или ScrollBar (только когда видна). |
| verticalScrollBarInset | string | 'None' | — | — | None, Always, ScrollBar |  | Резервировать горизонтальное место окна под вертикальную полосу: None, Always или ScrollBar (только когда видна). |
| scrollBarThickness | number | 3 | 0 | 64 |  |  | Толщина полос прокрутки в пикселях. |
| scrollBarImageColor3 | table | {0.45, 0.7, 0.9} | — | — |  |  | Цвет полос прокрутки. |
| scrollBarImageTransparency | number | 0.35 | 0 | 1 |  |  | Прозрачность полос прокрутки. |
| verticalScrollBarPosition | string | 'Right' | — | — | Left, Right |  | Сторона вертикальной полосы прокрутки: Left или Right. |
| topImage | string | '' | — | — |  |  | Изображение, рисуемое на верхнем конце полосы прокрутки. |
| midImage | string | '' | — | — |  |  | Изображение, рисуемое вдоль середины полосы прокрутки. |
| bottomImage | string | '' | — | — |  |  | Изображение, рисуемое на нижнем конце полосы прокрутки. |

## Собственные методы

- `dragBy` — source/engine/ui/nodes/scrollFrame.lua:183
- `drawScrollBar` — source/engine/ui/nodes/scrollFrame.lua:104
- `drawSelf` — source/engine/ui/nodes/scrollFrame.lua:126
- `getChildOffset` — source/engine/ui/nodes/scrollFrame.lua:138
- `getChildOffsetX` — source/engine/ui/nodes/scrollFrame.lua:132
- `hasMotion` — source/engine/ui/nodes/scrollFrame.lua:173
- `initialize` — source/engine/ui/nodes/scrollFrame.lua:44
- `pointer` — source/engine/ui/nodes/scrollFrame.lua:252
- `scrollBarAt` — source/engine/ui/nodes/scrollFrame.lua:246
- `stepMotion` — source/engine/ui/nodes/scrollFrame.lua:196
- `stopMotion` — source/engine/ui/nodes/scrollFrame.lua:178
<!-- generated:end -->
