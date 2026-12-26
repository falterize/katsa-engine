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
    if s.dropped then
        local reason = s.dropped
        s.dropped = nil
        s:leaveRoom()
        s.menu:show(true)
        s.menu.message = 'DISCONNECTED: ' .. string.upper(tostring(reason))
    end
    if s.server then
        s.server:update(dt)
    end
    if s.net then
        s.net:update(dt)
    end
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
    if s.net then
        s.net:lateUpdate(dt)
    end
    s.menu:lateUpdate(dt)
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
    s.lamps:update(dt)
    s.menu:update(dt)
    if s.netHud then
        s.netHud:update(dt)
    end
    s.interface:update(dt)
end

return Simulation
