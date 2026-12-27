local Node = require('../core.baseNode')
local Light = require('../../components.illumination.light')
local GroupOptions = require('source.engine.nodes.core.groupOptions')
local Properties = require('source.engine.nodes.core.properties')

-- The cone points along the node's rotation; range and radius shape it.
local Class = Node.define('SpotLight3D', 'Node3D')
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
