# Button3D

*Класс узла*

Делает 3D-объект нажимаемым лучом указателя, с радиусом и приоритетом.

<!-- generated:begin -->
Цепочка базовых классов: Node

## Свойства (9)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| visible | nil | — | — | — |  |  | Скрыть этот узел и потомков; скрытые ветви не получают ввод и не участвуют в автоматической длине прокрутки. |
| enabled | boolean | true | — | — |  |  | Off: the button ignores pointer input. |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |
| adornee | nil | — | — | — |  |  | Независимая пространственная опора в этом World3D. Узлом по-прежнему владеет Parent. Удалённая опора скрывает его, пока не выбрана новая ссылка или явное None. |
| includeDescendants | boolean | true | — | — |  |  | Кликабельна вся модель под целью, а не только сам узел-цель. |
| radius | number | 32 | 0 | — |  |  | Наибольшее расстояние в мировых единицах от источника взаимодействия до начала координат цели, при котором клик засчитывается. |
| priority | number | 0 | — | — |  |  | Ранг, когда узлы соревнуются за одну роль (главное солнце среди направленных источников, детекторы, отвечающие на один клик): выше — первым, при равных используется обычный порядок. |
| positionSource | nil | — | — | — |  |  | Источник позиции игрока для проверки Radius, а не кликнутая цель. None использует World3D.interactionSource. Цель — родительский Mesh3D; расстояние меряется до его начала координат. Запасного варианта с камерой нет. |

## Собственные методы

- `canActivate` — source/engine/nodes/interactions/button3D.lua:66
- `contains` — source/engine/nodes/interactions/button3D.lua:100
- `getTarget` — source/engine/nodes/interactions/button3D.lua:57
- `initialize` — source/engine/nodes/interactions/button3D.lua:20
- `mount` — source/engine/nodes/interactions/button3D.lua:30
- `pointerCancel` — source/engine/components/interaction/pointerVerbs.lua:42
- `pointerDown` — source/engine/components/interaction/pointerVerbs.lua:16
- `pointerUp` — source/engine/components/interaction/pointerVerbs.lua:29
- `setAdornee` — source/engine/nodes/interactions/button3D.lua:49
- `tap` — source/engine/components/interaction/pointerVerbs.lua:53
<!-- generated:end -->
