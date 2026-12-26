-- The bigger bangs: a cloud of dust and a burst of chips when a target is destroyed, a flash of
-- sparks on a metal crate, and a pop of dust when something comes back. Listens to target events.
local Destruction = { className = 'Destruction' }
Destruction.__index = Destruction

function Destruction.new(state)
    local world = state.world
    local self = setmetatable({ state = state }, Destruction)
    self.cloud = Burst.new(world, {
        name = 'DestroyCloud',
        texture = 'shared://textures/smoke.png',
        lifetime = { 0.8, 1.6 },
        speed = { 1.5, 5.5 },
        startSize = { 0.6, 1.1 },
        spread = 120,
        drag = 2.2,
        acceleration = { 0, 0.5, 0 },
        maxParticles = 300,
        lifetimeBindings = {
            size = { { time = 0, value = 0.5 }, { time = 1, value = 2.4 } },
            transparency = { { time = 0, value = 0.4 }, { time = 1, value = 1 } },
            color = { { time = 0, value = { 0.9, 0.84, 0.72 } }, { time = 1, value = { 0.6, 0.6, 0.62 } } },
        },
    })
    self.sparks = Burst.new(world, {
        name = 'DestroySparks',
        texture = 'shared://textures/spark.png',
        blendMode = 'Add',
        orientation = 'Velocity',
        lifetime = { 0.3, 0.8 },
        speed = { 5, 16 },
        startSize = { 0.06, 0.14 },
        spread = 150,
        gravityScale = 0.9,
        maxParticles = 300,
        lifetimeBindings = {
            color = { { time = 0, value = { 1, 0.9, 0.5 } }, { time = 1, value = { 1, 0.25, 0.05 } } },
            transparency = { { time = 0, value = 0 }, { time = 1, value = 1 } },
        },
    })
    self.ring = Burst.new(world, {
        name = 'SpawnRing',
        texture = 'shared://textures/ring.png',
        blendMode = 'Add',
        lifetime = { 0.35, 0.45 },
        speed = { 0, 0.1 },
        startSize = { 0.5, 0.6 },
        startRotation = { 0, 0 },
        angularSpeed = { 0, 0 },
        maxParticles = 40,
        lifetimeBindings = {
            size = { { time = 0, value = 0.4 }, { time = 1, value = 2.8 } },
            transparency = { { time = 0, value = 0.1 }, { time = 1, value = 1 } },
            color = { { time = 0, value = { 0.6, 0.9, 1 } }, { time = 1, value = { 0.3, 0.5, 1 } } },
        },
    })
    state.events:on('targetDestroyed', function(target, center)
        self.cloud:burst(center, { 0, 1, 0 }, 14)
        self.sparks:burst(center, { 0, 1, 0 }, target.kind.material == 'metal' and 40 or 16)
    end)
    state.events:on('targetRespawned', function(target)
        local p = target.body.position
        self.ring:burst({ p[1], p[2], p[3] }, { 0, 1, 0 }, 1)
    end)
    return self
end

function Destruction:update(dt) end

function Destruction:release()
    self.cloud:destroy()
    self.sparks:destroy()
    self.ring:destroy()
end

return Destruction
