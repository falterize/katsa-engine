-- Street lamps for the arena: a pole, a dull bulb and a warm point light each, so there are pools
-- of light to run between instead of one flat darkness. Some of them flicker.
local Lamps = { className = 'Lamps' }
Lamps.__index = Lamps

-- x, z, flickers
local PLACES = {
    { -14, -14, false }, { 14, -14, true }, { -14, 2, true }, { 14, 2, false },
    { -14, 18, false }, { 14, 18, false }, { 0, -4, false }, { 0, 14, true },
    { -26, -22, false }, { 26, -22, false }, { -26, 26, false }, { 26, 26, false },
}
local HEIGHT = 5.2

function Lamps.new(world)
    local self = setmetatable({ lamps = {}, time = 0 }, Lamps)
    for i, place in ipairs(PLACES) do
        local x, z = place[1], place[2]
        world:create('Mesh3D', {
            name = 'LampPole',
            shape = 'Box',
            size = { 0.18, HEIGHT, 0.18 },
            position = { x, HEIGHT / 2, z },
            color = { 0.16, 0.15, 0.14 },
            castShadow = false,
        })
        world:create('Mesh3D', {
            name = 'LampArm',
            shape = 'Box',
            size = { 0.6, 0.12, 0.12 },
            position = { x, HEIGHT, z },
            color = { 0.16, 0.15, 0.14 },
            castShadow = false,
        })
        local bulb = world:create('Mesh3D', {
            name = 'LampBulb',
            shape = 'Box',
            size = { 0.34, 0.12, 0.34 },
            position = { x, HEIGHT - 0.14, z },
            color = { 1, 0.82, 0.5 },
            lightInfluence = 0,
            castShadow = false,
        })
        local light = world:create('PointLight3D', {
            name = 'LampLight',
            position = { x, HEIGHT - 0.5, z },
            color = { 255, 196, 120 },
            brightness = 14,
            range = 24,
            radius = 1.2,
            castShadow = false,
        })
        self.lamps[i] = { light = light, bulb = bulb, flicker = place[3], phase = i * 1.7, base = 14 }
    end
    return self
end

function Lamps:update(dt)
    self.time = self.time + dt
    for _, lamp in ipairs(self.lamps) do
        if lamp.flicker then
            -- A failing bulb: mostly steady, now and then it drops out for a moment.
            local n = math.sin(self.time * 23 + lamp.phase) * math.sin(self.time * 7.3 + lamp.phase * 2)
            local k = n > 0.82 and 0.15 or (0.9 + 0.1 * math.sin(self.time * 40 + lamp.phase))
            lamp.light.brightness = lamp.base * k
        end
    end
end

return Lamps
