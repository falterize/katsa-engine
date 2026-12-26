-- One shootable object. It has health, flashes when hit, wobbles on impact, and when destroyed
-- either breaks into physical chunks (crates) or falls over (bullseyes), then comes back after a
-- delay. It talks to the rest of the game only through events: `targetDamaged`, `targetDestroyed`
-- and `targetRespawned`.
local Target = { className = 'Target' }
Target.__index = Target

local CHUNKS = 7
local CHUNK_LIFE = 2.6

function Target.new(world, events, entry, id)
    local kind = TargetKinds.get(entry.kind)
    local self = setmetatable({
        world = world,
        events = events,
        id = id,
        kindName = entry.kind,
        kind = kind,
        entry = entry,
        home = { entry.position[1], entry.position[2], entry.position[3] },
        health = kind.health,
        alive = false,
        flash = 0,
        wobble = Spring.new(130, 7),
        fall = nil,
        time = (entry.phase or 0),
        chunks = {},
        respawnTimer = 0,
        spawnPop = 0,
    }, Target)
    self:build()
    return self
end

function Target:build()
    local kind, world = self.kind, self.world
    local rotation = { 0, 0, 0 }
    local start = { self.home[1], self.home[2], self.home[3] }
    if kind.body == 'Kinematic' then
        start[1] = self.home[1] + math.sin(self.time * (self.entry.speed or 1)) * (self.entry.range or 8)
    end
    local body = world:create('Body3D', {
        name = 'Target' .. self.id,
        bodyType = kind.body,
        position = start,
        rotation = rotation,
        density = kind.density or 1,
        friction = 0.7,
        restitution = 0.05,
        autoSleep = kind.body == 'Dynamic',
    })
    world:create('Collider3D', { name = 'Shape', shape = kind.shape or 'Box', size = kind.size }, body)
    local pivot = world:create('Node3D', {
        name = 'Pivot',
        position = kind.shape == 'Capsule' and { 0, -kind.size[2] / 2, 0 } or { 0, 0, 0 },
    }, body)
    if kind.shape == 'Capsule' then
        -- A plain capsule stands in for a person.
        self.mesh = world:create('Mesh3D', {
            name = 'Look',
            shape = 'Capsule',
            size = kind.size,
            color = kind.color,
            position = { 0, kind.size[2] / 2, 0 },
            castShadow = true,
        }, pivot)
        world:create('Mesh3D', {
            name = 'Visor',
            shape = 'Box',
            size = { 0.5, 0.16, 0.2 },
            position = { 0, 0.5, -0.3 },
            color = { 0.1, 0.12, 0.16 },
        }, self.mesh)
    else
        self.mesh = BoxMesh.createMesh(world, {
            name = 'Look',
            size = kind.size,
            surface = kind.surface,
            castShadow = true,
        }, pivot)
        self.appearance = self.mesh:findAll({ className = 'SurfaceAppearance3D' })[1]
    end
    self.body, self.pivot = body, pivot
    if kind.post then
        -- The stand is a plain mesh child of the body below the board, drawn in a dull colour.
        self.post = world:create('Mesh3D', {
            name = 'Post',
            shape = 'Box',
            size = { 0.14, self.home[2] - kind.size[2] / 2, 0.14 },
            position = { 0, -(kind.size[2] / 2 + (self.home[2] - kind.size[2] / 2) / 2), 0.14 },
            color = { 0.25, 0.25, 0.28 },
        }, body)
    end
    self.alive, self.health, self.flash, self.fall = true, kind.health, 0, nil
    self.wobble:reset(0)
    self.spawnPop = 1
end

-- The nodes that map to this target (for hit lookup).
function Target:nodes()
    return { self.body }
end

-- Applies damage; returns true when this hit destroyed the target.
function Target:damage(amount, hit)
    if not self.alive then
        return false
    end
    self.health = self.health - amount
    self.flash = 1
    local normal = hit.normal
    self.wobble:impulse(amount * 0.35)
    if self.kind.body == 'Dynamic' then
        local d = hit.direction
        local f = Config.shotgun.impulse * (self.kind.density or 1)
        self.body.physics:applyImpulseAt({ d[1] * f, d[2] * f, d[3] * f }, hit.position)
    end
    self.events:emit('targetDamaged', self, hit)
    if self.health <= 0 then
        self:destroy(hit)
        return true
    end
    return false
end

