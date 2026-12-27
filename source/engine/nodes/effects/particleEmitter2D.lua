local Node = require('../core.baseNode')
local Source = require('./particleEmitter3D')
local Array = require('../../math.array')
local Settings = require('../../particles.settings')
local Describe = require('../../core.util.describe')
local GroupOptions = require('source.engine.nodes.core.groupOptions')
local Properties = require('source.engine.nodes.core.properties')
local Class = Node.define('ParticleEmitter2D', 'Node2D')
Properties.define(Class, {
    { 'acceleration', type = 'table' },
    { 'adornee', type = 'node' },
    { 'angularSpeed', type = 'table' },
    { 'atlasAnimation', type = 'string' },
    { 'atlasEnabled', type = 'boolean' },
    { 'atlasFPS', type = 'number' },
    { 'atlasFrame', type = 'number' },
    { 'atlasGrid', type = 'vector2' },
    { 'atlasLoop', type = 'boolean' },
    { 'attractionEnabled', type = 'boolean' },
    { 'attractionPoint', type = 'table' },
    { 'attractionRange', type = 'number' },
    { 'attractionSoftening', type = 'number' },
    { 'attractionStrength', type = 'number' },
    { 'axisRight', type = 'table' },
    { 'axisUp', type = 'table' },
    { 'blendMode', type = 'string' },
    { 'brightness', type = 'number', min = 0 },
    { 'collisionEnabled', type = 'boolean' },
    { 'collisionFriction', type = 'number' },
    { 'collisionGroup', type = 'string', options = GroupOptions.collision },
    { 'collisionResponse', type = 'string' },
    { 'direction', type = 'table' },
    { 'disabledBehavior', type = 'string' },
    { 'drag', type = 'number' },
    { 'gravity', type = 'table' },
    { 'gravityScale', type = 'number' },
    { 'imageMode', type = 'string' },
    { 'lifetime', type = 'table' },
    { 'lightInfluence', type = 'number' },
    { 'liveCount', type = 'number' },
    { 'maxDistance', type = 'number', min = 0 },
    { 'maxParticles', type = 'number', min = 0, max = 16384, integer = true },
    { 'offscreenBehavior', type = 'string' },
    { 'orientation', type = 'string' },
    { 'rate', type = 'number' },
    { 'restitution', type = 'number', min = 0 },
    { 'seed', type = 'number', min = 0, max = 2147483647, integer = true },
    { 'shape', type = 'string' },
    { 'shapeSize', type = 'table' },
    { 'simulationSpace', type = 'string' },
    { 'speed', type = 'table', min = 0 },
    { 'spread', type = 'number' },
    { 'startRotation', type = 'table' },
    { 'startSize', type = 'table' },
    { 'surfaceOnly', type = 'boolean' },
    { 'texture', type = 'string' },
    { 'useWorldGravity', type = 'boolean' },
    { 'windInfluence', type = 'number' },
    { 'xml', type = 'string' },
    { 'layerGroup', type = 'string', options = GroupOptions.layer },
    { 'lifetimeBindings', type = 'table', createOnly = true },
})
Class.defaults = {}
local excluded = {
    castShadow = true,
    receiveShadow = true,
    shadowGroup = true,
    shadowMaxParticles = true,
    shadowAlphaCutoff = true,
}
for key, value in pairs(Source.defaults) do
    if not excluded[key] then
        Class.defaults[key] = Array.is(value) and { Array.unpack(value) } or value
        -- The 3D emitter's descriptor, keeping the type this class declares.
        local schema = Class.propertySchema[key] or {}
        for name, setting in pairs(Source.propertySchema[key] or {}) do
            if name ~= 'type' or schema.type == nil then
                schema[name] = setting
            end
        end
        Class.propertySchema[key] = schema
    end
end
for _, key in ipairs(Settings.vectorKeys) do
    Class.defaults[key] = { Source.defaults[key][1], Source.defaults[key][2] }
