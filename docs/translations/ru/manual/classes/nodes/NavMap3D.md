# NavMap3D

*Класс узла*

Навигационная карта, запечённая из физического мира: запекание, поиск путей, препятствия.

```lua
-- fragment
-- needs plugins = { pathfinding = true }
local map = world:create('NavMap3D', { areaSize = { 60, 60 }, cellSize = 1 })
map:bake()
local path = map:findPath({ 0, 0, 0 }, { 10, 0, 5 })
```

<!-- generated:begin -->
Цепочка базовых классов: Node3D → Node

## Свойства (15)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| enabled | boolean | true | — | — |  |  | Выкл.: узел пропускается покадровым обновлением (update, update3D, update2D). Его дети от этого не отключаются. |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |
| position | userdata | Vector3(0, 0, 0) | — | — |  |  | Позиция в пространстве родителя (Y вверх). У UI-узлов см. позицию UDim2 раскладки. |
| agentHeight | number | 1.5 | 0 | — |  |  | Свободная высота, нужная ячейке над её поверхностью. |
| agentRadius | number | 1.5 | 0 | — |  |  | Заблокированные ячейки разрастаются на целое число ячеек этого радиуса (radius / cellSize, с округлением вниз), чтобы маршруты держались вдали от стен. |
| areaSize | table | {100, 100} | — | — |  |  | Ширина и глубина (X, Z) запекаемой области с центром в узле. |
| castBottom | number | -50 | — | — |  |  | Высота под узлом, на которой запекающие лучи останавливаются. |
| castTop | number | 50 | — | — |  |  | Высота над узлом, с которой запекающие лучи начинаются. |
| cellSize | number | 2 | 0.05 | — |  |  | Ребро одной навигационной ячейки в мировых единицах. Меньше — точнее и дольше запекать. |
| floors | number | 1 | 1 | — |  |  | Число этажей (парковка, мост). Коллайдер принадлежит этажу через настройку navFloor. |
| maxSlope | number | 35 | 0 | 89 |  |  | Самая крутая проходимая поверхность, в градусах. |
| maxStep | number | 0.6 | 0 | — |  |  | Наибольший скачок высоты между соседними ячейками, после которого ребро считается обрывом; также соединяет этажи. |
| meshFlatness | number | 0.3 | 0 | — |  |  | Наибольшая разница высот внутри одного полигона NavMesh. Меньшие значения точнее следуют склонам, но дают больше полигонов. |
| meshTile | number | 16 | 4 | 64 |  |  | Ячеек на сторону одного тайла NavMesh. Препятствия перестраивают тайлы целиком, поэтому меньшие тайлы обновляются быстрее, но дают больше полигонов. |

## Собственные методы

- `addLink` — source/plugins/world/pathfinding/nodes/navMap3D.lua:373
- `addObstacle` — source/plugins/world/pathfinding/nodes/navMap3D.lua:438
- `applyAreas` — source/plugins/world/pathfinding/nodes/navMap3D.lua:337
- `bake` — source/plugins/world/pathfinding/nodes/navMap3D.lua:194
- `findPath` — source/plugins/world/pathfinding/nodes/navMap3D.lua:407
- `findSmoothPath` — source/plugins/world/pathfinding/nodes/navMap3D.lua:425
- `getClearance` — source/plugins/world/pathfinding/nodes/navMap3D.lua:115
- `getCrowd` — source/plugins/world/pathfinding/nodes/navMap3D.lua:454
- `getMap` — source/plugins/world/pathfinding/nodes/navMap3D.lua:103
- `getMesh` — source/plugins/world/pathfinding/nodes/navMap3D.lua:418
- `initialize` — source/engine/nodes/core/specialNode.lua:56
- `isBaked` — source/plugins/world/pathfinding/nodes/navMap3D.lua:108
- `levelAt` — source/plugins/world/pathfinding/nodes/navMap3D.lua:469
- `moveObstacle` — source/plugins/world/pathfinding/nodes/navMap3D.lua:444
- `removeLink` — source/plugins/world/pathfinding/nodes/navMap3D.lua:395
- `removeObstacle` — source/plugins/world/pathfinding/nodes/navMap3D.lua:449
- `scriptUpdate` — source/plugins/world/pathfinding/nodes/navMap3D.lua:461
- `setLinkEnabled` — source/plugins/world/pathfinding/nodes/navMap3D.lua:400
- `update` — source/plugins/world/pathfinding/nodes/navMap3D.lua:461
<!-- generated:end -->
