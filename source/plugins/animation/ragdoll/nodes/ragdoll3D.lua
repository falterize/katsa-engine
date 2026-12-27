-- Ragdoll3D: turns the humanoid model it sits under into a physical ragdoll and back. Place it
-- under a model instance (the node `Models.instantiate` returns); the scene needs
-- `plugins = { ragdoll = true }` and a Physics3D world.
--
--   local ragdoll = world:create('Ragdoll3D', { source = characterBody }, modelRoot)
--   ragdoll.active = true          -- capsules per limb take over the animated pose
--   ragdoll:getBody('Hips')        -- the Body3D of a segment; follow it with a camera
--   ragdoll.active = false         -- the animation drives the skeleton again
local Humanoid = require('../humanoid')
local Rig = require('../rig')
local ModelNode = require('../../ik.modelNode')
local Skeleton = require('../../ik.core.skeleton')

local Definition = {
    base = 'Node',
    properties = {
        active = {
            default = false,
        },
        rig = {
            default = 'Humanoid',
            options = { 'Humanoid' },
        },
        source = {
            default = nil,
            kind = 'node',
            nodeClass = 'Body3D',
        },
        density = { default = 1, min = 0.01 },
        friction = { default = 0.8, min = 0, max = 4 },
        damping = {
            default = 0.15,
            min = 0,
            max = 10,
        },
        thickness = {
            default = 0.22,
            min = 0.05,
            max = 0.5,
        },
        jointLimit = {
            default = 55,
            min = 0,
            max = 180,
        },
        priority = {
            default = 100,
        },
        status = {
            default = '',
            readOnly = true,
        },
    },
}

function Definition.initialize(self)
    self.status = ''
end

local function velocityOf(source)
    if source and source.physics and not source.destroyed then
        return source.physics:getVelocity({})
    end
end

-- Builds the bodies from the pose the skeleton has now.
function Definition:_start()
    local model = ModelNode.modelOf(self)
    local layout, message = Humanoid.resolve(model)
    if not layout then
        self.status = message
        self.active = false
        return
    end
    self._skeleton = Skeleton.new(model)
    self._rig = Rig.build(self, self._skeleton, layout, {
        density = self.density,
        friction = self.friction,
        damping = self.damping,
        thickness = self.thickness,
        limit = self.jointLimit,
        velocity = velocityOf(self.source),
    })
    self.status = ''
end

function Definition:_stop()
    self._rig:destroy()
    self._rig, self._skeleton = nil, nil
end

-- Connects the ragdoll to its model and keeps the bodies and joints in step every frame.
function Definition:update()
    -- The model can be instantiated after this node: keep looking until it is there.
    if not ModelNode.connect(self) then
        return
    end
    if self.active and not self._rig then
        self:_start()
    elseif not self.active and self._rig then
        self:_stop()
    end
end

-- Called by the Animator after sampling the pose.
function Definition:process()
    if self._rig then
        self._rig:drive(self._skeleton)
    end
end

-- The Body3D of a segment ('Hips', 'Chest', 'Head', 'UpperArmL', 'ShinR', ...), or nil while the
-- ragdoll is off.
function Definition:getBody(name)
    return self._rig and self._rig:getBody(name)
end

return Definition