end
Class.defaults.speed, Class.defaults.startSize = { 40, 100 }, { 8, 16 }
Class.defaults.shapeSize, Class.defaults.maxDistance = { 32, 32 }, 0
Class.propertySchema.shape.options = { 'Point', 'Box', 'Disc', 'Line' }
Class.propertySchema.liveCount.readOnly = true
Class.propertySchema.adornee = {
    kind = 'node',
    nodeClass = 'Node2D',
}

function Class.initialize(self)
    require('source.engine.components.illumination.lighting').normalize(self, 0)
    for key, value in pairs(Class.defaults) do
        if self[key] == nil then
            self[key] = Array.is(value) and { Array.unpack(value) } or value
        end
    end
    require('source.engine.particles.image').initialize(self)
    self.particles, self.pool, self.emission = {}, {}, 0
    self.random = katsa.math.newRandomGenerator(self.seed)
end

function Class.mount(ui, properties, parent)
    local node = Node.getClass('Node2D').mount(ui, properties, parent)
    ui = node._plane
    ui.particles = ui.particles or require('source.engine.particles.system').new(ui, 2)
    node._particleSystem = ui.particles
    ui.particles:add(node)
    node.lifetimeRamp = ui:create('Ramp', { name = 'LifetimeRamp', bindings = {} }, node)
    require('source.engine.particles.lifetime').configure(node, properties.lifetimeBindings)
    node.lifetimeBindings = nil
    node:onDestroy(function()
        ui.particles:remove(node)
    end)
    return node
end

-- Returns the opacity of the emitter: 1 minus the transparency of it and its visible ancestors; 0
-- when one of them is hidden.
function Class:getEffectiveOpacity()
    local opacity, node = 1, self
    while node and node ~= self._plane do
        if node.visible == false then
            return 0
        end
        opacity = opacity * (1 - (node.transparency or 0))
        node = node.parent
    end
    return opacity
end

-- Returns the matrix particles are emitted from: the node pose, or its adornee when one is set.
-- render selects the interpolated pose.
function Class:emissionMatrix(render)
    local a, b, c, d, x, y
    local support = self.adornee
    self._adorneeLost = support and support.destroyed or false
    local key = render and '_particleRenderMatrix' or '_particleMatrix'
    if self._adorneeLost and self[key] then
        return self[key]
    end
    local transform = render and require('source.engine.ui.spatial.plane').transform
        or Node.getClass('Node2D').getWorldTransform
    if support and not self._adorneeLost then
        if not (support._plane == self._plane) then
            error(Describe.node(self) .. ': ' .. 'Particle support must belong to the same World2D')
        end
        local pa, pb, pc, pd, px, py = transform(support)
        local angle, scale = math.rad(self.rotation), self.scale
        local co, si = math.cos(angle), math.sin(angle)
        local la, lb, lc, ld = co * scale[1], si * scale[1], -si * scale[2], co * scale[2]
        a, b, c, d = pa * la + pc * lb, pb * la + pd * lb, pa * lc + pc * ld, pb * lc + pd * ld
        x, y =
            px + pa * self.position[1] + pc * self.position[2],
            py + pb * self.position[1] + pd * self.position[2]
    else
        a, b, c, d, x, y = transform(self)
    end
    local m = self[key] or {}
    self[key] = m
    m[1], m[2], m[3], m[4] = a, c, 0, x
    m[5], m[6], m[7], m[8] = b, d, 0, y
    m[9], m[10], m[11], m[12] = 0, 0, 1, 0
    m[13], m[14], m[15], m[16] = 0, 0, 0, 1
    return m
end

-- Returns the world matrix the emitter emits from this physics step.
function Class:getWorldMatrix()
    return self:emissionMatrix(false)
end

-- Returns the interpolated world matrix the emitter is drawn from this frame.
function Class:getRenderWorldMatrix()
    return self:emissionMatrix(true)
end
Class.clear, Class.setSeed = Source.clear, Source.setSeed
-- Emits count particles at once: emitter:emit(20).
function Class:emit(count)
    if not not self.destroyed then
        error(Describe.node(self) .. ': ' .. 'Cannot emit from a destroyed ParticleEmitter2D')
    end
    self:getWorldMatrix()
    return self._particleSystem:emit(self, count)
end
return Class
