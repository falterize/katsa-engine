local bit = require('bit')
local ffi = require('ffi')
local Library = require('../binding.library')
local Api = require('../binding.api')
local Input = require('./input')
local Renderer = require('./renderer')

-- One ImGui context bound to katsa: input in, draw data out.
--
--   local gui = Backend.new()              -- nil, reason when the native library is missing
--   gui:frame(dt, function(ig) ... end)    -- once per frame: NewFrame, your windows, Render
--   gui:draw()                             -- after the scene and the UI
--   gui:pointerpressed(...)                -- event hooks, return true when ImGui took the event
local Backend = {}
Backend.__index = Backend

local FONT = 'assets/fonts/engine/DejaVuSans.ttf'
local FONT_SIZE = 15

-- options.docking: dockable windows. options.scale: UI scale (fonts and spacing). options.font:
-- path of a TTF (default: the engine's DejaVu Sans).
function Backend.new(options)
    options = options or {}
    local library, reason = Library.load()
    if not library then
        return nil, reason
    end
    local C = library.C
    local self = setmetatable({ library = library, C = C, ig = Api.new(library) }, Backend)
    self.context = C.igCreateContext(nil)
    -- CreateContext only makes the new context current when none is; another scene may own one.
    C.igSetCurrentContext(self.context)
    self.io = C.igGetIO_Nil()
    local io = self.io
    io.IniFilename = nil
    io.LogFilename = nil
    -- No keyboard navigation: with it a Tab or arrow press starts ImGui navigation, and from then on
    -- WantCaptureKeyboard swallows the game's keys (menu key, WASD) while any window exists.
    -- `options.navigation` turns it back on for tool-only hosts.
    if options.navigation then
        io.ConfigFlags = bit.bor(io.ConfigFlags, C.ImGuiConfigFlags_NavEnableKeyboard)
    end
    if options.docking then
        io.ConfigFlags = bit.bor(io.ConfigFlags, C.ImGuiConfigFlags_DockingEnable)
    end
    io.BackendFlags = bit.bor(io.BackendFlags, C.ImGuiBackendFlags_RendererHasTextures)
    C.igGetStyle().FontScaleMain = options.scale or 1
    C.igStyleColorsDark(nil)
    self:loadFont(options.font or FONT)
    self.input = Input.new(C, io)
    self.input.zoom = function()
        return self:zoom()
    end
    self.renderer = Renderer.new(C)
    self.frames = 0
    return self
end

-- ImGui's built-in font has Latin letters only (anything else shows as `?`), so a TTF with wide
-- coverage (DejaVu Sans: Latin, Cyrillic, Greek) is loaded first. Glyphs are baked on demand.
-- The bytes stay referenced here because the atlas does not copy them.
function Backend:loadFont(path)
    local C = self.C
    if not katsa.filesystem.getInfo(path) then
        return
    end
    local bytes = katsa.filesystem.read(path)
    self.fontBytes = bytes
    local config = C.ImFontConfig_ImFontConfig()
    config.FontDataOwnedByAtlas = false
    C.ImFontAtlas_AddFontFromMemoryTTF(
        self.io.Fonts,
        ffi.cast('void*', bytes),
        #bytes,
        FONT_SIZE,
        config,
        nil
    )
    C.ImFontConfig_destroy(config)
end

-- Runs one ImGui frame. `build(ig)` creates the windows; `dt` is the real frame time.
function Backend:frame(dt, build)
    local C, io = self.C, self.io
    -- Another scene's context may have been created or destroyed since the last frame.
    C.igSetCurrentContext(self.context)
    -- A window whose content asks for a UI zoom (content scale `layoutScale`, a coarse picture of a
    -- full-size layout) gets the tools laid out in size / zoom units like the game's own UI.
    local width, height = katsa.graphics.getDimensions()
    local zoom = self:zoom()
    io.DisplaySize.x, io.DisplaySize.y = width / zoom, height / zoom
    io.DeltaTime = math.max(dt, 1 / 1000)
    local scale = katsa.graphics.getDPIScale()
    io.DisplayFramebufferScale.x, io.DisplayFramebufferScale.y = scale, scale
    C.igNewFrame()
    if build then
        build(self.ig)
    end
    C.igRender()
    self.frames = self.frames + 1
    -- A text field opens the on-screen keyboard on touch devices.
    if katsa.keyboard and katsa.keyboard.setTextInput then
        local wanted = io.WantTextInput
        if wanted ~= self.textInput then
            self.textInput = wanted
            katsa.keyboard.setTextInput(wanted)
        end
    end
end

-- The UI zoom of the window's content scaling (1 when there is none).
function Backend:zoom()
    local layout = katsa.window.getContentLayout and katsa.window.getContentLayout()
    return layout and layout.layoutScale or 1
end

-- Draws the last frame into the current canvas.
function Backend:draw()
    self.renderer:draw(self.C.igGetDrawData(), self:zoom())
end

function Backend:sync()
    self.input:sync()
end

function Backend:wantsMouse()
    return self.io.WantCaptureMouse
end

function Backend:wantsKeyboard()
    return self.io.WantCaptureKeyboard
end

for _, name in ipairs({
    'pointerpressed',
    'pointermoved',
    'pointerreleased',
    'mousebutton',
    'wheelmoved',
    'key',
    'textinput',
}) do
    Backend[name] = function(self, ...)
        return self.input[name](self.input, ...)
    end
end

function Backend:release()
    if self.context then
        self.renderer:release()
        self.C.igDestroyContext(self.context)
        self.context = nil
    end
end

return Backend
