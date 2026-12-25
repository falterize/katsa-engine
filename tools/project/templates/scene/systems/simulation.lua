-- Runs the scene every focused frame, in a fixed order: the controls read the devices, the player
-- takes what they read, the physics steps (the player moves inside each step), the nodes update
-- (scripts, animations, particles) and the camera follows the pose the player reached. `dt` is
-- already scaled by each world's TimeScale (see main.lua).
local Simulation = {}
Simulation.__index = Simulation

function Simulation.create(state)
    return setmetatable({ state = state }, Simulation)
end

function Simulation:update3D(dt)
    local state = self.state
    state.controls:update(dt)
    state.player:update(dt, state.controls, state.camera.yaw)
    state.physics:update(dt)
    state.world:updateNodes(dt)
    state.camera:update(dt)
end

function Simulation:update2D(dt)
    self.state.world2D:updateNodes(dt)
end

return Simulation
