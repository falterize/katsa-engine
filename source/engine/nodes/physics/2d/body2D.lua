local Node = require('../../core.baseNode')
local Spatial = require('../../spatial.node2D')
local Signals = require('../../core.signals')
local GroupOptions = require('source.engine.nodes.core.groupOptions')
local Properties = require('source.engine.nodes.core.properties')

local Body2D = Node.define('Body2D', 'Node2D')
Signals.declare(Body2D, {
    'collisionEnter',
    'collisionExit',
    'collisionHit',
    'triggerEnter',
    'triggerExit',
})
Properties.define(Body2D, {
    { 'bodyType', type = 'string', options = { 'Static', 'Dynamic', 'Kinematic' } },
    {
        'mass',
        type = 'number',
        min = 0.001,
        visibleWhen = { key = 'bodyType', equals = 'Dynamic' },
    },
    { 'density', type = 'number', min = 0, visibleWhen = { key = 'bodyType', equals = 'Dynamic' } },
    { 'friction', type = 'number', min = 0 },
    { 'restitution', type = 'number', min = 0 },
    { 'gravityScale', type = 'number', visibleWhen = { key = 'bodyType', equals = 'Dynamic' } },
    {
        'linearDamping',
        type = 'number',
        min = 0,
        visibleWhen = { key = 'bodyType', equals = 'Dynamic' },
    },
    {
        'angularDamping',
        type = 'number',
        min = 0,
        visibleWhen = { key = 'bodyType', equals = 'Dynamic' },
    },
    { 'autoSleep', type = 'boolean', visibleWhen = { key = 'bodyType', equals = 'Dynamic' } },
    { 'bullet', type = 'boolean' },
    { 'fixedRotation', type = 'boolean' },
    { 'canCollide', type = 'boolean' },
    { 'canQuery', type = 'boolean' },
    { 'isTrigger', type = 'boolean' },
    { 'collisionGroup', type = 'string', options = GroupOptions.collision },
    { 'enabled', type = 'boolean' },
    { 'angularVelocity', type = 'number' },
    { 'isSleeping', type = 'boolean' },
    { 'velocity', type = 'vector2' },
})

-- Live solver state, read and written through `node.physics` (docs/manual/physics/01-bodies-and-colliders.md).
Body2D.computed = {
    velocity = {
        get = function(self)
            local body = rawget(self, 'physics')
            return body and body:getVelocity() or { 0, 0 }
        end,
        set = function(self, value)
            local body = rawget(self, 'physics')
            if body then
                body:setVelocity(value)
            end
        end,
    },
    angularVelocity = {
        get = function(self)
            local body = rawget(self, 'physics')
            return body and body:getAngularVelocity() or 0
        end,
        set = function(self, value)
            local body = rawget(self, 'physics')
            if body then
                body:setAngularVelocity(value)
            end
        end,
    },
    isSleeping = {
        get = function(self)
            local body = rawget(self, 'physics')
            return body ~= nil and body:isSleeping()
        end,
    },
}
Body2D.propertySchema.velocity = { readOnly = true, get = Body2D.computed.velocity.get }
Body2D.propertySchema.angularVelocity =
    { readOnly = true, get = Body2D.computed.angularVelocity.get }
Body2D.propertySchema.isSleeping = { readOnly = true, get = Body2D.computed.isSleeping.get }

function Body2D.initialize(self)
    self._independentBody = true
    self.bodyType = self.bodyType or 'Dynamic'
    self.density = self.density or 1
    self.friction = self.friction or 0.5
    self.restitution = self.restitution or 0
    self.gravityScale = self.gravityScale or 1
    self.linearDamping = self.linearDamping or 0.05
    self.angularDamping = self.angularDamping or 0.05
    self.autoSleep = self.autoSleep ~= false
    self.canQuery = self.canQuery ~= false
    self.canCollide = self.canCollide ~= false
    self.isTrigger = self.isTrigger == true
    self.collisionGroup = self.collisionGroup or 'Default'
end

function Body2D.mount(context, properties, parent)
    local node = Spatial.mount(context, properties, parent)
    assert(
        node._plane.physics,
        'This World2D has no physics: call world2D:createPhysics(settings) before creating Body2D nodes'
    )
    node._plane.physics:addBody(node, {})
    return node
end

return Body2D
