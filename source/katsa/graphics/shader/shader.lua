-- Shader objects: translate (shaderTranslator), compile, link, uniform introspection and sending.
local ffi = require('ffi')
local Breadcrumbs = require('source.katsa.host.breadcrumbs')
local Core = require('source.katsa.graphics.gl.core')
local Translator = require('source.katsa.graphics.shader.shaderTranslator')
local Uniforms = require('./uniforms')

local Shader = {}
local Methods = {}
Methods.__index = Methods
for name, method in pairs(Uniforms) do
    Methods[name] = method
end

local function typeInfo()
    local E = Core.enum
    return {
        [E.FLOAT] = { 'float', 1 },
        [E.FLOAT_VEC2] = { 'float', 2 },
        [E.FLOAT_VEC3] = { 'float', 3 },
        [E.FLOAT_VEC4] = { 'float', 4 },
        [E.INT] = { 'int', 1 },
        [E.INT_VEC2] = { 'int', 2 },
        [E.INT_VEC3] = { 'int', 3 },
        [E.INT_VEC4] = { 'int', 4 },
        [E.BOOL] = { 'bool', 1 },
        [0x8B57] = { 'bool', 2 },
        [0x8B58] = { 'bool', 3 },
        [0x8B59] = { 'bool', 4 },
        [E.FLOAT_MAT2] = { 'matrix', 4, 2 },
        [E.FLOAT_MAT3] = { 'matrix', 9, 3 },
        [E.FLOAT_MAT4] = { 'matrix', 16, 4 },
        [E.SAMPLER_2D] = { 'sampler', 1 },
    }
end

local function infoLog(object, isProgram)
    local gl, E = Core.gl, Core.enum
    local length = ffi.new('GLint[1]')
    if isProgram then
        gl.glGetProgramiv(object, E.INFO_LOG_LENGTH, length)
    else
        gl.glGetShaderiv(object, E.INFO_LOG_LENGTH, length)
    end
    if length[0] <= 1 then
        return ''
    end
    local buffer = ffi.new('GLchar[?]', length[0])
    if isProgram then
        gl.glGetProgramInfoLog(object, length[0], nil, buffer)
    else
        gl.glGetShaderInfoLog(object, length[0], nil, buffer)
    end
    return ffi.string(buffer)
end

