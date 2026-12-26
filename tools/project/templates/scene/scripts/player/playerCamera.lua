-- The camera behind the player. It circles the player at `distance`: `look` turns it, `zoom` moves
-- it nearer or farther, and a wall between the player and the camera pulls it in front of the wall.
-- `yaw` and `pitch` are in degrees, the rotation of every Node3D: yaw 0 looks along +Z, a positive yaw
-- turns left and a positive pitch looks down.
local PlayerCamera = { className = 'PlayerCamera' }
PlayerCamera.__index = PlayerCamera

local TARGET_HEIGHT = 0.8 -- the point the camera looks at, above the middle of the player
local MIN_PITCH, MAX_PITCH = -35, 75
local MIN_DISTANCE, MAX_DISTANCE = 2.5, 14
local FOLLOW = 18 -- how fast the camera catches up with the player (higher is tighter)
local WALL_MARGIN = 0.25 -- how far the camera stays in front of a wall

function PlayerCamera.new(world, physics, target)
    local camera = world:create('Camera3D', { name = 'PlayerCamera', fov = 70 })
    world.currentCamera = camera
    local self = setmetatable({
        camera = camera,
        physics = physics,
        target = target,
        yaw = 0,
        pitch = 20,
        distance = 7,
        focus = target:getRenderWorldPosition(),
        from = {},
        to = {},
        hit = {},
    }, PlayerCamera)
    self.focus[2] = self.focus[2] + TARGET_HEIGHT
    -- Walls are solid bodies; the player and trigger zones are not.
    self.solid = function(other)
        return other ~= target.physics and other.canCollide and not other.isTrigger
    end
    self:update(0)
    return self
end

-- Turns the camera by dx degrees to the right and dy degrees down.
function PlayerCamera:look(dx, dy)
    self.yaw = (self.yaw - dx) % 360
    self.pitch = math.max(MIN_PITCH, math.min(MAX_PITCH, self.pitch + dy))
end

-- Moves the camera `meters` farther (negative: nearer).
function PlayerCamera:zoom(meters)
    self.distance = math.max(MIN_DISTANCE, math.min(MAX_DISTANCE, self.distance + meters))
end

-- Places the camera for this frame, after the physics moved the player.
function PlayerCamera:update(dt)
    local position = self.target:getRenderWorldPosition(self.to)
    local follow = 1 - math.exp(-FOLLOW * dt)
    local focus = self.focus
    focus[1] = focus[1] + (position[1] - focus[1]) * follow
    focus[2] = focus[2] + (position[2] + TARGET_HEIGHT - focus[2]) * follow
    focus[3] = focus[3] + (position[3] - focus[3]) * follow
    -- The direction the camera looks, and the spot `distance` behind the focus along it.
    local yaw, pitch = math.rad(self.yaw), math.rad(self.pitch)
    local forward = {
        -math.cos(pitch) * math.sin(yaw),
        -math.sin(pitch),
        math.cos(pitch) * math.cos(yaw),
    }
    local distance = self.distance
    for i = 1, 3 do
        self.from[i] = focus[i]
        self.to[i] = focus[i] - forward[i] * distance
    end
    local hit = self.physics:raycast(self.from, self.to, self.solid, self.hit)
    if hit then
        distance = math.max(0, distance * hit.fraction - WALL_MARGIN)
    end
    self.camera.position = {
        focus[1] - forward[1] * distance,
        focus[2] - forward[2] * distance,
        focus[3] - forward[3] * distance,
    }
    self.camera.rotation = { self.pitch, self.yaw, 0 }
end

return PlayerCamera
