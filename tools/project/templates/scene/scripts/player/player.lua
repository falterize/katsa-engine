-- The player: a capsule body that walks, runs and jumps. It moves through its velocity, once per
-- fixed physics step: short rays under the feet find the ground, the speed changes toward the
-- wanted one, and a jump sets the upward speed. The look (a capsule with a visor) turns toward
-- where the player walks; the body itself never rotates.
local Player = { className = 'Player' }
Player.__index = Player

local HEIGHT, RADIUS = 1.8, 0.4 -- the capsule, in meters
local WALK_SPEED, RUN_SPEED = 6, 10 -- meters per second
local JUMP_SPEED = 8 -- upward speed of a jump, meters per second
local ACCELERATION, AIR_ACCELERATION = 60, 20 -- speed change per second on the ground, in the air
local MAX_SLOPE = 50 -- the steepest walkable slope, in degrees
local GROUND_TOLERANCE = 0.2 -- how far below the feet still counts as ground
local RISE_SPEED = 0.5 -- rising faster than this, the player is leaving the ground (a jump)
local COYOTE_TIME = 0.1 -- seconds after leaving a ledge in which a jump still works
local JUMP_BUFFER = 0.12 -- seconds a jump press is remembered before landing
local TURN_SPEED = 12 -- how fast the look turns toward the walking direction
local SPAWN = { 0, 2, 0 } -- where the player starts and returns to after a fall
local FALL_LIMIT = -20 -- below this height the player falls back to SPAWN

-- The ground rays start at the middle of the feet and at four points around it.
local PROBES = { { 0, 0 }, { -0.5, 0 }, { 0.5, 0 }, { 0, -0.5 }, { 0, 0.5 } }
local MIN_GROUND_NORMAL = math.cos(math.rad(MAX_SLOPE))

local function approach(current, target, delta)
    if current < target then
        return math.min(target, current + delta)
    end
    return math.max(target, current - delta)
end

function Player.new(world, physics)
    local size = { RADIUS * 2, HEIGHT, RADIUS * 2 }
    -- No tipping over (rotationFactor 0), no friction against walls, never asleep.
    local body = world:create('Body3D', {
        name = 'Player',
        position = SPAWN,
        rotationFactor = { 0, 0, 0 },
        friction = 0,
        autoSleep = false,
    })
    world:create('Collider3D', { name = 'PlayerCollider', shape = 'Capsule', size = size }, body)
    local look = world:create('Mesh3D', {
        name = 'PlayerLook',
        shape = 'Capsule',
        size = size,
        color = { 0.95, 0.35, 0.3 },
        castShadow = true,
    }, body)
    -- The visor shows where the player faces (+Z is forward).
    world:create('Mesh3D', {
        name = 'PlayerVisor',
        shape = 'Box',
        size = { 0.5, 0.18, 0.2 },
        position = { 0, 0.5, RADIUS - 0.05 },
        color = { 0.15, 0.2, 0.3 },
    }, look)
    local self = setmetatable({
        body = body,
        look = look,
        physics = physics,
        moveX = 0,
        moveZ = 0,
        speed = WALK_SPEED,
        yaw = 0,
        grounded = false,
        sinceGrounded = math.huge,
        jumpTime = 0,
        velocity = {},
        rayStart = {},
        rayEnd = {},
        hit = {},
    }, Player)
    -- The rays see every solid body but the player's own.
    self.solid = function(other)
        return other ~= body.physics and other.canCollide
    end
    -- The player moves once per fixed physics step, so it plays the same at any frame rate.
    physics.beforeStep = function(_, stepTime)
        self:step(stepTime)
    end
    return self
end

-- Takes what the controls read this frame. Their `move` is relative to the camera (x to the right,
-- y forward); `yaw` is the camera's yaw in degrees (positive turns left, like any Node3D).
function Player:update(dt, controls, yaw)
    local x, z = controls.move[1], controls.move[2]
    local cos, sin = math.cos(math.rad(yaw)), math.sin(math.rad(yaw))
    -- The camera's right is (cos, sin) and its forward (-sin, cos) in X and Z.
    self.moveX, self.moveZ = x * cos - z * sin, x * sin + z * cos
    self.speed = controls.sprint and RUN_SPEED or WALK_SPEED
    if controls.jump then
        self.jumpTime = JUMP_BUFFER
    end
    self:face(dt)
    if self.body.position[2] < FALL_LIMIT then
        self:respawn()
    end
end

-- True when a ray straight down from (x, z) meets walkable ground within reach of the feet.
function Player:groundAt(x, foot, z)
    self.rayStart[1], self.rayStart[2], self.rayStart[3] = x, foot + RADIUS, z
    self.rayEnd[1], self.rayEnd[2], self.rayEnd[3] = x, foot - GROUND_TOLERANCE, z
    local hit = self.physics:raycast(self.rayStart, self.rayEnd, self.solid, self.hit)
    return hit ~= nil and hit.normal[2] >= MIN_GROUND_NORMAL
end

-- One physics step: find the ground, change the speed toward the wanted one, jump.
function Player:step(dt)
    local body = self.body.physics
    local p, v = self.body.position, body:getVelocity(self.velocity)
    self.grounded = false
    if v[2] < RISE_SPEED then
        local foot = p[2] - HEIGHT / 2
        for _, probe in ipairs(PROBES) do
            if self:groundAt(p[1] + probe[1] * RADIUS, foot, p[3] + probe[2] * RADIUS) then
                self.grounded = true
                break
            end
        end
    end
    self.sinceGrounded = self.grounded and 0 or self.sinceGrounded + dt
    local length = math.max(1, math.sqrt(self.moveX ^ 2 + self.moveZ ^ 2))
    local change = (self.grounded and ACCELERATION or AIR_ACCELERATION) * dt
    v[1] = approach(v[1], self.moveX / length * self.speed, change)
    v[3] = approach(v[3], self.moveZ / length * self.speed, change)
    if self.jumpTime > 0 and self.sinceGrounded <= COYOTE_TIME then
        v[2], self.jumpTime, self.sinceGrounded = JUMP_SPEED, 0, math.huge
        self.grounded = false
    end
    self.jumpTime = math.max(0, self.jumpTime - dt)
    body:setVelocity(v)
end

-- Turns the look toward the direction the player walks in.
function Player:face(dt)
    local v = self.velocity
    if (v[1] or 0) ^ 2 + (v[3] or 0) ^ 2 < 0.25 then
        return
    end
    -- The yaw whose forward (-sin, cos) points along the velocity.
    local target = math.deg(math.atan2(-v[1], v[3]))
    local turn = (target - self.yaw + 180) % 360 - 180
    self.yaw = self.yaw + turn * math.min(1, TURN_SPEED * dt)
    self.look.rotation = { 0, self.yaw, 0 }
end

-- Puts the player back at the start, standing still.
function Player:respawn()
    self.body.physics:teleport(SPAWN)
    self.body.physics:setVelocity({ 0, 0, 0 })
end

return Player
