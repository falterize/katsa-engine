-- The simulation system of a scene whose `state` steps its own content: the 3D world's nodes in
-- `update3D`, then `state:update(dt)` (when it has one) and the 2D world's nodes in `update2D`.
-- Scenes without physics (menus, catalogs) use it as their whole `systems/simulation.lua`:
--     return require('source.engine.scenes.runtime.stateSystem')
-- `state` needs `world` (World3D wrapper) and `world2D`; both deltas arrive already scaled by
-- their own world's TimeScale.
local StateSystem = {}
StateSystem.__index = StateSystem

function StateSystem.create(state)
    return setmetatable({ state = state }, StateSystem)
end

function StateSystem:update3D(dt)
    self.state.world:updateNodes(dt)
end

function StateSystem:update2D(dt)
    local state = self.state
    if state.update then
        state:update(dt)
    end
    state.world2D:updateNodes(dt)
end

return StateSystem
