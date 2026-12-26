-- Runs the game every focused frame, in a fixed order. The order is the design: read the devices,
-- move the player, run the weapon, step the physics, update the nodes, and only then place the
-- camera, the gun and the effects where everything ended up. `dt` is already scaled by each world's
-- TimeScale (see main.lua).
local Simulation = {}
Simulation.__index = Simulation

function Simulation.create(state)
    return setmetatable({ state = state }, Simulation)
end

function Simulation:update3D(dt)
    local s = self.state
    local command = s.controls:update(dt)
    s.player:applyCommand(command)
    -- The eye must be fresh before the weapon asks for the shot origin.
    s.player:eyePosition(s.camera.eye)
    s.weapon.spreadScale = 1 - (1 - Config.shotgun.adsSpread) * s.camera.ads
    s.weapon:update(dt, command, s.aim)
    s.combat:update(dt)
    s.physics:update(dt)
    s.world:updateNodes(dt)
    s.targets:update(dt)
    if s.scene.input.map:justPressed('respawnTargets') then
        s.targets:respawnAll()
    end
    s.camera:update(dt, s.player, command, s.look)
    s.viewmodel:update(dt, s.weapon, s.player, command, s.look)
    s.flashlight:update(dt, command)
    s.effects:update(dt, command)
    s.sound:update(dt)
    if s.autopilot then
        s.autopilot:update(dt)
    end
end

function Simulation:update2D(dt)
    local s = self.state
    s.world2D:updateNodes(dt)
    s.tutorial:update(dt)
    s.interface:update(dt)
end

return Simulation
