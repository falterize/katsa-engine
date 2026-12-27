local Node = require('../core.baseNode')
local Properties = require('source.engine.nodes.core.properties')

local Class = Node.define('BillboardUI', 'Node3D')
Properties.define(Class, {
    { 'adornee', type = 'node' },
    { 'supportStatus', type = 'string' },
    { 'brightness', type = 'number', min = 0 },
    { 'supportSize', type = 'table' },
    { 'position', type = 'vector3' },
    { 'offset', type = 'vector3' },
    { 'offsetWorldSpace', type = 'vector3' },
    { 'extentsOffset', type = 'vector3' },
    { 'extentsOffsetWorldSpace', type = 'vector3' },
    { 'screenPosition', type = 'udim2' },
    { 'size', type = 'udim2' },
    { 'anchorPoint', type = 'vector2', min = 0, max = 1 },
    { 'relativeTo', type = 'string', options = { 'XY', 'XX', 'YY' } },
    { 'positionRelativeTo', type = 'string', options = { 'XY', 'XX', 'YY' } },
    { 'sizeRelativeTo', type = 'string', options = { 'XY', 'XX', 'YY' } },
    { 'rotation', type = 'vector3' },
    { 'canvasSize', type = 'udim2' },
    { 'canvasPixelsPerUnit', type = 'number' },
    { 'sizeMode', type = 'string', options = { 'Screen', 'World3D' } },
    { 'debugEnabled', type = 'boolean' },
    { 'onTop', type = 'boolean' },
    { 'maxDistance', type = 'number', min = 0 },
    { 'interactable', type = 'boolean' },
    { 'clip', type = 'boolean' },
    { 'clipMode', type = 'string', options = { 'Inherit', 'Ignore' } },
    { 'transparency', type = 'number', min = 0, max = 1 },
    { 'zIndex', type = 'number', min = -100000, max = 100000, integer = true },
    { 'doubleSided', type = 'boolean' },
    {
        'pixelate',
        type = 'boolean',
        get = function(node)
            return require('source.engine.components.media.image').pixelate(
                node,
                node._world.environment
            )
        end,
    },
})

function Class.mount(world, properties, parent)
    properties.parent = parent or properties.parent
    local node = require('source.engine.ui.spatial.billboard').new(world, properties)
    if parent then
        node.parent = parent
    end
    return node
end

return Class
