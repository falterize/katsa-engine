# NavLink3D

*Класс узла*

Особая связь навигационной карты, например прыжок или лестница.

<!-- generated:begin -->
Цепочка базовых классов: Node3D → Node

## Свойства (13)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| enabled | boolean | true | — | — |  |  | Выкл.: узел пропускается покадровым обновлением (update, update3D, update2D). Его дети от этого не отключаются. |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |
| position | userdata | Vector3(0, 0, 0) | — | — |  |  | Позиция в пространстве родителя (Y вверх). У UI-узлов см. позицию UDim2 раскладки. |
| action | string | 'jump' | — | — |  |  | Имя действия, пересекающего связь. Агенты оценивают его через actionCosts. |
| active | boolean | true | — | — |  |  | Включить и выключить связь (дверь, мост). Маршруты обновляются. |
| arcHeight | number | 1 | 0 | — |  |  | Высота дуги, которую рисует скрипт прыжка (плагин только хранит её). |
| bidirectional | boolean | true | — | — |  |  | Агенты могут пересекать в обе стороны. Выкл.: только от этого узла к дальнему концу. |
| duration | number | 0 | 0 | — |  |  | Секунды, которые должно занять действие, для скриптов, которые это учитывают (0 — на их усмотрение). |
| endNode | nil | — | — | — |  |  | Узел на дальнем конце. Пусто — позиция узла плюс endOffset. |
| endOffset | table | {0, 0, 4} | — | — |  |  | Дальний конец относительно этого узла (мировые оси), используется, когда endNode пуст. |
| navMap | nil | — | — | — |  |  | NavMap3D, к которой присоединиться. Пусто — первая запечённая NavMap3D мира. |
| state | string | 'unlinked' | — | — |  |  | linked, как только NavMap3D приняла связь. |

## Собственные методы

- `getLink` — source/plugins/world/pathfinding/nodes/navLink3D.lua:108
- `initialize` — source/engine/nodes/core/specialNode.lua:56
- `scriptUpdate` — source/plugins/world/pathfinding/nodes/navLink3D.lua:113
- `update` — source/plugins/world/pathfinding/nodes/navLink3D.lua:113
<!-- generated:end -->
