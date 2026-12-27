# Collider3D

*Класс узла*

Форма 3D-тела: ящик, сфера, капсула, цилиндр, конус, меш или модель, с настройками триггера и группы столкновений.

<!-- generated:begin -->
Цепочка базовых классов: Node

## Свойства (13)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| visible | nil | — | — | — |  |  | Скрыть этот узел и потомков; скрытые ветви не получают ввод и не участвуют в автоматической длине прокрутки. |
| enabled | boolean | true | — | — |  |  | Выкл.: тело игнорирует этот коллайдер (ни столкновений, ни запросов, ни триггера). |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |
| shape | string | 'Box' | — | — | Box, Sphere, Capsule, Cylinder, Cone, Geometry, Points |  | Форма коллайдера или эмиттера. |
| size | table | {1, 1, 1} | — | — |  |  | Размер в мировых единицах, как у Mesh3D. Box: длины рёбер. Sphere: диаметр (берётся наибольшее из X, Y, Z). Cylinder и Cone: диаметр (большее из X и Z) и высота Y. Capsule: диаметр (большее из X и Z) и полная высота Y. Источники геометрии используют его как локальный масштаб. |
| position | table | {0, 0, 0} | — | — |  |  | Позиция в пространстве родителя (Y вверх). У UI-узлов см. позицию UDim2 раскладки. |
| rotation | table | {0, 0, 0} | — | — |  |  | Поворот в градусах. |
| canCollide | boolean | true | — | — |  |  | Участвует ли тело в столкновениях. |
| canQuery | boolean | true | — | — |  |  | Могут ли лучи и запросы пересечений попадать в него. |
| isTrigger | boolean | false | — | — |  |  | Сообщает о перекрытиях, но не сталкивается. |
| collisionGroup | string | 'Default' | — | — | Default |  | Имя группы столкновений; группы решают, какие тела сталкиваются. |
| status | string | 'Ready' | — | — |  |  | Текст только для чтения, описывающий текущее состояние узла (например, почему он не работает). |

## Собственные методы

- `decompositionKey` — source/engine/nodes/physics/3d/collider3D.lua:149
- `descriptor` — source/engine/nodes/physics/3d/collider3D.lua:155
- `getPointsFromMesh` — source/engine/nodes/physics/3d/collider3D.lua:248
- `initialize` — source/engine/nodes/physics/3d/collider3D.lua:92
- `mount` — source/engine/nodes/physics/3d/collider3D.lua:113
- `setPoints` — source/engine/nodes/physics/3d/collider3D.lua:259
- `setPointsFromMesh` — source/engine/nodes/physics/3d/collider3D.lua:274
- `update` — source/engine/nodes/physics/3d/collider3D.lua:146
- `warnSize` — source/engine/nodes/physics/3d/collider3D.lua:134
<!-- generated:end -->
