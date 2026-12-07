local unpack = require('../../math.array').unpack
local EnvironmentShaders = require('../../graphics.shaders.environmentShaders')

-- What the uniform editors (the native popup and the ImGui window) share: which declared uniforms
-- can be edited and what their current value is.
local UniformInfo = {}

UniformInfo.components = { vec2 = 2, vec3 = 3, vec4 = 4 }

-- The shader file's declarations of a Shader3D / Shader2D node, or nil before it has a world.
function UniformInfo.parsed(node)
    local world = node._world or node._sceneWorld
    if not world or node.shaderPath == '' then
        return nil
    end
    EnvironmentShaders.kind(world, node)
    return node._environmentParsed
end

-- Engine-fed textures and arrays are not edited by hand.
function UniformInfo.editable(info)
    local hints = info.hints
    if
        info.array
        or hints.hint_screen_texture
        or hints.hint_depth_texture
        or hints.hint_velocity_texture
        or hints.hint_history_texture
        or hints.hint_layer_texture
        or hints.hint_layer_depth_texture
    then
        return false
    end
    if info.sampler then
        return info.type == 'sampler2D'
    end
    return info.type == 'float'
        or info.type == 'int'
        or info.type == 'bool'
        or UniformInfo.components[info.type]
end

-- The authored value, else the file's default; vectors come back as a copy.
function UniformInfo.current(node, info)
    local value = node.uniforms[info.name]
    if value == nil then
        value = info.default
    end
    if type(value) == 'table' then
        return { unpack(value) }
    end
    return value
end

return UniformInfo
