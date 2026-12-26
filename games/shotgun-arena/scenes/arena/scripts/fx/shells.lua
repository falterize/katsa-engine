-- Spent shell casings: when the pump racks, a red shell flies out of the ejection port as a small
-- physical body, bounces on the floor and clinks, then is recycled. A fixed pool of bodies.
local Shells = { className = 'Shells' }
Shells.__index = Shells

function Shells.new(state)
    local world = state.world
    local self = setmetatable({ state = state, pool = {}, next = 1 }, Shells)
    for i = 1, Config.effects.shellPool do
        local body = world:create('Body3D', {
            name = 'Casing',
            position = { 0, -50, 0 },
            density = 2,
            restitution = 0.45,
            friction = 0.5,
            autoSleep = true,
        })
        world:create('Collider3D', { shape = 'Box', size = { 0.024, 0.024, 0.07 } }, body)
        local mesh = world:create('Mesh3D', {
            name = 'CasingBody',
            shape = 'Box',
            size = { 0.024, 0.024, 0.052 },
            color = { 0.85, 0.12, 0.1 },
            position = { 0, 0, 0.009 },
            castShadow = true,
        }, body)
        world:create('Mesh3D', {
            name = 'CasingBrass',
            shape = 'Box',
            size = { 0.026, 0.026, 0.02 },
            color = { 0.95, 0.75, 0.3 },
            position = { 0, 0, -0.026 },
            castShadow = true,
        }, body)
        body.physics:setVelocity({ 0, 0, 0 })
        local entry = { body = body, life = 0 }
        body.contactBegin:connect(function()
            if entry.life > 0.25 and not entry.clinked then
                entry.clinked = true
                state.events:emit('casingLanded', body.position)
            end
        end)
        self.pool[i] = entry
    end
    state.events:on('pump', function()
        self:eject()
    end)
    return self
end

function Shells:eject()
    local camera = self.state.camera.node
    local entry = self.pool[self.next]
    self.next = self.next % #self.pool + 1
    local position = self.state.viewmodel:ejectPosition()
    local right = camera:vectorToWorldSpace({ 1, 0, 0 })
    local up = camera:vectorToWorldSpace({ 0, 1, 0 })
    local forward = camera:vectorToWorldSpace({ 0, 0, 1 })
    local speed = 2.2 + math.random() * 1.2
    local v = self.state.player.velocity
    local body = entry.body
    body.physics:teleport(position, { math.random() * 360, math.random() * 360, 0 })
    body.physics:setVelocity({
        right[1] * speed + up[1] * 2.2 + forward[1] * 0.4 + (v[1] or 0) * 0.6,
        right[2] * speed + up[2] * 2.2 + forward[2] * 0.4 + (v[2] or 0) * 0.3,
        right[3] * speed + up[3] * 2.2 + forward[3] * 0.4 + (v[3] or 0) * 0.6,
    })
    body.physics:applyTorque({ math.random() - 0.5, math.random() - 0.5, math.random() - 0.5 })
    entry.life, entry.clinked = 0.001, false
end

function Shells:update(dt)
    for _, entry in ipairs(self.pool) do
        if entry.life > 0 then
            entry.life = entry.life + dt
        end
    end
end

function Shells:release()
    for _, entry in ipairs(self.pool) do
        entry.body:destroy()
    end
end

return Shells
