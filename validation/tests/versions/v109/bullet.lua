-- A fast ball must not sink into a thin floor: `bullet = true` sweeps it instead of testing only the
-- end of each step (a 10 unit ball at about 146 units/s moves 2.4 units a step, 2 units of floor).
local World = require('source.engine.world.world')

local Module = {}

-- Drops a ball from above and returns how deep (in units) it got below the floor top.
local function deepest(self, bullet)
    local world = World.new(self.manager.resources:scope())
    world.physics = require('source.engine.physics.3d').new({
        unitsPerMeter = 1,
        gravity = { 0, -196.2, 0 },
    })
    local floor =
        world:create('Body3D', { name = 'Floor', bodyType = 'Static', position = { 0, -50, 0 } })
    world:create('Collider3D', { shape = 'Box', size = { 200, 2, 20 } }, floor)
    local ball = world:create('Body3D', { name = 'Ball', position = { 0, 10, 0 }, bullet = bullet })
    world:create('Collider3D', { shape = 'Sphere', size = { 10, 10, 10 } }, ball)
    local lowest = math.huge
    for _ = 1, 120 do
        world.physics:update(1 / 60)
        lowest = math.min(lowest, ball.position[2])
    end
    local rest = ball.position[2]
    world:release()
    -- The ball rests at -44 (floor top -49 plus the radius).
    return -44 - lowest, rest
end

function Module.run(self)
    local sunk, rest = deepest(self, true)
    self:check(
        sunk < 0.3 and math.abs(rest + 44) < 0.3,
        'A bullet ball lands on a thin floor (' .. sunk .. ', ' .. rest .. ')'
    )
    local sunkDiscrete = deepest(self, false)
    self:check(sunkDiscrete > 1, 'Without bullet the same fast ball sinks into the floor')
end

return Module
