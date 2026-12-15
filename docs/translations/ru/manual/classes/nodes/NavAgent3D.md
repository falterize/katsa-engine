# NavAgent3D

*Класс узла*

Планирует маршруты по `NavMap3D` и советует следующую позицию. Сам ничего не двигает. Требует плагин `pathfinding`.

<!-- generated:begin -->
Цепочка базовых классов: Node

## Свойства (19)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| enabled | boolean | true | — | — |  |  | Выкл.: узел пропускается покадровым обновлением (update, update3D, update2D). Его дети от этого не отключаются. |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |
| action | string | '' | — | — |  |  | Действие впереди на маршруте (прыжок, подъём ...), иначе пусто. |
| actionCosts | string | '' | — | — |  |  | Стоимость действий связей, например 'jump = 3, climb = off'. По умолчанию: jump 2, остальные 1; 'off' запрещает. |
| areaCosts | string | '' | — | — |  |  | Стоимость ходьбы по областям, например 'water = 50, mud = 3'. Пусто — каждая область стоит 1; 'off' запрещает. |
| avoidance | boolean | true | — | — |  |  | Обходить других агентов той же карты. |
| feetOffset | number | 0 | — | — |  |  | Насколько ниже родительского узла стоит агент (половина высоты тела для тела по центру). |
| fitProblem | string | '' | — | — |  |  | Что изменить, когда агент не проходит. |
| fits | boolean | true | — | — |  |  | False, когда запечённая сетка слишком тесна для radius / height. |
| height | number | 1.5 | 0.1 | — |  |  | Высота тела, сверяется с agentHeight у NavMap3D. |
| navMap | nil | — | — | — |  |  | NavMap3D, по которой идти. Пусто — первая запечённая NavMap3D мира. |
| pathDesiredDistance | number | 0.5 | 0.05 | — |  |  | Угол маршрута считается достигнутым на таком расстоянии. |
| pathMaxDistance | number | 3 | 0.1 | — |  |  | Дальше всего, на сколько тело может отойти от маршрута, прежде чем будет построен новый. |
| radius | number | 0.5 | 0.05 | — |  |  | Радиус тела: место, занимаемое при обходе других, сверяется с запечённым зазором. |
| speed | number | 4 | 0 | — |  |  | Наибольшая скорость ходьбы, с которой планирует обход, единиц в секунду. |
| state | string | 'idle' | — | — |  |  | idle, moving, arrived или failed. |
| targetDesiredDistance | number | 0.3 | 0 | — |  |  | Цель считается достигнутой на таком расстоянии. |
| targetNode | nil | — | — | — |  |  | Узел, к которому идти. Маршрут обновляется, когда он движется. |

## Собственные методы

- `clearTarget` — source/plugins/world/pathfinding/nodes/navAgent3D.lua:219
- `getActionTarget` — source/plugins/world/pathfinding/nodes/navAgent3D.lua:262
- `getDistanceToTarget` — source/plugins/world/pathfinding/nodes/navAgent3D.lua:305
- `getNextAction` — source/plugins/world/pathfinding/nodes/navAgent3D.lua:251
- `getNextLink` — source/plugins/world/pathfinding/nodes/navAgent3D.lua:257
- `getNextPathPosition` — source/plugins/world/pathfinding/nodes/navAgent3D.lua:242
- `getPath` — source/plugins/world/pathfinding/nodes/navAgent3D.lua:270
- `getVelocity` — source/plugins/world/pathfinding/nodes/navAgent3D.lua:288
- `getWorldPosition` — source/plugins/world/pathfinding/nodes/navAgent3D.lua:147
- `initialize` — source/engine/nodes/core/specialNode.lua:50
- `isMoving` — source/plugins/world/pathfinding/nodes/navAgent3D.lua:301
- `isNavigationFinished` — source/plugins/world/pathfinding/nodes/navAgent3D.lua:293
- `isTargetReached` — source/plugins/world/pathfinding/nodes/navAgent3D.lua:297
- `scriptUpdate` — source/plugins/world/pathfinding/nodes/navAgent3D.lua:334
- `setActionCost` — source/plugins/world/pathfinding/nodes/navAgent3D.lua:234
- `setAreaCost` — source/plugins/world/pathfinding/nodes/navAgent3D.lua:227
- `setPosition` — source/plugins/world/pathfinding/nodes/navAgent3D.lua:160
- `setTarget` — source/plugins/world/pathfinding/nodes/navAgent3D.lua:212
- `update` — source/plugins/world/pathfinding/nodes/navAgent3D.lua:334
<!-- generated:end -->
