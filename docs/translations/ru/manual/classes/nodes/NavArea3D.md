# NavArea3D

*Класс узла*

Область навигационной карты с другой стоимостью или флагом.

<!-- generated:begin -->
Цепочка базовых классов: Node3D → Node

## Свойства (11)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| enabled | boolean | true | — | — |  |  | Выкл.: узел пропускается покадровым обновлением (update, update3D, update2D). Его дети от этого не отключаются. |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |
| position | userdata | Vector3(0, 0, 0) | — | — |  |  | Позиция в пространстве родителя (Y вверх). У UI-узлов см. позицию UDim2 раскладки. |
| rotation | userdata | Vector3(0, 0, 0) | — | — |  |  | Поворот в градусах. |
| scale | userdata | Vector3(1, 1, 1) | 1e-06 | — |  |  | Масштаб по каждой оси. |
| inheritScale | nil | — | — | — |  |  | Включить масштаб пространственного родителя в систему координат этого узла и локальный перенос. False отбрасывает масштаб родителя; потомки наследуют получившуюся систему по собственной настройке. У Attachment3D по умолчанию false. |
| active | boolean | true | — | — |  |  | Включить и выключить область, не удаляя узел. |
| area | string | 'water' | — | — |  |  | Имя области. Агенты оценивают её через areaCosts; незаданные области стоят 1. |
| navMap | nil | — | — | — |  |  | NavMap3D, которой принадлежит область. Пусто — каждая NavMap3D мира. |
| size | userdata | Vector3(1, 1, 1) | — | — |  |  | Ширина, высота и глубина (X, Y, Z) бокса с центром в узле. |

## Собственные методы

- `initialize` — source/engine/nodes/core/specialNode.lua:80
- `scriptUpdate` — source/plugins/world/pathfinding/nodes/navArea3D.lua:55
- `update` — source/plugins/world/pathfinding/nodes/navArea3D.lua:55
<!-- generated:end -->
