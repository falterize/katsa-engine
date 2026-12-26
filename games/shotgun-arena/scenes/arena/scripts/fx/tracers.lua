-- Pellet streaks: short glowing segments that fly from the muzzle to where each pellet ended.
-- A fixed pool of thin unlit boxes, so a shot allocates nothing.
local Tracers = { className = 'Tracers' }
Tracers.__index = Tracers

local LENGTH = 2.2 -- meters of streak behind each pellet

function Tracers.new(state)
    local world = state.world
    local self = setmetatable({ state = state, pool = {}, next = 1 }, Tracers)
    for i = 1, Config.effects.tracerPool do
        local mesh = world:create('Mesh3D', {
            name = 'Tracer',
            shape = 'Box',
            size = { 0.018, 0.018, 1 },
            color = { 1, 0.85, 0.45 },
            lightInfluence = 0,
            castShadow = false,
            receiveShadow = false,
            transparency = 1,
        })
        self.pool[i] = { mesh = mesh, pellet = nil }
    end
    state.events:on('pelletLaunched', function(pellet)
        self:bind(pellet)
    end)
    return self
end

-- A streak follows its pellet. It starts at the muzzle and slides onto the pellet's real path, so
-- shots appear to leave the barrel although they are aimed from the eye.
function Tracers:bind(pellet)
    local tracer = self.pool[self.next]
    self.next = self.next % #self.pool + 1
    local muzzle = self.state.viewmodel:muzzlePosition()
    tracer.pellet = pellet
    tracer.offset = {
        muzzle[1] - pellet.position[1],
        muzzle[2] - pellet.position[2],
        muzzle[3] - pellet.position[3],
    }
    tracer.fade = 0
end

function Tracers:update(dt)
    for _, t in ipairs(self.pool) do
        local pellet = t.pellet
        if pellet then
            local p, v = pellet.position, pellet.velocity
            local length = math.sqrt(v[1] ^ 2 + v[2] ^ 2 + v[3] ^ 2)
            local dx, dy, dz = v[1] / length, v[2] / length, v[3] / length
            local slide = math.max(0, 1 - pellet.travelled / 9)
            local hx = p[1] + t.offset[1] * slide
            local hy = p[2] + t.offset[2] * slide
            local hz = p[3] + t.offset[3] * slide
            local tail = math.min(LENGTH, pellet.travelled + 0.4)
            t.mesh.size = { 0.018, 0.018, tail }
            t.mesh.position = { hx - dx * tail / 2, hy - dy * tail / 2, hz - dz * tail / 2 }
            local yaw, pitch = Ballistics.angles(dx, dy, dz)
            t.mesh.rotation = { pitch, yaw, 0 }
            t.mesh.transparency = 0
            if not pellet.alive then
                t.pellet = nil
                t.mesh.transparency = 1
            end
        end
    end
end

function Tracers:release()
    for _, t in ipairs(self.pool) do
        t.mesh:destroy()
    end
end

return Tracers
