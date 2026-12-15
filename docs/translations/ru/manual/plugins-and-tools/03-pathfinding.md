# Поиск пути

Поиск маршрутов по сеткам, графам и физическому миру.

**Вы узнаете**

- про сетки и графы,
- про `NavMap3D`, запекаемый из физического мира,
- про агентов, препятствия и отладочный вид.

## Сетки и графы

Включите плагин (`plugins = { pathfinding = true }`) или загрузите из кода:

```lua
-- fragment
local pathfinding = require('source.engine.plugins').require('pathfinding')

-- сетка (2D или 3D сверху): ячейки с 1, пути проходят через центры ячеек
local grid = pathfinding.Grid.new(64, 64, { cellSize = 32, origin = { 0, 0 } })
grid:fill(10, 1, 10, 40, true)                   -- закрыть прямоугольник
grid:setWeight(5, 5, 3)                          -- медленная местность (1 и больше)
grid:bake(function(x, y) return solidAt(x, y) end)
local path = grid:findPath(x, y, targetX, targetY, { smooth = true, limit = 5000 })

-- управление: вызывайте каждый кадр; radius — насколько близко считается достигнутым
local dx, dy = path:direction(agent.x, agent.y, nil, 8)

-- граф путевых точек (3D-уровни, дороги)
local graph = pathfinding.Graph.new()
graph:addNode('a', 0, 0, 0); graph:addNode('b', 10, 0, 0)
graph:connect('a', 'b')
local route = graph:findPathBetween(x, y, z, tx, ty, tz)
```

Неудачный поиск возвращает `nil, reason` (`'no path'`, `'search limit reached'`, `'start or goal is blocked'`). Диагональные ходы разрешены и не могут срезать углы (`cornerCutting = true` разрешает). `limit` ограничивает число раскрытых узлов. Маршруты оптимальны. Для многоэтажности есть `Layered`: сетки, соединённые порталами (пандусами).

## NavMap3D

`NavMap3D` запекает слоистую карту из физического мира, поэтому навигация видит то, с чем сталкиваются тела:

```lua
-- fragment
local map = world:create('NavMap3D', {
    position = { 0, 0, 0 },          -- центр области
    areaSize = { 120, 120 },         -- ширина (X) и глубина (Z)
    cellSize = 2,
    floors = 2,                      -- этажи; коллайдеры выбирают свой через Body3D.navFloor
    agentRadius = 1.5, agentHeight = 1.5, maxSlope = 35, maxStep = 0.6,
})
map:bake()                           -- возвращает число проходимых ячеек
local path = map:findPath({ x, y, z }, { tx, ty, tz })     -- Path или nil и причина
local smooth = map:findSmoothPath({ x, y, z }, { tx, ty, tz })   -- только углы
```

Запекание пускает один луч на ячейку и этаж. Ячейка проходима, если поверхность положе `maxSlope`, над ней есть `agentHeight` свободного места и рядом нет перепада выше `maxStep`; закрытые ячейки расширяются на `agentRadius`. Коллайдер с `navWalkable = false` игнорируется. Выбирайте `cellSize` близким к самому узкому нужному проходу: слишком большой закрывает двери, слишком малый замедляет запекание.

## Препятствия, агенты и толпы

- `NavObstacle3D` (`shape` Circle или Box, `blocking`) следует за своим узлом и закрывает ячейки; перестраиваются только затронутые плитки, поэтому двери и ящики дёшевы. Из кода: `map:addObstacle`, `moveObstacle`, `removeObstacle`.
- `NavAgent3D` — вспомогательный узел, который планирует маршруты и *советует*; он ничего не двигает. Положите его под тело и двигайте тело сами контроллером персонажа.
- `NavArea3D` и `NavLink3D` добавляют дорогие области и связи-действия (прыжок, лестница); агенты могут по-разному оценивать области.

Включите `Environment.debug.pathfinding` (F4), чтобы увидеть ячейки, связи и пути.

**Дальше:** [Инструменты разработчика](04-developer-tools.md).
