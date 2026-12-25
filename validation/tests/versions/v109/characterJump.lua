-- Character (metres, unitsPerMeter 1): a jump leaves the ground for good. The rise check used a
-- fixed 10 units/s, so at 1 unit per metre the step after a jump grounded the body again and a
-- second press in the air jumped again.
local World = require('source.engine.world.world')
local Character = require('source.engine.physics.3d.character')

local Module = {}

function Module.run(self)
    local world = World.new(self.manager.resources:scope())
    world.physics = require('source.engine.physics.3d').new({ unitsPerMeter = 1 })
    local floor =
        world:create('Body3D', { name = 'Floor', bodyType = 'Static', position = { 0, -0.5, 0 } })
    floor:addCollider({ shape = 'Box', size = { 20, 1, 20 } })
    local body = world:create('Body3D', { name = 'Player', position = { 0, 0.9, 0 } })
    body:addCollider({ shape = 'Capsule', size = { 0.8, 1.8, 0.8 } })
    body:update(0)
    local character = Character.new(body.physics, nil, { radius = 0.4, height = 1.8 })
    world.physics.beforeStep = function()
        character:step()
    end
    for _ = 1, 60 do
        world.physics:update(1 / 60)
    end
    local grounded = character.grounded
    character:jump()
    world.physics:update(1 / 60)
    local first = body.physics:getVelocity({})[2]
    character:jump()
    world.physics:update(1 / 60)
    local second = body.physics:getVelocity({})[2]
    self:check(
        grounded and first > 4 and second < first and not character.grounded,
        ('A second press in the air does not jump again (%.2f then %.2f m/s)'):format(first, second)
    )
    world:release()
end

return Module
