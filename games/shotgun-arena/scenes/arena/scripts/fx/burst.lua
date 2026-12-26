-- A reusable particle burst: one ParticleEmitter3D that never emits by itself (rate 0) and is
-- fired with `burst(position, direction, count)`. One emitter serves every impact of its kind, so a
-- ten-pellet shot costs ten `emit` calls, not ten new nodes.
local Burst = { className = 'Burst' }
Burst.__index = Burst

function Burst.new(world, props, parent)
    props.rate = 0
    props.maxParticles = props.maxParticles or 400
    local emitter = world:create('ParticleEmitter3D', props, parent)
    return setmetatable({ emitter = emitter }, Burst)
end

-- Places the emitter at `position`, points it along `direction` and emits `count` particles.
function Burst:burst(position, direction, count)
    local emitter = self.emitter
    emitter.position = position
    if direction then
        emitter.direction = direction
    end
    emitter:emit(count)
end

function Burst:destroy()
    self.emitter:destroy()
end

return Burst
