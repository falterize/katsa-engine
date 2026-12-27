# NavMap3D

*Node class*

A navigation map baked from the physics world: bake, find paths, add obstacles.

```lua
-- fragment
-- needs plugins = { pathfinding = true }
local map = world:create('NavMap3D', { areaSize = { 60, 60 }, cellSize = 1 })
map:bake()
local path = map:findPath({ 0, 0, 0 }, { 10, 0, 5 })
```

<!-- generated:begin -->
Base chain: Node3D → Node

## Properties (15)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| enabled | boolean | true | — | — |  |  | Off: the node is skipped by the per-frame update (update, update3D, update2D). Its children are not disabled by it. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| position | userdata | Vector3(0, 0, 0) | — | — |  |  | Position in the parent space (Y up). For UI nodes see the UDim2 position of the layout. |
| agentHeight | number | 1.5 | 0 | — |  |  | Free height a cell needs above its surface. |
| agentRadius | number | 1.5 | 0 | — |  |  | Blocked cells grow by whole cells of this radius (radius / cellSize, rounded down) so routes keep clear of walls. |
| areaSize | table | {100, 100} | — | — |  |  | Width and depth (X, Z) of the baked region, centered on the node. |
| castBottom | number | -50 | — | — |  |  | Height below the node where baking rays stop. |
| castTop | number | 50 | — | — |  |  | Height above the node where baking rays start. |
| cellSize | number | 2 | 0.05 | — |  |  | Edge of one navigation cell, in world units. Smaller is more exact and slower to bake. |
| floors | number | 1 | 1 | — |  |  | Number of storeys (car park, bridge). A collider belongs to a floor through its navFloor setting. |
| maxSlope | number | 35 | 0 | 89 |  |  | Steepest walkable surface, in degrees. |
| maxStep | number | 0.6 | 0 | — |  |  | Largest height jump between neighboring cells before the edge counts as a cliff; also joins floors. |
| meshFlatness | number | 0.3 | 0 | — |  |  | Largest height difference inside one NavMesh polygon. Lower values follow slopes more closely with more polygons. |
| meshTile | number | 16 | 4 | 64 |  |  | Cells per side of one NavMesh tile. Obstacles rebuild whole tiles, so smaller tiles update faster but make more polygons. |

## Own methods

- `addLink` — source/plugins/world/pathfinding/nodes/navMap3D.lua:364
- `addObstacle` — source/plugins/world/pathfinding/nodes/navMap3D.lua:429
- `applyAreas` — source/plugins/world/pathfinding/nodes/navMap3D.lua:328
- `bake` — source/plugins/world/pathfinding/nodes/navMap3D.lua:185
- `findPath` — source/plugins/world/pathfinding/nodes/navMap3D.lua:398
- `findSmoothPath` — source/plugins/world/pathfinding/nodes/navMap3D.lua:416
- `getClearance` — source/plugins/world/pathfinding/nodes/navMap3D.lua:106
- `getCrowd` — source/plugins/world/pathfinding/nodes/navMap3D.lua:445
- `getMap` — source/plugins/world/pathfinding/nodes/navMap3D.lua:94
- `getMesh` — source/plugins/world/pathfinding/nodes/navMap3D.lua:409
- `initialize` — source/engine/nodes/core/specialNode.lua:80
- `isBaked` — source/plugins/world/pathfinding/nodes/navMap3D.lua:99
- `levelAt` — source/plugins/world/pathfinding/nodes/navMap3D.lua:460
- `moveObstacle` — source/plugins/world/pathfinding/nodes/navMap3D.lua:435
- `removeLink` — source/plugins/world/pathfinding/nodes/navMap3D.lua:386
- `removeObstacle` — source/plugins/world/pathfinding/nodes/navMap3D.lua:440
- `scriptUpdate` — source/plugins/world/pathfinding/nodes/navMap3D.lua:452
- `setLinkEnabled` — source/plugins/world/pathfinding/nodes/navMap3D.lua:391
- `update` — source/plugins/world/pathfinding/nodes/navMap3D.lua:452
<!-- generated:end -->
