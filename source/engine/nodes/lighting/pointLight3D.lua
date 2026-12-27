local Node = require('../core.baseNode')
local Light = require('../../components.illumination.light')
local GroupOptions = require('source.engine.nodes.core.groupOptions')
local Properties = require('source.engine.nodes.core.properties')

-- A point has no direction, so the class has no rotation (and a light has no scale either).
local Class = Node.define('PointLight3D', 'Node3D')
Properties.define(Class, {
    { 'color', type = 'color' },
    { 'brightness', type = 'number', min = 0 },
    { 'range', type = 'number', min = 0.501 },
    { 'radius', type = 'number', min = 0 },
    { 'castShadow', type = 'boolean' },
    { 'shadowGroup', type = 'string', options = GroupOptions.layer },
    { 'rainbow', type = 'boolean' },
    { 'fogClearing', type = 'number', min = 0, max = 1 },
    { 'forceUpdate', type = 'boolean' },
})
Light.install(Class)

return Class
