-- The torch on the player's camera: a spot light that follows the view. F, the D-pad up or the
-- touch button toggles it. It is a plain light, so the same module can later be made visible to
-- other players by sending its `on` flag with the player state.
local Flashlight = { className = 'Flashlight' }
Flashlight.__index = Flashlight

function Flashlight.new(state)
    local light = state.world:create('SpotLight3D', {
        name = 'Flashlight',
        position = { 0.14, -0.12, 0.15 },
        color = { 255, 240, 210 },
        brightness = 14,
        range = 60,
        radius = 26, -- a wide cone, with the soft falloff of the engine's spot light
        castShadow = false,
        fogClearing = 0.8,
        enabled = true,
    }, state.camera.rig)
    return setmetatable({ state = state, light = light, on = true, time = 0, flicker = 0 }, Flashlight)
end

function Flashlight:set(on)
    if self.on == on then
        return
    end
    self.on = on
    self.state.events:emit('flashlight', on)
end

function Flashlight:update(dt, command)
    self.time = self.time + dt
    if command.flashlight then
        self:set(not self.on)
    end
    -- A weak, slightly unsteady beam; now and then it stutters, as an old battery would.
    if self.flicker > 0 then
        self.flicker = self.flicker - dt
    elseif math.random() < dt * 0.05 then
        self.flicker = 0.12
    end
    local beam = 14 * (0.96 + math.sin(self.time * 37) * 0.025)
    if self.flicker > 0 then
        beam = beam * (math.random() < 0.5 and 0.15 or 0.7)
    end
    self.light.enabled = self.on
    self.light.brightness = beam
end

function Flashlight:release()
    self.light:destroy()
end

return Flashlight
