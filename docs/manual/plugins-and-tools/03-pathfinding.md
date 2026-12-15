# Pathfinding

Finding routes on grids, graphs and the physics world.

**You will learn**

- grids and graphs,
- `NavMap3D` baked from the physics world,
- agents, obstacles and the debug view.

## Grids and graphs

Enable the plugin (`plugins = { pathfinding = true }`) or load it from code:

```lua
-- fragment
local pathfinding = require('source.engine.plugins').require('pathfinding')

-- a grid (2D or top-down 3D): cells are 1-based, paths pass through cell centres
local grid = pathfinding.Grid.new(64, 64, { cellSize = 32, origin = { 0, 0 } })
grid:fill(10, 1, 10, 40, true)                   -- block a rectangle
grid:setWeight(5, 5, 3)                          -- slow terrain (1 or more)
grid:bake(function(x, y) return solidAt(x, y) end)
local path = grid:findPath(x, y, targetX, targetY, { smooth = true, limit = 5000 })

-- steering: call every frame; radius is how close counts as reached
local dx, dy = path:direction(agent.x, agent.y, nil, 8)

-- a waypoint graph (3D levels, roads)
local graph = pathfinding.Graph.new()
graph:addNode('a', 0, 0, 0); graph:addNode('b', 10, 0, 0)
graph:connect('a', 'b')
local route = graph:findPathBetween(x, y, z, tx, ty, tz)
```

A search that fails returns `nil, reason` (`'no path'`, `'search limit reached'`, `'start or goal is blocked'`). Diagonal moves are allowed and may not cut corners (`cornerCutting = true` allows it). `limit` caps the nodes expanded. The routes are optimal. For stacked floors there is `Layered`: grids joined by portals (ramps).

## NavMap3D

`NavMap3D` bakes a layered map from the physics world, so navigation sees what bodies collide with:

```lua
-- fragment
local map = world:create('NavMap3D', {
    position = { 0, 0, 0 },          -- centre of the region
    areaSize = { 120, 120 },         -- width (X) and depth (Z)
    cellSize = 2,
    floors = 2,                      -- storeys; colliders pick theirs with Body3D.navFloor
    agentRadius = 1.5, agentHeight = 1.5, maxSlope = 35, maxStep = 0.6,
})
map:bake()                           -- returns the number of walkable cells
local path = map:findPath({ x, y, z }, { tx, ty, tz })     -- a Path, or nil and a reason
local smooth = map:findSmoothPath({ x, y, z }, { tx, ty, tz })   -- corners only
```

Baking casts one ray per cell and floor. A cell is walkable when the surface is flatter than `maxSlope`, has `agentHeight` of free space above it and no jump higher than `maxStep` next to it; blocked cells grow by `agentRadius`. A collider with `navWalkable = false` is ignored. Pick `cellSize` close to the narrowest passage you need: too large closes doors, too small slows the bake.

## Obstacles, agents and crowds

- `NavObstacle3D` (`shape` Circle or Box, `blocking`) follows its node and blocks cells; only the touched tiles are rebuilt, so doors and crates are cheap. From code `map:addObstacle`, `moveObstacle`, `removeObstacle`.
- `NavAgent3D` is a helper node that plans routes and *advises*; it never moves anything. Put it under the body and move the body yourself with the character controller.
- `NavArea3D` and `NavLink3D` add costly areas and action links (a jump, a ladder); agents can weigh areas differently.

Turn on `Environment.debug.pathfinding` (F4) to see cells, links and paths.

**Next:** [Developer tools](04-developer-tools.md).
