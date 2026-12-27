local Node = require('../core.baseNode')
local Properties = require('source.engine.nodes.core.properties')

local Class = Node.define('Camera3D', 'Node3D')
-- The follow settings matter only while the camera follows something.
local function following(node)
    return node.followMode ~= 'Free'
end

Properties.define(Class, {
    { 'projectionMode', type = 'string', options = { 'Perspective', 'Orthographic' } },
    {
        'fov',
        type = 'number',
        min = 1,
        max = 179,
        visibleWhen = { key = 'projectionMode', equals = 'Perspective' },
    },
    {
        'orthoSize',
        type = 'number',
        min = 0.001,
        visibleWhen = { key = 'projectionMode', equals = 'Orthographic' },
    },
    {
        'zoom',
        type = 'number',
        min = 0.01,
        visibleWhen = { key = 'projectionMode', equals = 'Orthographic' },
    },
    {
        'orthoNear',
        type = 'number',
        visibleWhen = { key = 'projectionMode', equals = 'Orthographic' },
    },
    {
        'near',
        type = 'number',
        min = 0.001,
        visibleWhen = { key = 'projectionMode', equals = 'Perspective' },
    },
    { 'far', type = 'number', min = 0.002 },
    { 'drawDistance', type = 'number', min = 1 },
    { 'followMode', type = 'string', options = { 'Free', 'FirstPerson', 'ThirdPerson' } },
    { 'followTarget', type = 'string', visibleWhen = following },
    { 'followDistance', type = 'number', min = 0, visibleWhen = following },
    { 'followSensitivity', type = 'number', min = 0, max = 10, visibleWhen = following },
    { 'followSmooth', type = 'number', min = 0, max = 120, visibleWhen = following },
    { 'pitchMin', type = 'number', min = -89, max = 89, visibleWhen = following },
    { 'pitchMax', type = 'number', min = -89, max = 89, visibleWhen = following },
    {
        'pitchLimit',
        type = 'number',
        min = 0,
        max = 89,
        visibleWhen = { key = 'followMode', equals = 'Free' },
    },
})

function Class.mount(world, properties, parent)
    return world:addCamera(properties, parent)
end

return Class
