local Array = require('../../math.array')
local unpack = require('../../math.array').unpack
local ipairs = require('../../math.array').ipairs
local pairs = require('../../math.array').pairs
local Node = require('../core.baseNode')

local C = Node.define('ParticleEmitter3D', 'Node3D')
local Definition = require('../../particles.emitterDefinition')
local defaults, enums = Definition.defaults, Definition.enums
C.defaults = defaults

C.propertySchema = {
    pixelate = {
        get = function(node)
            return require('source.engine.components.media.image').pixelate(
                node,
                node._world.environment
            )
        end,
    },
    adornee = {},
    supportStatus = { readOnly = true },
}
for key, value in pairs(defaults) do
    C.propertySchema[key] = {
        options = enums[key],
    }
end
for _, key in ipairs({
    'attractionPoint',
    'attractionStrength',
    'attractionRange',
    'attractionSoftening',
}) do
    C.propertySchema[key].visibleWhen = { key = 'attractionEnabled', equals = true }
end
for _, key in ipairs({ 'atlasGrid', 'atlasFPS', 'atlasLoop' }) do
    C.propertySchema[key].visibleWhen = { key = 'atlasEnabled', equals = true }
end
for _, key in ipairs({ 'collisionGroup', 'restitution', 'collisionFriction', 'collisionResponse' }) do
    C.propertySchema[key].visibleWhen = { key = 'collisionEnabled', equals = true }
end
for _, key in ipairs({ 'axisRight', 'axisUp' }) do
    C.propertySchema[key].visibleWhen = { key = 'orientation', equals = 'Axes' }
end
C.propertySchema.surfaceOnly.visibleWhen =
    { key = 'shape', oneOf = { 'Box', 'Sphere', 'Disc', 'Cylinder' } }
C.propertySchema.shapeSize.visibleWhen =
    { key = 'shape', oneOf = { 'Box', 'Sphere', 'Disc', 'Cylinder' } }
C.propertySchema.gravity.visibleWhen = { key = 'useWorldGravity', equals = false }
require('../../components.media.image').describe(C)
require('../../components.illumination.lighting').describe(C)
require('../../components.rendering.brightness').describe(C)
require('../../components.illumination.shadowing').describe(C, { extra = { 'shadowMaxParticles' } })
C.propertySchema.atlasAnimation = { visibleWhen = { key = 'imageMode', equals = 'XML' } }
C.propertySchema.atlasGrid.visibleWhen = function(node)
    return node.imageMode == 'Atlas' or node.atlasEnabled and node.imageMode == 'Decal'
end
C.propertySchema.liveCount.readOnly = true
for _, key in ipairs({ 'lifetime', 'speed', 'startSize', 'startRotation', 'angularSpeed' }) do
    C.propertySchema[key].labels = { 'Min', 'Max' }
end
for _, key in ipairs({ 'sizeCurve', 'transparencyCurve', 'startColor', 'midColor', 'endColor' }) do
    C.propertySchema[key] = nil
end

function C.initialize(self)
    require('source.engine.components.illumination.lighting').normalize(self, 0)
    self.enabled = self.enabled ~= false
    self.visible = self.visible ~= false
    for key, value in pairs(defaults) do
        if self[key] == nil then
            self[key] = Array.is(value) and { unpack(value) } or value
        end
    end
    require('source.engine.particles.image').initialize(self)
    self._requestedAdornee = rawget(self, 'adornee')
    rawset(self, 'adornee', nil)
    self.particles, self.pool = {}, {}
    self.random = katsa.math.newRandomGenerator(self.seed)
    self.emission = 0
end

function C.mount(world, properties, parent)
    local node = Node.new('ParticleEmitter3D', properties, parent)
    node._world = world
    if not world.particles then
        world.particles = require('source.engine.particles.system').new(world)
    end
    require('source.engine.world.rendering.surfaces.support').initialize(node, node._requestedAdornee)
    node._requestedAdornee = nil
    world.particles:add(node)
    node.lifetimeRamp = world:create('Ramp', { name = 'LifetimeRamp', bindings = {} }, node)
    require('source.engine.particles.lifetime').configure(node, properties.lifetimeBindings)
    node.lifetimeBindings = nil
    node:onDestroy(function()
        world.particles:remove(node)
    end)
    return node
end

-- Sets the adornee: the node (or surface) the emitter is attached to instead of its parent; nil
-- clears it.
function C:setAdornee(node)
    return require('source.engine.world.rendering.surfaces.support').set(self, node)
end

-- Returns the matrix particles are emitted from: the node pose, or its adornee when one is set.
-- render selects the interpolated pose.
function C:emissionMatrix(render)
    local Support = require('source.engine.world.rendering.surfaces.support')
    local reference = Support.resolve(self)
    if not reference then
        return self._emissionMatrix or require('source.engine.math.math3d').identity()
    end
    local M = require('source.engine.math.math3d')
    self._emissionLocal = M.compose(self.position, self.rotation, self.scale, self._emissionLocal)
    self._emissionMatrix = M.multiply(
        Support.frame(self, reference, render),
        self._emissionLocal,
        self._emissionMatrix
    )
    return self._emissionMatrix
end

-- Returns the world matrix the emitter emits from this physics step.
function C:getWorldMatrix()
    return self:emissionMatrix(false)
end

-- Returns the interpolated world matrix the emitter is drawn from this frame.
function C:getRenderWorldMatrix()
    return self:emissionMatrix(true)
end

-- Emits count particles at once: emitter:emit(20). A string argument is a signal name and behaves
-- like Node:emit.
function C:emit(count, ...)
    if type(count) == 'string' then
        return Node.emit(self, count, ...)
    end
    assert(not self.destroyed, 'Cannot emit from a destroyed ParticleEmitter3D')
    return self._world.particles:emit(self, count)
end

-- Removes every live particle of the emitter.
function C:clear()
    for i = #self.particles, 1, -1 do
        self.pool[#self.pool + 1] = self.particles[i]
        self.particles[i] = nil
    end
    self.liveCount = 0
end

-- Seeds the random generator of the emitter, so the same seed gives the same particles.
function C:setSeed(seed)
    self.seed = seed
    self.random:setSeed(seed)
    self._seed = seed
end

return C
