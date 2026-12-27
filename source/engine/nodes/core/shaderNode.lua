-- What Shader2D and Shader3D share. They cannot share a class: a Shader2D is a UI modifier (a
-- UINode in the interface tree) and a Shader3D a node of the 3D scene, and a class has one parent.
-- Both take their common properties, defaults and the "does it run" rule from here.
local ShaderNode = {}

-- Schema entries of the common properties; a class adds its own to the returned table.
function ShaderNode.schema(own)
    local schema = {
        shaderPath = {},
        transparency = {
            min = 0,
            max = 1,
            hint = 'How much of what the shader is given shows through its result: 0 only the '
                .. 'shader, 1 as if it were not there (it does not run).',
        },
        shaderLayer = {},
        zIndex = { hint = 'Order among the shaders on the same node; larger runs later.' },
        uniforms = { kind = 'bindings' },
    }
    for key, descriptor in pairs(own or {}) do
        schema[key] = descriptor
    end
    return schema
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
