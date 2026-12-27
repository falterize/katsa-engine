-- What Shader2D and Shader3D share. They cannot share a class: a Shader2D is a UI modifier (a
-- UINode in the interface tree) and a Shader3D a node of the 3D scene, and a class has one parent.
-- Both take their common properties, defaults and the "does it run" rule from here.
local ipairs = require('../../math.array').ipairs
local GroupOptions = require('source.engine.nodes.core.groupOptions')

local ShaderNode = {}

-- The property list of a shader class (nodes/core/properties.lua): the common properties, then
-- the class's own `own` entries.
function ShaderNode.properties(own)
    local list = {
        { 'shaderPath', type = 'string' },
        { 'transparency', type = 'number', min = 0, max = 1 },
        { 'shaderLayer', type = 'string', options = GroupOptions.shader },
        { 'zIndex', type = 'number', min = -100000, max = 100000, integer = true },
        { 'uniforms', type = 'table', kind = 'bindings' },
    }
    for _, entry in ipairs(own or {}) do
        list[#list + 1] = entry
    end
    return list
end

-- Defaults of the common properties. `layer` is the shader layer a new node starts in.
function ShaderNode.initialize(node, layer)
    node.enabled = node.enabled ~= false
    node.shaderPath = node.shaderPath or ''
    node.transparency = node.transparency or 0
    if node.shaderLayer == nil or node.shaderLayer == 'Default' then
        node.shaderLayer = layer
    end
    node.zIndex = node.zIndex or 0
    node.uniforms = node.uniforms or {}
end

-- Whether the shader takes part in rendering: enabled, with a file, and not fully transparent.
function ShaderNode.runs(node)
    return node.enabled ~= false and node.shaderPath ~= '' and node.transparency < 1
end

return ShaderNode
