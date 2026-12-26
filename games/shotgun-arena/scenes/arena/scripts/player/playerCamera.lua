-- The first-person camera. Places the eye on the body and adds everything that makes movement feel
-- alive, each as its own small layer that can be tuned or removed:
--   * head bob while walking and a dip when landing,
--   * lean (roll) when strafing,
--   * recoil: springs that kick the aim up and settle back,
--   * trauma-based shake (the louder the event, the stronger and faster the shake),
--   * field of view that widens when sprinting and kicks on every shot.
-- `aimYaw` / `aimPitch` give the direction the weapon fires in: the look plus the recoil, without
-- the cosmetic bob and shake.
local PlayerCamera = { className = 'PlayerCamera' }
PlayerCamera.__index = PlayerCamera

function PlayerCamera.new(world, events)
    local cfg = Config.camera
    local camera = world:create('Camera3D', {
        name = 'PlayerCamera',
        fov = cfg.baseFov,
        near = cfg.near,
        far = cfg.far,
        drawDistance = cfg.far,
    })
    world.currentCamera = camera
    -- Children of a Camera3D are not drawn, so everything that rides on the view (the gun, the torch,
    -- the muzzle light) hangs under this plain node, which copies the camera every frame.
    local rig = world:create('Node3D', { name = 'CameraRig' })
    local self = setmetatable({
        node = camera,
        rig = rig,
        ads = 0, -- 0..1, how far the sights are up
        world = world,
        events = events,
        eye = {},
        recoilPitch = Spring.new(90, 11),
        recoilYaw = Spring.new(90, 11),
        landing = Spring.new(160, 14), -- vertical dip, meters
        lean = Spring.new(80, 12), -- roll, degrees
        fovKick = Spring.new(140, 13), -- extra degrees of field of view
        fovSprint = 0,
        bob = 0,
        bobAmount = 0,
        bobSpeed = 0, -- the walking speed, smoothed
        bobPhase = 0, -- advances every frame (not every physics step), so the bob never steps
        trauma = 0,
        time = 0,
        yaw = 0,
        pitch = 0,
        shakeYaw = 0,
        shakePitch = 0,
        shakeRoll = 0,
        fov = cfg.baseFov,
    }, PlayerCamera)
    events:on('landed', function(speed)
        local strength = Mathx.clamp(speed / 14, 0, 1)
        self.landing:impulse(-strength * 3.2)
        self.fovKick:impulse(-strength * 40)
        self:addTrauma(strength * Config.effects.landTrauma * 1.5)
    end)
    events:on('jumped', function()
        self.landing:impulse(0.8)
        self.fovKick:impulse(30)
    end)
    return self
end

-- Kicks the aim up by `pitch` degrees and sideways by `yaw`; the springs bring it back.
function PlayerCamera:recoil(pitch, yaw)
    self.recoilPitch:impulse(pitch * 11)
    self.recoilYaw:impulse(yaw * 11)
end

function PlayerCamera:addTrauma(amount)
    self.trauma = math.min(1, self.trauma + amount)
end

function PlayerCamera:kickFov(degrees)
    self.fovKick:impulse(degrees * 12)
end

function PlayerCamera:aimYaw()
    return self.yaw + self.recoilYaw.value
end

function PlayerCamera:aimPitch()
    return self.pitch + self.recoilPitch.value
end

-- Smooth pseudo noise in -1..1 from a few sines.
local function noise(t, seed)
    return (math.sin(t * 1.0 + seed) + math.sin(t * 2.3 + seed * 1.7) * 0.5 + math.sin(t * 4.1 + seed * 0.3) * 0.25)
        / 1.75
end

-- Camera3D and Node3D count angles the opposite way (measured in dev/scripts/xform.lua: under a parent
-- turned by yaw +90 a child offset along +Z lands on -X, and +90 pitch points it down, while the
-- camera turns right and up for the same numbers). The rig is a Node3D that must follow the view, so it
-- gets the angles negated; everything that hangs on it (gun, lights) then sits where the eye looks.
function PlayerCamera:syncRig(position, rotation)
    self.rig.position = position
    self.rig.rotation = { -rotation[1], -rotation[2], -rotation[3] }
end

function PlayerCamera:update(dt, body, command, look)
    local cfg = Config.camera
    self.time = self.time + dt
    self.yaw, self.pitch = look.yaw, look.pitch
    self.recoilPitch:update(dt)
    self.recoilYaw:update(dt)
    self.landing:update(dt)
    self.fovKick:update(dt)

    -- Head bob: strength follows the speed, phase follows the distance walked.
    local moving = body.onGround and body.horizontalSpeed or 0
    self.bobAmount = self.bobAmount + (Mathx.clamp(moving / Config.player.walkSpeed, 0, 1.4) - self.bobAmount)
        * Mathx.damp(10, dt)
    -- The phase runs on frame time. Reading the distance the physics has walked made the bob (and
    -- the gun that follows it) change in 60 Hz steps, which shows as a stutter above 60 fps.
    self.bobSpeed = self.bobSpeed + (moving - self.bobSpeed) * Mathx.damp(10, dt)
    self.bobPhase = self.bobPhase + self.bobSpeed * dt * cfg.bobFrequency * math.pi * 2
    self.bob = self.bobPhase
    local bobScale = 1 - self.ads * 0.7
    local bobY = math.abs(math.sin(self.bob)) * cfg.bobAmplitude * self.bobAmount * bobScale
    local bobX = math.cos(self.bob) * cfg.bobAmplitude * 0.5 * self.bobAmount

    -- Strafe lean: the roll spring is pulled toward the sideways speed.
    local strafe = command.moveX * (body.sprinting and 1.3 or 1)
    self.lean.target = -strafe * cfg.swayTilt
    self.lean:update(dt)

    -- Trauma shake.
    self.trauma = math.max(0, self.trauma - Config.effects.shakeDecay * dt)
    local shake = self.trauma * self.trauma
    local t = self.time * 22
    self.shakeYaw = noise(t, 1.3) * shake * 2.2
    self.shakePitch = noise(t, 5.1) * shake * 2.2
    self.shakeRoll = noise(t, 9.7) * shake * 3.0

    -- Field of view: wider when sprinting, plus the springy kick of shots and landings.
    local target = (body.sprinting and body.horizontalSpeed > 6) and cfg.sprintFov or 0
    self.fovSprint = self.fovSprint + (target - self.fovSprint) * Mathx.damp(7, dt)
    local aiming = command.aim and 1 or 0
    self.ads = self.ads + (aiming - self.ads) * Mathx.damp(12, dt)
    self.fov = (cfg.baseFov + self.fovSprint) + (cfg.adsFov - cfg.baseFov - self.fovSprint) * self.ads + self.fovKick.value

    local eye = body:eyePosition(self.eye)
    local yaw = math.rad(self:aimYaw())
    -- The bob sways sideways along the camera's right.
    eye[1] = eye[1] + math.cos(yaw) * bobX
    eye[3] = eye[3] - math.sin(yaw) * bobX
    eye[2] = eye[2] + bobY - cfg.bobAmplitude * self.bobAmount + self.landing.value
    local node = self.node
    node.position = eye
    node.rotation = {
        self:aimPitch() + self.shakePitch,
        self:aimYaw() + self.shakeYaw,
        self.lean.value + self.shakeRoll,
    }
    node.fov = self.fov
    self:syncRig(node.position, node.rotation)
end

return PlayerCamera
