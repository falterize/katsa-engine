-- Physical pellets in the style of Roblox's FastCast. A `shot` event launches one projectile per
-- pellet; every frame each projectile advances with its own velocity and gravity, and the segment
-- it travelled (previous position to new position) is ray cast against the physics world. A hit
-- emits `pelletHit`, a pellet that flew out of range or time emits `pelletMiss`; while it flies it
-- is visible to effects as `pellet` tables (`position`, `velocity`, `alive`). Because the result is
-- decided only here and announced by events, a server can run this class and clients just play the
-- events, and a pellet that takes time to arrive is the same for everyone.
--
-- Events: pelletLaunched(pellet), pelletHit(hit), pelletMiss(miss), shotResolved(shot, hits, damage)
local Combat = { className = 'Combat' }
Combat.__index = Combat

function Combat.new(physics, events, ignore)
    local self = setmetatable({
        physics = physics,
        events = events,
        ignore = ignore, -- a physics object that rays pass through (the shooter's own body)
        pellets = {},
        from = {},
        to = {},
        hit = {},
    }, Combat)
    self.filter = function(other)
        return other ~= ignore and other.canCollide and not other.isTrigger
    end
    events:on('shot', function(shot)
        self:launch(shot)
    end)
    return self
end

-- Starts one pellet per direction of the shot.
function Combat:launch(shot)
    local cfg = Config.shotgun
    local origin = shot.origin
    shot.pending, shot.hits, shot.damage = #shot.directions, 0, 0
    for i, direction in ipairs(shot.directions) do
        local pellet = {
            shot = shot,
            index = i,
            alive = true,
            position = { origin[1], origin[2], origin[3] },
            velocity = { direction[1] * cfg.pelletSpeed, direction[2] * cfg.pelletSpeed, direction[3] * cfg.pelletSpeed },
            start = { origin[1], origin[2], origin[3] },
            travelled = 0,
            life = cfg.range / cfg.pelletSpeed * 1.25,
            damage = cfg.pelletDamage,
        }
        self.pellets[#self.pellets + 1] = pellet
        self.events:emit('pelletLaunched', pellet)
    end
end

local function finish(self, pellet)
    pellet.alive = false
    local shot = pellet.shot
    shot.pending = shot.pending - 1
    if shot.pending == 0 then
        self.events:emit('shotResolved', shot, shot.hits, shot.damage)
    end
end

-- Advances one pellet by `step` seconds. Returns true while it still flies.
function Combat:advance(pellet, step)
    local cfg = Config.shotgun
    local p, v = pellet.position, pellet.velocity
    local from, to = self.from, self.to
    from[1], from[2], from[3] = p[1], p[2], p[3]
    -- Semi-implicit step: gravity first, then the move with the average velocity.
    local vy = v[2] - cfg.pelletGravity * step
    to[1] = p[1] + v[1] * step
    to[2] = p[2] + (v[2] + vy) * 0.5 * step
    to[3] = p[3] + v[3] * step
    v[2] = vy
    local hit = self.physics:raycast(from, to, self.filter, self.hit)
    if hit then
        local shot = pellet.shot
        local length = math.sqrt(v[1] ^ 2 + v[2] ^ 2 + v[3] ^ 2)
        local direction = { v[1] / length, v[2] / length, v[3] / length }
        p[1], p[2], p[3] = hit.position[1], hit.position[2], hit.position[3]
        shot.hits, shot.damage = shot.hits + 1, shot.damage + pellet.damage
        local distance = pellet.travelled + hit.fraction * math.sqrt((to[1] - from[1]) ^ 2 + (to[2] - from[2]) ^ 2 + (to[3] - from[3]) ^ 2)
        finish(self, pellet)
        self.events:emit('pelletHit', {
            shot = shot,
            pellet = pellet,
            index = pellet.index,
            node = hit.node,
            position = { hit.position[1], hit.position[2], hit.position[3] },
            normal = { hit.normal[1], hit.normal[2], hit.normal[3] },
            direction = direction,
            distance = distance,
            damage = pellet.damage,
        })
        return false
    end
    pellet.travelled = pellet.travelled + math.sqrt((to[1] - from[1]) ^ 2 + (to[2] - from[2]) ^ 2 + (to[3] - from[3]) ^ 2)
    p[1], p[2], p[3] = to[1], to[2], to[3]
    pellet.life = pellet.life - step
    if pellet.life <= 0 or pellet.travelled >= cfg.range or p[2] < -50 then
        finish(self, pellet)
        self.events:emit('pelletMiss', {
            shot = pellet.shot,
            pellet = pellet,
            index = pellet.index,
            position = { p[1], p[2], p[3] },
            distance = pellet.travelled,
        })
        return false
    end
    return true
end

function Combat:update(dt)
    local maxStep = Config.shotgun.pelletStep
    local pellets = self.pellets
    local count = #pellets
    local write = 0
    for i = 1, count do
        local pellet = pellets[i]
        local remaining, flying = dt, true
        while remaining > 0 and flying do
            local step = math.min(remaining, maxStep)
            flying = self:advance(pellet, step)
            remaining = remaining - step
        end
        if flying then
            write = write + 1
            pellets[write] = pellet
        end
    end
    for i = write + 1, count do
        pellets[i] = nil
    end
end

return Combat
