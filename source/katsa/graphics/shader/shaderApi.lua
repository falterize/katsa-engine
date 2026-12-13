-- Shader selection and creation (graphics.setShader / newShader).

local Shader = require('source.katsa.graphics.shader.shader')
local Translator = require('source.katsa.graphics.shader.shaderTranslator')
local State = require('source.katsa.graphics.gl.state')
local S, stats, target = State.S, State.stats, State.target
local G = State.G

-- Draws with a shader until the next call; setShader() returns to the default shader.
function G.setShader(shader)
    State.requireReady()
    if S.shader ~= shader then
        State.flush()
        stats.shaderswitches = stats.shaderswitches + 1
    end
    S.shader = shader
end

-- Returns the shader drawing uses now, or nil for the default shader.
function G.getShader()
    return S.shader
end

-- Compiles a shader from GLSL source (pixel code, vertex code, or both) and returns it. Errors name
-- the failing line.
function G.newShader(...)
    State.requireReady()
    return Shader.new(...)
end

-- Checks shader source without keeping it: validateShader(gles, pixelCode, vertexCode) returns
-- true, or false and the compiler message. gles checks the mobile dialect.
function G.validateShader(gles, code, vertex)
    if type(gles) ~= 'boolean' then
        gles, code, vertex = false, gles, code
    end
    local source = code or vertex
    if gles then
        local FS = require('source.katsa.core.files.filesystem')
        if
            type(source) == 'string'
            and not source:find('\n', 1, true)
            and FS.getInfo(source, 'file')
        then
            source = FS.read(source)
        end
        local translated, message = Translator.translate(source, { target = 'es' })
        if not translated then
            return false, message
        end
        return true, ''
    end
    return Shader.validate(source)
end
