-- Pathfinding plugin: A* on grids and waypoint graphs.
--
--   local pathfinding = require('source.engine.plugins').require('pathfinding')
--   local grid = pathfinding.Grid.new(64, 64, { cellSize = 32 })
--   grid:fill(10, 1, 10, 40, true)
--   local path = grid:findPath(x, y, targetX, targetY)
--   local dx, dy = path:direction(x, y, nil, 8)   -- steer an agent toward the next point
--
-- NavMesh = baked polygon mesh with straight paths, dynamic obstacles and crowds (navmesh/).
-- Layered = several floors joined by portals (ramps), with 3D routes; see layered.lua.
return {
    Grid = require('source.plugins.world.pathfinding.search.grid'),
    Graph = require('source.plugins.world.pathfinding.search.graph'),
    Layered = require('source.plugins.world.pathfinding.search.layered'),
    NavMesh = require('source.plugins.world.pathfinding.navmesh'),
    Path = require('source.plugins.world.pathfinding.search.path'),
    Debug = require('source.plugins.world.pathfinding.debug'),
    AStar = require('source.plugins.world.pathfinding.search.astar'),
    RemotePlanner = require('source.plugins.world.pathfinding.remote'),
}