-- A short name of a shader for the crash report: its file, or the first line and length of its source.
local function describe(code, source)
    if type(code) == 'string' and not code:find('\n', 1, true) and code:match('%.glsl$') then
        return code
    end
    return ('%s (%d chars)'):format((source:match('[^\r\n]+') or ''):sub(1, 60), #source)
end

local function compileStage(kind, text, label, name)
    local gl, E = Core.gl, Core.enum
    local shader = gl.glCreateShader(kind)
    local pointer = ffi.new('const GLchar*[1]', ffi.cast('const GLchar*', text))
    local length = ffi.new('GLint[1]', #text)
    gl.glShaderSource(shader, 1, pointer, length)
    -- A driver that dies in the compiler leaves this as the last line of the run's log.
    if katsa then
        katsa.log.write('log', 'compiling ' .. tostring(label) .. ' shader', 'gl')
    end
    Breadcrumbs.shader(('compiling %s shader of %s'):format(label, name))
    gl.glCompileShader(shader)
    local status = ffi.new('GLint[1]')
    gl.glGetShaderiv(shader, E.COMPILE_STATUS, status)
    if status[0] == 0 then
        local log = infoLog(shader, false)
        gl.glDeleteShader(shader)
        return nil, ('Cannot compile %s shader code:\n%s'):format(label, log)
    end
    return shader
end

-- Reads a shader from `code`, which is either source text or a file name.
local function resolveSource(code)
    if type(code) ~= 'string' then
        error('Shader source must be a string', 3)
    end
    if not code:find('\n', 1, true) and #code < 1024 then
        local FS = require('source.katsa.core.files.filesystem')
        if FS.getInfo(code, 'file') then
            return FS.read(code)
        end
        if code:match('%.glsl$') then
            error('Could not open file ' .. code .. '. Does not exist.', 3)
        end
    end
    return code
end

local function buildProgram(source, renderTargets, name)
    local translated, message = Translator.translate(source, {
        target = Core.es and 'es' or 'desktop',
        renderTargets = renderTargets,
    })
    if not translated then
        return nil, message
    end
    local gl, E = Core.gl, Core.enum
    local vertex, err = compileStage(E.VERTEX_SHADER, translated.vertex, 'vertex', name)
    if not vertex then
        return nil, err
    end
    local pixel
    pixel, err = compileStage(E.FRAGMENT_SHADER, translated.pixel, 'pixel', name)
    if not pixel then
        gl.glDeleteShader(vertex)
        return nil, err
    end
    local program = gl.glCreateProgram()
    gl.glAttachShader(program, vertex)
    gl.glAttachShader(program, pixel)
    Breadcrumbs.shader('linking ' .. name)
    gl.glLinkProgram(program)
    gl.glDeleteShader(vertex)
    gl.glDeleteShader(pixel)
    local status = ffi.new('GLint[1]')
    gl.glGetProgramiv(program, E.LINK_STATUS, status)
    if status[0] == 0 then
        local log = infoLog(program, true)
        gl.glDeleteProgram(program)
        return nil, 'Cannot link shader program:\n' .. log
    end
    return program, translated
end

local function build(source, renderTargets, name)
    local started = katsa and katsa.loadNote and katsa.timer.getTime()
    local program, translated = buildProgram(source, renderTargets, name or describe(nil, source))
    if started then
        katsa.loadNote(
            'shaders',
            (katsa.timer.getTime() - started) * 1000,
            (source:match('[^\r\n]+') or ''):sub(1, 40) .. ' (' .. #source .. ' chars)'
        )
    end
    return program, translated
end

function Shader.validate(code)
    local ok, source = pcall(resolveSource, code)
    if not ok then
        return false, source
    end
    local program, translated = build(source)
    if not program then
        return false, translated
    end
    Core.gl.glDeleteProgram(program)
    return true, ''
end

function Shader.new(code, extra)
    assert(extra == nil, 'Separate vertex and pixel sources are not supported; use one source')
    local source = resolveSource(code)
    local name = describe(code, source)
    local program, translated = build(source, nil, name)
    if not program then
        error(translated, 2)
    end
    -- The crash report names the shader of the last program switch (Core.useProgram).
    Core.programNames[program] = 'drawing with ' .. name
    local gl, E = Core.gl, Core.enum
    local self = setmetatable({
        _program = program,
        _uniforms = {},
        _attributes = translated.attributes or {},
        _attributeOrder = translated.attributeOrder or {},
        _renderTargets = translated.renderTargets or 1,
        _source = source,
        _samplers = {},
    }, Methods)
    local types = typeInfo()
    local count = ffi.new('GLint[1]')
    gl.glGetProgramiv(program, E.ACTIVE_UNIFORMS, count)
    local maxLength = ffi.new('GLint[1]')
    gl.glGetProgramiv(program, E.ACTIVE_UNIFORM_MAX_LENGTH, maxLength)
    local nameBuffer = ffi.new('GLchar[?]', math.max(maxLength[0], 2))
    local size, kind = ffi.new('GLint[1]'), ffi.new('GLenum[1]')
    Core.useProgram(program)
    local unit = 1
    for i = 0, count[0] - 1 do
        gl.glGetActiveUniform(program, i, maxLength[0], nil, size, kind, nameBuffer)
        local name = ffi.string(nameBuffer)
        local location = gl.glGetUniformLocation(program, name)
        if location >= 0 then
            local base = name:gsub('%[0%]$', '')
            local info = types[kind[0]]
            local entry = {
                name = base,
                location = location,
                count = size[0],
                info = info,
                glType = kind[0],
            }
            self._uniforms[base] = entry
            if info and info[1] == 'sampler' and base ~= 'MainTex' then
                entry.unit = unit
                local units = ffi.new('GLint[?]', size[0])
                for u = 0, size[0] - 1 do
                    units[u] = unit + u
                end
                gl.glUniform1iv(location, size[0], units)
                unit = unit + size[0]
                self._samplers[#self._samplers + 1] = entry
                entry.textures = {}
            end
        end
    end
    local main = self._uniforms.MainTex
    if main then
        gl.glUniform1i(main.location, 0)
    end
    self._builtin = {}
    local builtins = {
        'TransformMatrix',
        'ProjectionMatrix',
        'TransformProjectionMatrix',
        'NormalMatrix',
        'ConstantColor',
        'katsa_PointSize',
        'katsa_ScreenSize',
    }
    for _, name in ipairs(builtins) do
        local entry = self._uniforms[name]
        self._builtin[name] = entry and entry.location or -1
        self._uniforms[name] = nil
    end
    self._uniforms.MainTex = nil
    self._attributeLocations = {}
    for name, a in pairs(self._attributes) do
        self._attributeLocations[name] = a.location
    end
    Core.track(self, { program = program })
    return self
end

function Methods:hasUniform(name)
    return self._uniforms[name] ~= nil
end

function Methods:getWarnings()
    return ''
end

function Methods:getExternVariable(name)
    local u = self._uniforms[name]
    if not u then
        return nil
    end
    return u.info and u.info[1] or 'unknown', u.info and u.info[2] or 1, u.count
end

-- Binds user sampler textures to their units.
function Methods:_bindSamplers()
    for _, entry in ipairs(self._samplers) do
        for i = 0, entry.count - 1 do
            local texture = entry.textures[i + 1]
            Core.bindTexture(
                entry.unit + i,
                texture and texture:_sampleId() or Core.defaultTextureId,
                true
            )
        end
    end
end

function Methods:release()
    return Core.release(self)
end

function Methods:type()
    return 'Shader'
end

function Methods:typeOf(name)
    return name == 'Shader' or name == 'Object'
end

return Shader
