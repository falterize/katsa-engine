-- Default gravity is Earth gravity in world units: a body falls 0.5 * 9.81 * unitsPerMeter units
-- in one second, in 2D and in 3D, at any scale.
local World = require('source.engine.world.world')

local Module = {}

local function fall2D(self, units)
    local world = World.new(self.manager.resources:scope())
    local ui = world:create('World2D', { width = 1280, height = 720 })
    local physics = ui:createPhysics({ unitsPerMeter = units })
    local body = ui:create('Body2D', {
        position = { 0, 0 },
        size = { 2, 2 },
        bodyType = 'Dynamic',
        linearDamping = 0,
        collider = { shape = 'Box', size = { 2, 2 } },
    })
    for _ = 1, 60 do
        physics:update(1 / 60)
    end
    return -body.position[2]
end

local function fall3D(self, units)
    local world = World.new(self.manager.resources:scope())
    world.physics = require('source.engine.physics.3d').new({ unitsPerMeter = units })
    local body =
        world:create('Body3D', { name = 'Faller', position = { 0, 0, 0 }, linearDamping = 0 })
    world:create('Collider3D', { shape = 'Sphere', size = { units, units, units } }, body)
    for _ = 1, 60 do
        world.physics:update(1 / 60)
    end
    return -body.position[2]
end

function Module.run(self)
    for _, units in ipairs({ 1, 20, 64 }) do
        local expected = 0.5 * 9.81 * units
        self:check(
            math.abs(fall2D(self, units) - expected) < expected * 0.05,
            '2D bodies fall like 9.81 m/s^2 at ' .. units .. ' units per metre'
        )
        self:check(
            math.abs(fall3D(self, units) - expected) < expected * 0.05,
            '3D bodies fall like 9.81 m/s^2 at ' .. units .. ' units per metre'
        )
    end
end

return Module
