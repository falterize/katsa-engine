local Node = require('../../core.baseNode')
local Joints = require('source.engine.physics.2d.joints')
local Signals = require('../../core.signals')
local Properties = require('source.engine.nodes.core.properties')

local Constraint2D = Node.define('Constraint2D', 'Node')
Signals.declare(Constraint2D, { 'broken' })
Constraint2D.kind = 'Hinge'
Properties.define(Constraint2D, {
    { 'attachment0', type = 'node', kind = 'node', nodeClass = 'Attachment2D' },
    { 'attachment1', type = 'node', kind = 'node', nodeClass = 'Attachment2D' },
    { 'status', type = 'string', readOnly = true },
    { 'enabled', type = 'boolean' },
    { 'limitsEnabled', type = 'boolean' },
    { 'lowerLimit', type = 'number' },
    { 'upperLimit', type = 'number' },
    { 'motorEnabled', type = 'boolean' },
    { 'motorSpeed', type = 'number' },
    { 'motorForce', type = 'number', min = 0 },
    { 'length', type = 'number', min = 0 },
    { 'maxLength', type = 'number', min = 0 },
    { 'frequency', type = 'number', min = 0 },
    { 'dampingRatio', type = 'number', min = 0, max = 1 },
    { 'allowCollision', type = 'boolean' },
    { 'breakForce', type = 'number', min = 0 },
    { 'breakTorque', type = 'number', min = 0 },
    { 'maxForce', type = 'number', min = 0 },
    { 'maxTorque', type = 'number', min = 0 },
    { 'ratio', type = 'number' },
    { 'linearOffset', type = 'vector2', kind = 'vector' },
    { 'angularOffset', type = 'number' },
    { 'correctionFactor', type = 'number', min = 0, max = 1 },
    { 'joint0', type = 'node', kind = 'node', nodeClass = 'Constraint2D' },
    { 'joint1', type = 'node', kind = 'node', nodeClass = 'Constraint2D' },
    { 'groundAnchor0', type = 'vector2', kind = 'vector' },
    { 'groundAnchor1', type = 'vector2', kind = 'vector' },
    { 'target', type = 'vector2', kind = 'vector' },
})

function Constraint2D.initialize(self)
    self.enabled = self.enabled ~= false
    self.lowerLimit, self.upperLimit = self.lowerLimit or -45, self.upperLimit or 45
    self.motorSpeed, self.motorForce = self.motorSpeed or 0, self.motorForce or 0
    self.frequency, self.dampingRatio =
        self.frequency or (self.kind == 'Weld' and 0 or 4), self.dampingRatio or 0.7
    self.breakForce, self.breakTorque = self.breakForce or 0, self.breakTorque or 0
    self.maxForce, self.maxTorque = self.maxForce or 10000, self.maxTorque or 10000
    self.ratio = self.ratio or 1
    self.status = 'Waiting for attachments'
end

function Constraint2D.mount(context, properties, parent)
    parent = parent or context
    local owner = parent
    while owner and not owner:isA('World2D') do
        owner = owner.parent
    end
    assert(
        owner and owner.physics,
        'Constraint2D needs a World2D with physics: call world2D:createPhysics(settings) first'
    )
    local node = Node.new(properties.className or 'Constraint2D', properties, parent)
    node._plane = owner
    node.physics = owner.physics
    node.physics.constraints[#node.physics.constraints + 1] = node
    node:onDestroy(function()
        node:releaseJoint()
        for i, item in ipairs(node.physics.constraints) do
            if item == node then
                table.remove(node.physics.constraints, i)
                break
            end
        end
    end)
    return node
end

-- Destroys the Box2D joint of the constraint (and of joints coupled to it) without destroying the
-- node.
function Constraint2D:releaseJoint()
    for _, other in ipairs(self.physics.constraints) do
        if other ~= self and (other.joint0 == self or other.joint1 == self) and other.joint then
            other:releaseJoint()
        end
    end
    if self.joint and not self.joint:isDestroyed() then
        self.joint:destroy()
    end
    self.joint, self._jointInputs = nil, nil
end

Constraint2D.step = Joints.step
Constraint2D.checkBreak = Joints.checkBreak

-- Repairs a broken constraint: clears broken and builds the joint again.
function Constraint2D:repair()
    self.isBroken = false
    self:releaseJoint()
end

require('./constraintTypes').register(Constraint2D)

return Constraint2D
