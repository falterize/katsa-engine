local Node = require('../../core.baseNode')
local Spatial = require('../../spatial.node2D')
local Describe = require('../../../core.util.describe')
local Properties = require('source.engine.nodes.core.properties')

local Collider2D = Node.define('Collider2D', 'Node2D')
Properties.define(Collider2D, {
    -- A collider draws nothing of its own.
    { 'visible', hidden = true },
    { 'transparency', hidden = true },
    { 'image', type = 'string' },
    { 'collisionLevel', type = 'string', options = { 'Simple', 'Convex', 'Detailed' } },
    { 'imageResolution', type = 'number', min = 1, max = 2048, integer = true },
    { 'alphaThreshold', type = 'number', min = 0, max = 1 },
    { 'maxFixtures', type = 'number', min = 1, max = 16384, integer = true },
    { 'points', type = 'table' },
    { 'vertices', type = 'table' },
    {
        'shape',
        type = 'string',
        options = { 'Box', 'Circle', 'Polygon', 'Image', 'Edge', 'Chain' },
    },
    { 'radius', type = 'number', min = 0.001 },
    { 'loop', type = 'boolean' },
    { 'density', type = 'number', min = 0 },
    { 'friction', type = 'number', min = 0 },
    { 'restitution', type = 'number', min = 0 },
    { 'isTrigger', type = 'boolean' },
    { 'enabled', type = 'boolean' },
})

function Collider2D.initialize(self)
    self.shape = self.shape or 'Box'
    self.collisionLevel = self.collisionLevel or 'Simple'
    self.imageResolution = self.imageResolution or 128
    self.alphaThreshold = self.alphaThreshold or 0.5
    self.maxFixtures = self.maxFixtures or 1024
end

function Collider2D.mount(context, properties, parent)
    if not (parent and parent:isA('Body2D')) then
        error('Collider2D requires a Body2D parent, got ' .. Describe.value(parent))
    end
    return Spatial.mount(context, properties, parent)
end

-- Returns the shape description handed to Box2D: shape, size, offset, density, friction, filters
-- and, for polygons and images, the vertices.
function Collider2D:descriptor()
    local descriptor = self._descriptor or { _nodeOwner = self }
    self._descriptor = descriptor
    descriptor.shape, descriptor.size, descriptor.offset = self.shape, self.size, self.position
    descriptor.rotation, descriptor.radius, descriptor.vertices =
        self.rotation, self.radius, self.vertices
    descriptor.points = self.points
    for _, key in ipairs({
        'image',
        'imagePath',
        'collisionLevel',
        'imageResolution',
        'alphaThreshold',
        'maxFixtures',
        'imageRevision',
    }) do
        descriptor[key] = self[key]
    end
    descriptor.loop, descriptor.density = self.loop, self.density
    descriptor.friction, descriptor.restitution, descriptor.isTrigger =
        self.friction, self.restitution, self.isTrigger
    return descriptor
end

-- Sets the polygon points {x, y} in local world units and switches the shape to Polygon.
function Collider2D:setPoints(points)
    require('source.engine.physics.2d.geometry.polygon').parts(points)
    self.points, self.shape = points, 'Polygon'
    return self
end

return Collider2D
