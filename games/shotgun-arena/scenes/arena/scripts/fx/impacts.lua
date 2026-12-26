-- What a pellet does where it lands, by material (see ImpactProfiles): dust or red mist, solid
-- chips or blood drops, sparks, and a decal (bullet hole, dented metal, blood splatter). Emitters
-- are shared per material, decals come from fixed pools, so a ten-pellet shot allocates nothing.
-- Blood on flesh also sprays a splatter on any wall or floor behind the hit.
local Impacts = { className = 'Impacts' }
Impacts.__index = Impacts

local function dustEmitter(world, profile, name)
    return Burst.new(world, {
        name = name,
        texture = 'shared://textures/smoke.png',
        lifetime = { 0.5, 1.1 },
        speed = { 0.6, 2.6 },
        startSize = { 0.18, 0.35 },
        spread = 55,
        drag = 2.5,
        acceleration = { 0, 0.35, 0 },
        maxParticles = 300,
        lifetimeBindings = {
            size = { { time = 0, value = 0.5 }, { time = 1, value = 2.6 * profile.dust.size } },
            transparency = { { time = 0, value = 0.45 }, { time = 1, value = 1 } },
            color = {
                { time = 0, value = profile.dust.color },
                { time = 1, value = { profile.dust.color[1] * 0.7, profile.dust.color[2] * 0.7, profile.dust.color[3] * 0.72 } },
            },
        },
    })
end

local function chipEmitter(world, profile, name)
    local blood = profile.chips.blood
    return Burst.new(world, {
        name = name,
        texture = blood and 'shared://textures/droplet.png' or 'shared://textures/white.png',
        lifetime = blood and { 0.5, 1.1 } or { 0.5, 1.0 },
        speed = { 2 * profile.chips.speed, 7 * profile.chips.speed },
        startSize = blood and { 0.025, 0.07 } or { 0.035, 0.075 },
        spread = blood and 48 or 60,
        gravityScale = blood and 2.4 or 1, -- heavy drops: they arc and fall
        orientation = blood and 'Velocity' or 'Camera',
        maxParticles = 300,
        lightInfluence = 0,
        color = profile.chips.color,
        lifetimeBindings = {
            color = { { time = 0, value = profile.chips.color }, { time = 1, value = profile.chips.color } },
            transparency = { { time = 0, value = 0 }, { time = 0.8, value = 0 }, { time = 1, value = 1 } },
        },
    })
end

function Impacts.new(state)
    local world = state.world
    local self = setmetatable({ state = state, emitters = {}, ray = {}, rayFrom = {}, rayTo = {} }, Impacts)
    for name, profile in pairs(ImpactProfiles.list) do
        self.emitters[name] = {
            dust = dustEmitter(world, profile, 'Dust_' .. name),
            chips = chipEmitter(world, profile, 'Chips_' .. name),
        }
    end
    self.sparks = Burst.new(world, {
        name = 'ImpactSparks',
        texture = 'shared://textures/spark.png',
        blendMode = 'Add',
        orientation = 'Velocity',
        lifetime = { 0.2, 0.55 },
        speed = { 4, 14 },
        startSize = { 0.04, 0.09 },
        spread = 65,
        gravityScale = 0.8,
        maxParticles = 500,
        lifetimeBindings = {
            color = { { time = 0, value = { 1, 0.95, 0.6 } }, { time = 1, value = { 1, 0.3, 0.05 } } },
            transparency = { { time = 0, value = 0 }, { time = 0.6, value = 0.1 }, { time = 1, value = 1 } },
        },
    })
    local life = Config.effects.decalLife
    self.decals = {
        bullet = DecalPool.new(world, 'shared://textures/bulletHole.png', Config.effects.decalPool, life, 0.16),
        metal = DecalPool.new(world, 'shared://textures/bulletHoleMetal.png', 24, life, 0.16),
        blood = DecalPool.new(world, 'shared://textures/bloodSplat.png', 24, life * 1.6, 0.7),
    }
    self.solid = function(other)
        return other.canCollide and not other.isTrigger and other.node.bodyType == 'Static'
    end
    state.events:on('pelletHit', function(hit)
        self:onHit(hit)
    end)
    return self
end

-- The material name of whatever a node belongs to: a target's own material, else the Surface
-- attribute the arena builder put on its body, else concrete.
function Impacts:materialOf(hit)
    local target = hit.target
    if target then
        return target.kind.material
    end
    local node = hit.node
    while node do
        local surface = node.getAttribute and node:getAttribute('Surface')
        if surface then
            return surface
        end
        node = node.parent
    end
end

function Impacts:onHit(hit)
    local n, p = hit.normal, hit.position
    local material = self:materialOf(hit)
    local key = ImpactProfiles.list[material] and material or (ImpactProfiles.bySurface[material] or 'concrete')
    local profile, set = ImpactProfiles.list[key], self.emitters[key]
    local origin = { p[1] + n[1] * 0.03, p[2] + n[2] * 0.03, p[3] + n[3] * 0.03 }
    -- Flesh sprays along the pellet's flight (out the back), everything else along the normal.
    local d = hit.direction
    local spray = profile.chips.blood and { d[1] * 0.7 + n[1] * 0.3, d[2] * 0.7 + n[2] * 0.3, d[3] * 0.7 + n[3] * 0.3 } or n
    set.dust:burst(origin, spray, profile.dust.count)
    set.chips:burst(origin, spray, profile.chips.count)
    if profile.sparks.count > 0 then
        self.sparks:burst(origin, n, profile.sparks.count)
    end
    if profile.hole and not hit.target then
        self.decals[profile.hole]:place(p, n)
    end
    if profile.hole == 'blood' then
        self:splatter(p, d)
    end
    if profile.ricochet > 0 and math.random() < profile.ricochet then
        self.state.events:emit('ricochet', p)
    end
end

-- Blood continues past a flesh hit: find the wall or floor behind it and stain it.
function Impacts:splatter(position, direction)
    local from, to = self.rayFrom, self.rayTo
    for i = 1, 3 do
        from[i] = position[i] + direction[i] * 0.4
        to[i] = position[i] + direction[i] * 5
    end
    local hit = self.state.physics:raycast(from, to, self.solid, self.ray)
    if hit then
        self.decals.blood:place(hit.position, hit.normal, 0.6 + math.random() * 0.8)
    end
end

function Impacts:update(dt)
    for _, pool in pairs(self.decals) do
        pool:update(dt)
    end
end

function Impacts:release()
    for _, set in pairs(self.emitters) do
        set.dust:destroy()
        set.chips:destroy()
    end
    self.sparks:destroy()
    for _, pool in pairs(self.decals) do
        pool:release()
    end
end

return Impacts
