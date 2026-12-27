-- The Android native crash report names the frame phase and the shader GL worked with last: Lua
-- writes them into two buffers the host owns (katsa_host.breadcrumbs). A write keeps the buffer's
-- last byte NUL, a long text is cut, and without the buffers (desktop) nothing happens. On GLES the
-- desktop-only entry points are not looked up at all (EGL may return an address for any name).
local ffi = require('ffi')
local Module = {}

local NAME = 'source.katsa.host.breadcrumbs'

-- Loads a fresh copy of the module against the given katsa_host table.
local function load(host)
    local saved, savedModule = rawget(_G, 'katsa_host'), package.loaded[NAME]
    rawset(_G, 'katsa_host', host)
    package.loaded[NAME] = nil
    local module = require(NAME)
    rawset(_G, 'katsa_host', saved)
    package.loaded[NAME] = savedModule
    return module
end

function Module.run(self)
    local none = load(nil)
    self:check(
        not none.available() and pcall(none.phase, 'draw') and pcall(none.shader, 'x'),
        'Without host buffers the breadcrumbs do nothing'
    )

    local phase, shader = ffi.new('char[16]'), ffi.new('char[16]')
    ffi.fill(phase, 16, 65)
    ffi.fill(shader, 16, 65)
    local crumbs = load({
        breadcrumbs = { size = 16, ffi.cast('void*', phase), ffi.cast('void*', shader) },
    })
    crumbs.phase('draw 3d: main pass')
    crumbs.shader('linking a.glsl')
    self:check(crumbs.available(), 'With host buffers the breadcrumbs are on')
    self:check(
        ffi.string(phase) == 'draw 3d: main p' and phase[15] == 0,
        'A long phase is cut to the buffer and stays NUL-terminated: ' .. ffi.string(phase)
    )
    self:check(ffi.string(shader) == 'linking a.glsl', 'The shader slot holds the last shader')
    crumbs.phase('update')
    self:check(ffi.string(phase) == 'update', 'A shorter phase replaces the longer one')

    local Core = require('source.katsa.graphics.gl.core')
    local made = katsa.graphics.newShader([[
vec4 effect(vec4 color, Image tex, vec2 uv, vec2 screen) { return color; }
]])
    local name = Core.programNames[made._program]
    self:check(
        type(name) == 'string' and name:find('drawing with vec4 effect', 1, true) ~= nil,
        'A shader program is named for the crash report: ' .. tostring(name)
    )
    local program = made._program
    made:release()
    self:check(Core.programNames[program] == nil, 'A released program drops its name')

    local GL = require('source.katsa.graphics.gl.gl')
    local asked = {}
    local fake = {
        es = true,
        getProcAddress = function(_, name)
            asked[name] = true
            return ffi.cast('void*', 1)
        end,
    }
    local loaded = GL.load(fake)
    self:check(
        loaded.glPolygonMode == nil and not asked.glPolygonMode and loaded.glGenQueries ~= nil,
        'On GLES the desktop-only GL entry points are not looked up'
    )
end

return Module
