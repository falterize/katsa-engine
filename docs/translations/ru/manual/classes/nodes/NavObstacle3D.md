# NavObstacle3D

*Класс узла*

Движущееся препятствие, закрывающее ячейки навигационной карты.

<!-- generated:begin -->
Цепочка базовых классов: Node3D → Node

## Свойства (12)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| enabled | boolean | true | — | — |  |  | Выкл.: узел пропускается покадровым обновлением (update, update3D, update2D). Его дети от этого не отключаются. |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |
| position | userdata | Vector3(0, 0, 0) | — | — |  |  | Позиция в пространстве родителя (Y вверх). У UI-узлов см. позицию UDim2 раскладки. |
| rotation | userdata | Vector3(0, 0, 0) | — | — |  |  | Поворот в градусах. |
| scale | userdata | Vector3(1, 1, 1) | 1e-06 | — |  |  | Масштаб по каждой оси. |
| inheritScale | nil | — | — | — |  |  | Включить масштаб пространственного родителя в систему координат этого узла и локальный перенос. False отбрасывает масштаб родителя; потомки наследуют получившуюся систему по собственной настройке. У Attachment3D по умолчанию false. |
| blocking | boolean | true | — | — |  |  | Включить и выключить препятствие, не удаляя узел. |
| height | number | 0 | 0 | — |  |  | Блокировать только этажи, поверхность которых в пределах этой высоты от узла (0 — каждый этаж). |
| navMap | nil | — | — | — |  |  | NavMap3D для блокировки. Пусто — первая запечённая NavMap3D мира. |
| radius | number | 1 | 0.05 | — |  | shape = 'Circle' | Радиус круга. |
| shape | string | 'Circle' | — | — | Circle, Box |  | Площадь основания на земле. |

## Собственные методы

- `initialize` — source/engine/nodes/core/specialNode.lua:80
- `scriptUpdate` — source/plugins/world/pathfinding/nodes/navObstacle3D.lua:92
- `update` — source/plugins/world/pathfinding/nodes/navObstacle3D.lua:92
<!-- generated:end -->
