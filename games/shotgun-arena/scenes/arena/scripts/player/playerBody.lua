-- The physical player: a capsule that walks, sprints and jumps from a PlayerCommand. It moves
-- through its velocity once per fixed physics step (short rays under the feet find the ground, the
-- speed approaches the wanted one, a jump sets the upward speed), so it plays the same at any frame
-- rate. It owns no camera and no weapon: other modules read its state (`grounded`, `speed`) and
-- listen to its events (`jumped`, `landed`, `footstep`).
local PlayerBody = { className = 'PlayerBody' }
PlayerBody.__index = PlayerBody

local PROBES = { { 0, 0 }, { -0.7, 0 }, { 0.7, 0 }, { 0, -0.7 }, { 0, 0.7 } }

function PlayerBody.new(world, physics, events, name)
    local cfg = Config.player
    local size = { cfg.radius * 2, cfg.height, cfg.radius * 2 }
    -- No tipping over (rotationFactor 0), no friction against walls, never asleep.
    local body = world:create('Body3D', {
        name = name or 'Player',
        position = cfg.spawn,
        rotationFactor = { 0, 0, 0 },
        friction = 0,
        autoSleep = false,
        bullet = true,
    })
    world:create('Collider3D', { name = 'PlayerCollider', shape = 'Capsule', size = size }, body)
    local self = setmetatable({
        node = body,
        physics = physics,
        events = events,
        wishX = 0,
        wishZ = 0,
        sprinting = false,
        grounded = false,
        onGround = false, -- `grounded` with a 0.12 s grace, for animation (a probe can miss for one step)
        wasGrounded = false,
        sinceGrounded = math.huge,
        jumpBuffer = 0,
        fallSpeed = 0,
        distance = 0, -- meters walked on the ground, drives bob and footsteps
        stepAccumulator = 0,
        horizontalSpeed = 0,
        velocity = {},
        rayStart = {},
        rayEnd = {},
        hit = {},
    }, PlayerBody)
    -- The ground rays see every solid body but the player's own.
    self.solid = function(other)
        return other ~= body.physics and other.canCollide and not other.isTrigger
    end
    physics.beforeStep = function(_, stepTime)
        self:step(stepTime)
    end
    return self
end

-- Takes the command of this frame: the wanted direction (turned by the yaw) and button presses.
function PlayerBody:applyCommand(command)
    local yaw = math.rad(command.yaw)
    local cos, sin = math.cos(yaw), math.sin(yaw)
    local x, z = command.moveX, command.moveZ
    -- Forward is where the player looks, right is 90 degrees clockwise from it.
    self.wishX = z * sin + x * cos
    self.wishZ = z * cos - x * sin
    self.aiming = command.aim
    self.sprinting = command.sprint and z > 0.1 and not command.aim
    if command.jump then
        self.jumpBuffer = Config.player.jumpBuffer
    end
    if self.node.position[2] < Config.player.fallLimit then
        self:respawn()
    end
end

local function groundAt(self, x, foot, z)
    local cfg = Config.player
    self.rayStart[1], self.rayStart[2], self.rayStart[3] = x, foot + cfg.radius, z
    self.rayEnd[1], self.rayEnd[2], self.rayEnd[3] = x, foot - cfg.groundTolerance, z
    local hit = self.physics:raycast(self.rayStart, self.rayEnd, self.solid, self.hit)
    return hit ~= nil and hit.normal[2] >= math.cos(math.rad(cfg.maxSlope))
end

-- One physics step.
function PlayerBody:step(dt)
    local cfg = Config.player
    local body = self.node.physics
    local p, v = self.node.position, body:getVelocity(self.velocity)
    self.grounded = false
    if v[2] < 0.6 then
        local foot = p[2] - cfg.height / 2
        for _, probe in ipairs(PROBES) do
            if groundAt(self, p[1] + probe[1] * cfg.radius, foot, p[3] + probe[2] * cfg.radius) then
                self.grounded = true
                break
            end
        end
    end
    if self.grounded and not self.wasGrounded then
        self.events:emit('landed', math.max(0, -self.fallSpeed))
    end
    self.wasGrounded = self.grounded
    if not self.grounded then
        self.fallSpeed = v[2]
    else
        self.fallSpeed = 0
    end
    self.sinceGrounded = self.grounded and 0 or self.sinceGrounded + dt
    self.onGround = self.sinceGrounded < 0.12

    local length = math.max(1, math.sqrt(self.wishX ^ 2 + self.wishZ ^ 2))
    local top = self.sprinting and cfg.sprintSpeed or cfg.walkSpeed
    if self.aiming then
        top = top * 0.6
    end
    local change = (self.grounded and cfg.groundAcceleration or cfg.airAcceleration) * dt
    v[1] = Mathx.approach(v[1], self.wishX / length * top, change)
    v[3] = Mathx.approach(v[3], self.wishZ / length * top, change)

    if self.jumpBuffer > 0 and self.sinceGrounded <= cfg.coyoteTime then
        v[2], self.jumpBuffer, self.sinceGrounded = cfg.jumpSpeed, 0, math.huge
        self.grounded, self.wasGrounded = false, false
        self.events:emit('jumped')
    end
    self.jumpBuffer = math.max(0, self.jumpBuffer - dt)
    body:setVelocity(v)

    self.horizontalSpeed = math.sqrt(v[1] ^ 2 + v[3] ^ 2)
    if self.grounded then
        self.distance = self.distance + self.horizontalSpeed * dt
        self.stepAccumulator = self.stepAccumulator + self.horizontalSpeed * dt
        local stride = self.sprinting and 2.6 or 2.1
        if self.stepAccumulator >= stride then
            self.stepAccumulator = self.stepAccumulator - stride
            self.events:emit('footstep', self.sprinting)
        end
    end
end

-- Where the eyes are this frame, from the drawn pose (so the view does not shake against the
-- interpolated body). Fills `out`.
function PlayerBody:eyePosition(out)
    local p = self.node:getRenderWorldPosition(out)
    p[2] = p[2] - Config.player.height / 2 + Config.player.eyeHeight
    return p
end

-- The exact pose of the last physics step, for game logic (rays, spawning).
function PlayerBody:position()
    return self.node.position
end

function PlayerBody:respawn()
    local spawn = Config.player.spawn
    self.node.physics:teleport(spawn)
    self.node.physics:setVelocity({ 0, 0, 0 })
    self.events:emit('respawned')
end

return PlayerBody
