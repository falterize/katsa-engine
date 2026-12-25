# Node2D

*Класс узла*

Пространственная группа для 2D: позиция, поворот и масштаб (Y вверх, градусы против часовой стрелки), наследуемые детьми. Это не папка.

<!-- generated:begin -->
Цепочка базовых классов: Node

## Свойства (9)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| visible | boolean | true | — | — |  |  | Скрыть этот узел и потомков; скрытые ветви не получают ввод и не участвуют в автоматической длине прокрутки. |
| enabled | boolean | true | — | — |  |  | Выкл.: узел пропускается покадровым обновлением (update, update3D, update2D). Его дети от этого не отключаются. |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |
| position | userdata | Vector2(0, 0) | — | — |  |  | Позиция в пространстве родителя (Y вверх). У UI-узлов см. позицию UDim2 раскладки. |
| rotation | number | 0 | — | — |  |  | Поворот в градусах. |
| scale | userdata | Vector2(1, 1) | — | — |  |  | Масштаб по каждой оси. |
| size | userdata | Vector2(32, 32) | — | — |  |  | Размер узла. UI-узлы используют UDim2 (масштаб и пиксели). |
| transparency | number | 0 | 0 | 1 |  |  | 0 — непрозрачно, 1 — невидимо. |

## Собственные методы

- `getRenderWorldPose` — source/engine/nodes/spatial/node2D.lua:83
- `getWorldPose` — source/engine/nodes/spatial/node2D.lua:75
- `getWorldTransform` — source/engine/nodes/spatial/node2D.lua:44
- `initialize` — source/engine/nodes/spatial/node2D.lua:13
- `isVisible` — source/engine/nodes/spatial/node2D.lua:142
- `mount` — source/engine/nodes/spatial/node2D.lua:30
- `pointToLocalSpace` — source/engine/nodes/spatial/node2D.lua:114
- `pointToWorldSpace` — source/engine/nodes/spatial/node2D.lua:106
- `setWorldPose` — source/engine/nodes/spatial/node2D.lua:90
- `vectorToLocalSpace` — source/engine/nodes/spatial/node2D.lua:131
- `vectorToWorldSpace` — source/engine/nodes/spatial/node2D.lua:123
<!-- generated:end -->
