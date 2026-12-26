-- The shotgun in the player's hands. The model's three parts (Receiver, Pump, Trigger) hang under a
-- pivot node that is a child of the camera, so it always sits in the same place on the screen. All
-- motion is procedural: a handful of springs and blend factors, each fed by one cause (walking,
-- turning, firing, pumping, reloading, sprinting, landing), summed into one offset per frame.
-- To change how the gun feels, tune the numbers at the top.
local Viewmodel = { className = 'Viewmodel' }
Viewmodel.__index = Viewmodel

local HIP = { 0.2, -0.23, 0.52 } -- resting place in camera space (meters)
local ADS = { 0.0, -0.145, 0.42 } -- the same, aimed
local HIP_TURN = { 2, -4, 0 } -- resting rotation: pitch, yaw, roll degrees
local SPRINT_POSE = { -0.04, -0.12, -0.12, 38, -22, 12 } -- position offset then rotation offset
local RELOAD_POSE = { -0.1, -0.06, -0.06, -18, -26, 30 }
-- 1: the gun lags behind a turn (swings against it); -1: it leads (swings with it).
-- Turning the view does not swing the gun at all by default: it is fixed to the camera, which looked
-- wrong and inverted when it lagged. Set to 1 to let it trail a turn, -1 to let it lead (small).
local SWAY_SIGN = 0
local PUMP_TRAVEL = 0.075 -- how far the pump slides back, meters (model's local Z)

-- The importer may prefix part names with the model's name.
local function part(root, name)
    return root:find(name, true) or root:find('Shotgun.' .. name, true)
end

function Viewmodel.new(world, camera, events)
    local root, model = world:loadModel('shared://models/shotgun.glb', { name = 'Shotgun' })
    local rig = camera.rig
    local pivot = world:create('Node3D', { name = 'ViewmodelPivot', position = HIP }, rig)
    root.parent = pivot
    local self = setmetatable({
        world = world,
        camera = camera,
        events = events,
        pivot = pivot,
        rig = rig,
        root = root,
        receiver = part(root, 'Receiver'),
        pump = part(root, 'Pump'),
        trigger = part(root, 'Trigger'),
        pumpHome = nil,
        triggerHome = nil,
        recoil = Spring.new(220, 16), -- the kick back along the barrel
        recoilPitch = Spring.new(200, 14),
        swayX = Spring.new(90, 10),
        swayY = Spring.new(90, 10),
        swayYaw = Spring.new(70, 9),
        swayPitch = Spring.new(70, 9),
        bobX = 0,
        bobY = 0,
        dip = Spring.new(160, 13), -- vertical jolt from landing and loading
        time = 0,
        sprint = 0, -- blend factors 0..1
        reload = 0,
        pumpPhase = 0, -- 0..1 while the pump slides
        pumping = false,
        draw = 1, -- 1: hidden below the screen, 0: in the hands
        lastYaw = nil,
        lastPitch = nil,
        shake = 0, -- gun-only shake: jumps on shots and landings, decays fast
        shakeTime = 0,
        muzzleLocal = { 0.003, 0.028, 0.52 },
    }, Viewmodel)
    self.shell = part(root, 'Shell')
    if self.shell then
        self.shell.visible = false
    end
    for _, part in ipairs({ self.receiver, self.pump, self.trigger }) do
        if part then
            part.onTop = true
            part.castShadow = false
        end
    end
    -- Hit the parts' own names too, in case the importer added the instance name.
    self.pump = self.pump or root:find('Shotgun.Pump', true)
    self.pumpHome = self.pump and self.pump.position and { self.pump.position[1], self.pump.position[2], self.pump.position[3] }
    self.triggerHome = self.trigger and { self.trigger.position[1], self.trigger.position[2], self.trigger.position[3] }
    if os.getenv('SHOTGUN_DBGBOX') then
        world:create('Mesh3D', { shape = 'Box', size = { 0.15, 0.15, 0.4 }, color = { 1, 0, 0 }, lightInfluence = 0 }, pivot)
        world:create('Mesh3D', { shape = 'Box', size = { 0.5, 0.5, 0.5 }, color = { 0, 1, 0 }, lightInfluence = 0, position = { 0, 1.6, -13 } })
    end
    self.muzzle = world:create('Attachment3D', { name = 'Muzzle', position = self.muzzleLocal }, root)
    self.eject = world:create('Attachment3D', { name = 'EjectionPort', position = { 0.045, 0.035, 0.0 } }, root)

    events:on('shot', function()
        self.recoil:impulse(-4.2)
        self.recoilPitch:impulse(190)
        self.swayX:impulse((math.random() - 0.5) * 1.2)
        self.triggerPull = 1
        self.shake = math.min(1.4, self.shake + 1)
    end)
    events:on('pump', function()
        self.pumping, self.pumpPhase = true, 0
    end)
    events:on('shellLoaded', function()
        self.dip:impulse(-0.9)
    end)
    events:on('landed', function(speed)
        self.dip:impulse(-Mathx.clamp(speed / 10, 0, 1.4) * 2.4)
        self.shake = math.min(1.4, self.shake + Mathx.clamp(speed / 14, 0, 1))
    end)
    events:on('jumped', function()
        self.dip:impulse(1.5)
    end)
    self.triggerPull = 0
    return self
end

-- The world position of the muzzle and the ejection port (for flashes, tracers and casings).
function Viewmodel:muzzlePosition()
    return self.muzzle:getWorldPosition()
end

function Viewmodel:ejectPosition()
    return self.eject:getWorldPosition()
end

function Viewmodel:update(dt, weapon, body, command, look)
    self.time = self.time + dt
    -- Draw animation: the gun rises into view when the scene starts.
    self.draw = math.max(0, self.draw - dt * 2.2)

    -- Look sway: the gun lags behind the view and swings back.
    if self.lastYaw then
        local dyaw = Mathx.angleDelta(self.lastYaw, look.yaw)
        local dpitch = look.pitch - self.lastPitch
        self.swayYaw:impulse(-dyaw * 5.5 * SWAY_SIGN)
        self.swayPitch:impulse(dpitch * 5.5 * SWAY_SIGN)
        self.swayX:impulse(-dyaw * 0.09 * SWAY_SIGN)
        self.swayY:impulse(dpitch * 0.09 * SWAY_SIGN)
    end
    self.lastYaw, self.lastPitch = look.yaw, look.pitch
    for _, spring in ipairs({ self.recoil, self.recoilPitch, self.swayX, self.swayY, self.swayYaw, self.swayPitch, self.dip }) do
        spring:update(dt)
    end

    -- Blend factors toward their targets.
    local sprintTarget = (body.sprinting and body.onGround and body.horizontalSpeed > 6 and weapon.state == 'ready') and 1 or 0
    self.sprint = self.sprint + (sprintTarget - self.sprint) * Mathx.damp(9, dt)
    local reloading = weapon.state == 'reloadStart' or weapon.state == 'loading'
    self.reload = self.reload + ((reloading and 1 or 0) - self.reload) * Mathx.damp(10, dt)

    -- Walk bob: the same phase as the camera, so the hands and the head move together.
    local walk = Mathx.clamp((body.onGround and body.horizontalSpeed or 0) / Config.player.walkSpeed, 0, 1.4)
    local phase = self.camera.bobPhase
    local bobTarget = walk
    self.bobY = self.bobY + (bobTarget - self.bobY) * Mathx.damp(8, dt)
    local breathe = math.sin(self.time * 1.7) * 0.0025

    -- Aiming down the sights: the gun slides to the middle of the screen, almost without sway.
    local ads = self.camera.ads
    local calm = 1 - ads * 0.65
    local px = HIP[1] + (ADS[1] - HIP[1]) * ads + self.swayX.value * calm + math.cos(phase) * 0.011 * self.bobY
    local py = HIP[2] + (ADS[2] - HIP[2]) * ads + self.swayY.value * calm + breathe - math.abs(math.sin(phase)) * 0.016 * self.bobY + self.dip.value * 0.012
    local pz = HIP[3] + (ADS[3] - HIP[3]) * ads + self.recoil.value * 0.05
    local pitch = HIP_TURN[1] * (1 - ads) - self.recoilPitch.value * 0.1 + self.swayPitch.value * 0.1
    local yaw = HIP_TURN[2] * (1 - ads) + self.swayYaw.value * 0.1
    local roll = HIP_TURN[3] + command.moveX * -2.5 + math.sin(phase) * 0.8 * self.bobY

    -- Shake: fast noise on position and rotation, strongest right after a shot or a landing, and a
    -- steady tremble while sprinting.
    self.shake = math.max(0, self.shake - dt * 5.5)
    self.shakeTime = self.shakeTime + dt
    local amount = self.shake * self.shake + self.sprint * 0.06
    local t = self.shakeTime * 38
    px = px + math.sin(t * 1.1) * 0.006 * amount
    py = py + math.sin(t * 1.7 + 2) * 0.006 * amount
    pz = pz + math.sin(t * 0.9 + 5) * 0.004 * amount
    pitch = pitch + math.sin(t * 1.3 + 1) * 1.6 * amount
    yaw = yaw + math.sin(t * 1.9 + 4) * 1.4 * amount
    roll = roll + math.sin(t * 1.5 + 3) * 2.2 * amount

    local s, r = self.sprint, self.reload
    px = px + SPRINT_POSE[1] * s + RELOAD_POSE[1] * r
    py = py + SPRINT_POSE[2] * s + RELOAD_POSE[2] * r - self.draw * 0.5
    pz = pz + SPRINT_POSE[3] * s + RELOAD_POSE[3] * r
    pitch = pitch + SPRINT_POSE[4] * s + RELOAD_POSE[4] * r + self.draw * 40
    yaw = yaw + SPRINT_POSE[5] * s + RELOAD_POSE[5] * r
    roll = roll + SPRINT_POSE[6] * s + RELOAD_POSE[6] * r

    self.pivot.position = { px, py, pz }
    self.pivot.rotation = { -pitch, yaw, roll }

    -- The pump slides back and forward along the barrel during the pump cycle.
    if self.pump and self.pumpHome then
        local slide = 0
        if self.pumping then
            self.pumpPhase = self.pumpPhase + dt / (Config.shotgun.pumpTime * 0.45)
            if self.pumpPhase >= 1 then
                self.pumping, self.pumpPhase = false, 0
            else
                -- Out fast, back a little slower.
                local x = self.pumpPhase
                slide = x < 0.5 and Mathx.smoothstep(0, 0.5, x) or 1 - Mathx.smoothstep(0.5, 1, x)
            end
        elseif weapon.state == 'loading' then
            -- A little nudge for every shell that goes in.
            slide = 0
        end
        self.pump.position = {
            self.pumpHome[1],
            self.pumpHome[2],
            self.pumpHome[3] - slide * PUMP_TRAVEL,
        }
        self.pumpSlide = slide
    end
    if self.trigger and self.triggerHome then
        self.triggerPull = math.max(0, self.triggerPull - dt * 7)
        self.trigger.rotation = { self.triggerPull * 22, 0, 0 }
    end
end

return Viewmodel