local function chunk(self, position, velocity)
    local world, kind = self.world, self.kind
    local size = 0.18 + math.random() * 0.22
    local body = world:create('Body3D', {
        name = 'Chunk',
        position = position,
        velocity = velocity,
        angularVelocity = { math.random() * 12 - 6, math.random() * 12 - 6, math.random() * 12 - 6 },
        density = 0.5,
        friction = 0.6,
        restitution = 0.25,
        rotation = { math.random() * 360, math.random() * 360, 0 },
    })
    world:create('Collider3D', { shape = 'Box', size = { size, size * 0.6, size } }, body)
    local shade = 0.75 + math.random() * 0.35
    world:create('Mesh3D', {
        name = 'ChunkMesh',
        shape = 'Box',
        size = { size, size * 0.6, size },
        color = { kind.debris[1] * shade, kind.debris[2] * shade, kind.debris[3] * shade },
        castShadow = true,
    }, body)
    return { body = body, life = CHUNK_LIFE + math.random() }
end

-- Destroys the target: chunks fly away from the hit, or a bullseye falls over.
function Target:destroy(hit)
    self.alive = false
    self.respawnTimer = self.kind.respawn
    local position = self.body.position
    local center = { position[1], position[2], position[3] }
    if self.kind.flips then
        self.fall = { angle = 0, speed = 0 }
        self.body.physics:setVelocity({ 0, 0, 0 })
    else
        local d = hit.direction
        for _ = 1, CHUNKS do
            local velocity = {
                d[1] * 4 + (math.random() - 0.5) * 7,
                2.5 + math.random() * 4,
                d[3] * 4 + (math.random() - 0.5) * 7,
            }
            local origin = {
                center[1] + (math.random() - 0.5) * self.kind.size[1] * 0.7,
                center[2] + (math.random() - 0.5) * self.kind.size[2] * 0.7,
                center[3] + (math.random() - 0.5) * self.kind.size[3] * 0.7,
            }
            self.chunks[#self.chunks + 1] = chunk(self, origin, velocity)
        end
        self.body:destroy()
        self.body = nil
        if self.post then
            self.post = nil
        end
    end
    self.events:emit('targetDestroyed', self, center, hit)
end

function Target:respawn()
    if self.body then
        self.body:destroy()
        self.body = nil
    end
    self.fall = nil
    self:build()
    self.events:emit('targetRespawned', self)
end

function Target:update(dt)
    self.time = self.time + dt
    for i = #self.chunks, 1, -1 do
        local c = self.chunks[i]
        c.life = c.life - dt
        if c.life <= 0 then
            c.body:destroy()
            table.remove(self.chunks, i)
        end
    end
    if not self.alive and not self.fall then
        self.respawnTimer = self.respawnTimer - dt
        if self.respawnTimer <= 0 then
            self:respawn()
        end
        return
    end
    if not self.body then
        return
    end
    if self.fall then
        -- A bullseye topples backward, then rises again after the respawn delay.
        local fall = self.fall
        fall.speed = fall.speed + 420 * dt
        fall.angle = math.min(86, fall.angle + fall.speed * dt)
        self.pivot.rotation = { -fall.angle, 0, 0 }
        self.respawnTimer = self.respawnTimer - dt
        if self.respawnTimer <= 0 then
            self.fall = nil
            self:respawn()
        end
        return
    end
    if self.kind.body == 'Kinematic' then
        -- Sliders sweep sideways on a sine path around their home.
        local range, speed = self.entry.range or 8, self.entry.speed or 1
        local x = self.home[1] + math.sin(self.time * speed) * range
        self.body.physics:setVelocity({ (x - self.body.position[1]) / math.max(dt, 1 / 240), 0, 0 })
    end
    self.wobble:update(dt)
    self.flash = math.max(0, self.flash - dt * 6)
    self.spawnPop = math.max(0, self.spawnPop - dt * 4)
    local pop = 1 - self.spawnPop * self.spawnPop * 0.6
    self.pivot.scale = { pop, pop, pop }
    if not self.kind.flips then
        self.pivot.rotation = { self.wobble.value * 0.6, 0, self.wobble.value * 0.35 }
    else
        self.pivot.rotation = { self.wobble.value * 0.9, 0, 0 }
    end
    if self.appearance then
        self.appearance.emissionColor = { 1, 0.85, 0.6 }
        self.appearance.emissionStrength = self.flash * 1.4
    end
end

function Target:release()
    for _, c in ipairs(self.chunks) do
        c.body:destroy()
    end
    self.chunks = {}
    if self.body then
        self.body:destroy()
        self.body = nil
    end
end

return Target
