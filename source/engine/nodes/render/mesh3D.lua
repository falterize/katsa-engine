local Node = require('../core.baseNode')
local Describe = require('../../core.util.describe')
local GroupOptions = require('source.engine.nodes.core.groupOptions')
local Properties = require('source.engine.nodes.core.properties')

local Class = Node.define('Mesh3D', 'Node3D')

Properties.define(Class, {
    { 'shape', type = 'string', options = { 'Box', 'Sphere', 'Capsule', 'Plane', 'Quad' } },
    { 'maxDistance', type = 'number', min = 0 },
    { 'geometry', type = 'table' },
    { 'size', type = 'vector3' },
    { 'color', type = 'color' },
    { 'transparency', type = 'number', min = 0, max = 1 },
    { 'lightInfluence', type = 'number' },
    { 'castShadow', type = 'boolean' },
    { 'receiveShadow', type = 'boolean' },
    { 'shadowGroup', type = 'string', options = GroupOptions.layer },
    { 'doubleSided', type = 'boolean' },
    { 'alphaCutoff', type = 'number', min = 0, max = 1 },
    { 'onTop', type = 'boolean' },
    { 'canQuery', type = 'boolean' },
    { 'zIndex', type = 'number', min = -100000, max = 100000, integer = true },
    { 'shadowBoundsPadding', type = 'number' },
    { 'maxBoneInfluences', type = 'number', min = 1, max = 8, integer = true },
    { 'bonePaletteLimit', type = 'number', min = 1, max = 32, integer = true },
    { 'effectiveBonePaletteLimit', type = 'number', readOnly = true },
    { 'skinDrawCount', type = 'number', readOnly = true },
    { 'blend', type = 'boolean' },
    { 'surfaceAppearance', type = 'table', createOnly = true },
})

require('../../components.illumination.lighting').describe(Class)
require('../../components.rendering.renderRange').describe(Class)
require('../../components.illumination.shadowing').describe(Class, { cutoff = false })

function Class.initialize(self)
    self.maxBoneInfluences = self.maxBoneInfluences or 8
    self.bonePaletteLimit = self.bonePaletteLimit or 32
    self.effectiveBonePaletteLimit = 0
    self.skinDrawCount = 0
end

-- `surfaceAppearance = { ... }` in the properties creates the SurfaceAppearance3D child (the
-- material is always a real child node, never a Mesh3D property).
function Class.mount(world, properties, parent)
    local surface = properties.surfaceAppearance
    properties.surfaceAppearance = nil
    properties.parent = parent
    local mesh = world:addObject(properties)
    if surface then
        world:create('SurfaceAppearance3D', surface, mesh)
    end
    return mesh
end

-- Blend shapes (Blender Shape Keys). Names follow Godot's MeshInstance3D; indices are 1-based.
-- A shape is addressed by name or index. Imported models without morph targets report zero.
function Class:getBlendShapeCount()
    return self.blendShapes and self.blendShapes.count or 0
end

-- A new table { [1] = 'Smile', [2] = 'Wide' }: index to shape name, in glTF target order.
function Class:getBlendShapes()
    local list = {}
    if self.blendShapes then
        for index, name in ipairs(self.blendShapes.names) do
            list[index] = name
        end
    end
    return list
end

-- Returns the name of a blend shape (morph target) by its index, or nil.
function Class:getBlendShapeName(index)
    return self.blendShapes and self.blendShapes.names[index]
end

-- Returns the 1-based index of the shape called `name`, or nil.
function Class:findBlendShapeByName(name)
    return self.blendShapes and self.blendShapes:resolve(name)
end

-- Returns the weight of a blend shape given by name or index, or nil.
function Class:getBlendShapeValue(shape)
    local state = self.blendShapes
    local index = state and state:resolve(shape)
    return index and state.values[index]
end

-- Sets the weight of a blend shape given by name or index (0 off, 1 full).
function Class:setBlendShapeValue(shape, value)
    if not self.blendShapes then
        error(Describe.node(self) .. ': ' .. 'Mesh3D has no blend shapes')
    end
    self.blendShapes:set(shape, value)
end

-- Returns the points and triangle indices of the mesh for a physics collider, copied so the render
-- geometry is never changed.
function Class:getCollisionPoints(body, options)
    return require('source.engine.physics.3d.pointCollider').extract(self, body, options)
end

return Class
