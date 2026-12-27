# RemoteTransform3D

*Класс узла*

Каждый кадр копирует свою позу на другой узел по ссылке.

<!-- generated:begin -->
Цепочка базовых классов: Node3D → Node

## Свойства (13)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| enabled | boolean | true | — | — |  |  | Выкл.: цель сохраняет собственную позу. |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |
| position | userdata | Vector3(0, 0, 0) | — | — |  |  | Позиция в пространстве родителя (Y вверх). У UI-узлов см. позицию UDim2 раскладки. |
| rotation | userdata | Vector3(0, 0, 0) | — | — |  |  | Поворот в градусах. |
| scale | userdata | Vector3(1, 1, 1) | 1e-06 | — |  |  | Масштаб по каждой оси. |
| inheritScale | nil | — | — | — |  |  | Включить масштаб пространственного родителя в систему координат этого узла и локальный перенос. False отбрасывает масштаб родителя; потомки наследуют получившуюся систему по собственной настройке. У Attachment3D по умолчанию false. |
| source | nil | — | — | — |  |  | Node3D, чья поза копируется. Пусто: сам этот узел, так что узел может стоять под источником или где угодно. |
| target | nil | — | — | — |  |  | Node3D, получающий позу. Он остаётся на своём месте в иерархии; это не может быть этот узел или его предок. |
| useGlobal | boolean | true | — | — |  |  | Вкл.: копируется мировая поза (цель оказывается в том же месте мира). Выкл.: копируется локальная поза. |
| updatePosition | boolean | true | — | — |  |  | Копировать позицию в цель. |
| updateRotation | boolean | true | — | — |  |  | Копировать поворот в цель. |
| updateScale | boolean | true | — | — |  |  | Копировать масштаб в цель. Масштаб Body3D нельзя менять после создания. |

## Собственные методы

- `apply` — source/engine/nodes/spatial/remoteTransform3D.lua:84
- `initialize` — source/engine/nodes/spatial/remoteTransform3D.lua:35
- `mount` — source/engine/nodes/spatial/remoteTransform3D.lua:43
- `update` — source/engine/nodes/spatial/remoteTransform3D.lua:105
<!-- generated:end -->
