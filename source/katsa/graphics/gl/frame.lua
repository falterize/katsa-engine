-- Window metrics, setup, present, screenshots and reset.

local Breadcrumbs = require('source.katsa.host.breadcrumbs')
local ffi = require('ffi')
local Core = require('source.katsa.graphics.gl.core')
local Texture = require('source.katsa.graphics.objects.texture')
local Shader = require('source.katsa.graphics.shader.shader')
local State = require('source.katsa.graphics.gl.state')
local RenderState = require('source.katsa.graphics.gl.renderState')
local S = State.S
local batch = State.batch
local stats = State.stats
local counters = State.counters
local target = State.target
local G = State.G
local gl, E
State.onSetup(function(core)
    gl, E = core.gl, core.enum
end)
local M = {}

local function windowDPI()
    return Core.platform and Core.platform:getDPIScale() or 1
end
Texture.getWindowDPIScale = windowDPI

-- Content scaling (katsa.window.setContentScale): a window whose content is scaled draws into a
-- canvas of its own, the 'root canvas', in place of the window's framebuffer; presenting scales it
-- into the window. The target of the window's own drawing is that canvas, so everything above this
-- layer sees the content size and density. `drawingToWindow` is set while the picture is copied
-- into the real framebuffer.
local rootCanvases = {} -- window key -> { canvas, pw, ph, d, filter }
local drawingToWindow = false

local function windowKey()
    return Core.platform:getWindowKey()
end

local function contentLayout()
    local platform = Core.platform
    if drawingToWindow or not platform or not platform.getContentLayout or not platform.window then
        return nil
    end
    return platform:getContentLayout()
end

-- The aimed window's root canvas, rebuilt when the size or density changes; nil without scaling.
local function rootCanvas()
    if drawingToWindow then
        return nil
    end
    local layout = contentLayout()
    -- Called for every viewport change: windows without scaled content must cost nothing (no
    -- cdata is made to look the window up).
    if not layout and next(rootCanvases) == nil then
        return nil
    end
    local platform = Core.platform
    local key = platform and platform.window and windowKey()
    local entry = key and rootCanvases[key]
    if not layout then
        if entry then
            entry.canvas:release()
            rootCanvases[key] = nil
        end
        return nil
    end
    if
        entry
        and entry.pw == layout.pw
        and entry.ph == layout.ph
        and entry.d == layout.d
        and entry.filter == layout.filter
    then
        return entry.canvas, layout
    end
    if entry then
        entry.canvas:release()
    end
    local canvas =
        Texture.newCanvas(layout.pw / layout.d, layout.ph / layout.d, { dpiscale = layout.d })
    canvas:setFilter(layout.filter, layout.filter)
    rootCanvases[key] = {
        canvas = canvas,
        pw = layout.pw,
        ph = layout.ph,
        d = layout.d,
        filter = layout.filter,
    }
    return canvas, layout
end

local function refreshBackbuffer()
    local canvas = rootCanvas()
    if canvas then
        target.pw, target.ph, target.dpi = canvas._pw, canvas._ph, canvas._dpi
        return true
    end
    local pw, ph = Core.platform:getDrawableSize()
    target.pw, target.ph = pw, ph
    target.dpi = windowDPI()
    return false
end

local function applyViewport()
    if S.canvases then
        local first = S.canvases[1] or S.canvasOptions.depthstencil
        target.pw, target.ph, target.dpi, target.isCanvas = first._pw, first._ph, first._dpi, true
    else
        target.isCanvas = refreshBackbuffer()
        -- The framebuffer behind the window's own drawing: the root canvas or the window itself.
        if Core.syncRoot then
            Core.syncRoot()
        end
    end
    target.w, target.h = target.pw / target.dpi, target.ph / target.dpi
    gl.glViewport(0, 0, target.pw, target.ph)
end

-- The viewport is normally re-applied after a present, so a window that changed size between two
-- frames (fullscreen, maximise) would draw its next frame into the old rectangle, and a scene that
-- reuses its last frame would keep that crop. Called when the window reports a new size.
-- The canvas the aimed window draws into while its content is scaled (nil otherwise). Useful for
-- reading the picture back or post-processing it before it is presented.
function G.getRootCanvas()
    return (rootCanvas())
end

-- Re-applies the viewport and scissor after the window or the canvas changed size.
function G.refreshViewport()
    if State.ready and not S.canvases then
        applyViewport()
        RenderState.applyScissor()
    end
end

-- Creates the GL context on the platform window. Called once by the host at start; games do not
-- call it.
function G.setup(platform)
    if State.ready then
        applyViewport()
        return true
    end
    local ok, message = Core.init(platform)
    if not ok then
        error('Cannot initialise graphics: ' .. tostring(message))
    end
    State.runSetup(Core)
    local vao = ffi.new('GLuint[1]')
    gl.glGenVertexArrays(1, vao)
    gl.glBindVertexArray(vao[0])
    -- The shared VAO serves the 2D batch; every Mesh has its own (see Mesh:_bindAttributes).
    Core.sharedVAO, Core.boundVAO = vao[0], vao[0]
    local id = ffi.new('GLuint[1]')
    gl.glGenBuffers(1, id)
    batch.vbo = id[0]
    batch.vertices = ffi.new('KatsaVertex[?]', State.VERTEX_CAPACITY)
    -- 1x1 white texture used when nothing is bound.
    local white = ffi.new('uint8_t[4]', 255, 255, 255, 255)
    State.whiteTexture = Texture.newImage(
        require('source.katsa.image').newImageData(1, 1, 'rgba8', string.char(255, 255, 255, 255))
    )
    Core.defaultTextureId = State.whiteTexture._res.texture
    Core.defaultTextureObject = State.whiteTexture
    State.ready = true
    State.defaultShader = Shader.new([[
vec4 effect(vec4 color, Image tex, vec2 uv, vec2 screen) {
    return Texel(tex, uv) * color;
}]])
    S.shader = nil
    gl.glEnable(E.BLEND)
    gl.glDisable(E.DEPTH_TEST)
    refreshBackbuffer()
    applyViewport()
    G.setBlendMode('alpha')
    return true
end

local function window()
    return require('source.katsa.core.window')
end

-- The size the game sees: the content size when the window's content is scaled.
function G.getWidth()
    return (G.getDimensions())
end

-- Returns the height of the active canvas or window in logical units.
function G.getHeight()
    local _, h = G.getDimensions()
    return h
end

-- Returns width, height of the active canvas, or of the window, in logical units.
function G.getDimensions()
    local canvas = rootCanvas()
    if canvas then
        return canvas._pw / canvas._dpi, canvas._ph / canvas._dpi
    end
    return window().getDimensions()
end

-- Returns the width of the active canvas or window in pixels.
function G.getPixelWidth()
    return target.pw
end

-- Returns the height of the active canvas or window in pixels.
function G.getPixelHeight()
    return target.ph
end

-- Returns width, height of the active canvas or window in pixels.
function G.getPixelDimensions()
    return target.pw, target.ph
end

-- Returns the number of drawable pixels per logical unit of the window (see
-- katsa.window.getDPIScale).
function G.getDPIScale()
    return windowDPI()
end

-- Returns true while the graphics module is created and the window is visible.
function G.isActive()
    return State.ready and Core.platform:isVisible()
end

-- Returns true once the graphics module has been set up with a window.
function G.isCreated()
    return State.ready
end

-- Returns the graphics driver strings: name, version, vendor, device.
function G.getRendererInfo()
    State.requireReady()
    return Core.rendererInfo()
end

-- Returns a table with the limits of the GPU (texturesize, multicanvas, canvasmsaa ...).
function G.getSystemLimits()
    State.requireReady()
    local l = Core.limits
    return {
        pointsize = 64,
        texturesize = l.texturesize,
        multicanvas = l.multicanvas,
        canvasmsaa = l.canvasmsaa,
        anisotropy = l.textureanisotropy,
        texturelayers = 256,
        volumetexturesize = 256,
    }
end

-- Returns a table of frame statistics (drawcalls, drawcallsbatched, canvasswitches, shaderswitches,
-- texturememory, gpumilliseconds ...); pass a table to fill instead of allocating one.
function G.getStats(into)
    local out = into or {}
    out.drawcalls = stats.drawcalls
    out.gpumilliseconds = stats.gpuMilliseconds
    out.drawcallsbatched = stats.drawcallsbatched
    out.canvasswitches = stats.canvasswitches
    out.shaderswitches = stats.shaderswitches
    out.images, out.canvases, out.fonts = counters.images, counters.canvases, counters.fonts
    out.texturememory = counters.texturememory
    return out
end
Texture.counters = counters

-- Schedules a screenshot of the next presented frame. target is a file name to save a PNG to or a
-- function that receives the image data.
function G.captureScreenshot(target)
    assert(
        type(target) == 'string' or type(target) == 'function',
        'captureScreenshot takes a file name or a function'
    )
    State.screenshots[#State.screenshots + 1] = target
end

local function readBackbuffer()
    local ImageModule = require('source.katsa.image')
    Core.bindFramebuffer(M.rootFbo and M.rootFbo() or 0)
    local w, h = target.pw, target.ph
    local data = ImageModule.newImageData(w, h, 'rgba8')
    gl.glPixelStorei(E.PACK_ALIGNMENT, 1)
    gl.glReadPixels(0, 0, w, h, E.RGBA, E.UNSIGNED_BYTE, data:getPointer())
    -- GL rows run bottom to top; images run top to bottom. A canvas is stored top to bottom
    -- already (the root canvas of a window with scaled content).
    local row = w * 4
    local tmp = ffi.new('uint8_t[?]', row)
    local p = data:getPointer()
    for y = 0, (rootCanvas() and 0 or math.floor(h / 2)) - 1 do
        ffi.copy(tmp, p + y * row, row)
        ffi.copy(p + y * row, p + (h - 1 - y) * row, row)
        ffi.copy(p + (h - 1 - y) * row, tmp, row)
    end
    return data
end

-- GPU time per frame with a ring of timer queries: one measures the frame being drawn, finished
-- ones are read a few frames later so reading never stalls the pipeline. Desktop GL has them in
-- core; GLES only with EXT_disjoint_timer_query, whose results are dropped when the GPU reports a
-- disjoint (a frequency change or a context loss made the measurement meaningless).
local GPU_TIME_ELAPSED, GPU_AVAILABLE, GPU_RESULT, GPU_DISJOINT = 0x88BF, 0x8867, 0x8866, 0x8FBB
local timer = { queries = nil, head = 1, active = false, pending = {} }
local RING = 4

-- A framebuffer deleted while queries are in flight (a resize, a density change, a scene load) ends
-- them all: the Mali driver faults reading or restarting a query whose interval saw a render target
-- deleted. Those query objects are never touched again, not even deleted (the driver walks the same
-- data then); a fresh set is made the next frame. A few small objects per resize stay behind.
Core.onRenderTargetDeleted = function()
    if timer.queries and (timer.active or next(timer.pending)) then
        timer.abandoned = true
    end
end

local function timerReady()
    if timer.queries == nil then
        timer.queries = false
        local read = gl.glGetQueryObjectui64v
        if Core.es then
            read = Core.extensions
                and Core.extensions.GL_EXT_disjoint_timer_query
                and gl.glGetQueryObjectui64vEXT
            timer.disjoint = ffi.new('GLint[1]')
        end
        if read and gl.glGenQueries and gl.glBeginQuery and gl.glEndQuery then
            local ids = ffi.new('GLuint[?]', RING)
            gl.glGenQueries(RING, ids)
            timer.queries, timer.read = ids, read
            timer.available = ffi.new('GLuint[1]')
            timer.nanoseconds = ffi.new('unsigned long long[1]')
        end
    end
    return timer.queries
end

local function gpuTimerEnd()
    if timer.active then
        gl.glEndQuery(GPU_TIME_ELAPSED)
        timer.active = false
    end
end

local function gpuTimerBegin()
    if timer.abandoned then
        timer.queries, timer.abandoned, timer.pending, timer.head = nil, false, {}, 0
        stats.gpuMilliseconds = nil
        return
    end
    local queries = timerReady()
    if not queries then
        return
    end
    -- Read every finished query first (oldest results arrive a few frames late). A disjoint
    -- (GLES) spoils every query in flight.
    local spoiled = false
    if timer.disjoint then
        gl.glGetIntegerv(GPU_DISJOINT, timer.disjoint)
        spoiled = timer.disjoint[0] ~= 0
    end
    for slot = 0, RING - 1 do
        if timer.pending[slot] then
            gl.glGetQueryObjectuiv(queries[slot], GPU_AVAILABLE, timer.available)
            if timer.available[0] ~= 0 then
                if not spoiled then
                    timer.read(queries[slot], GPU_RESULT, timer.nanoseconds)
                    stats.gpuMilliseconds = tonumber(timer.nanoseconds[0]) / 1e6
                end
                timer.pending[slot] = nil
            end
        end
    end
    local slot = timer.head
    if not timer.pending[slot] then
        gl.glBeginQuery(GPU_TIME_ELAPSED, queries[slot])
        timer.active, timer.pending[slot] = true, true
        timer.head = (slot + 1) % RING
    end
end

-- Copies the root canvas into the window's framebuffer (letterboxed, scaled with its filter).
-- Nothing is done when the window's content is not scaled.
function M.presentRoot()
    local canvas, layout = rootCanvas()
    if not canvas then
        return
    end
    State.flush()
    G.push('all')
    drawingToWindow = true
    local ok, err = pcall(function()
        applyViewport()
        G.origin()
        G.setShader()
        G.setScissor()
        G.setStencilTest()
        G.setDepthMode()
        G.setColorMask()
        G.setBlendMode('replace')
        G.setColor(1, 1, 1, 1)
        G.clear(0, 0, 0, 1)
        local k = layout.k
        G.draw(
            canvas,
            layout.rx / k,
            layout.ry / k,
            0,
            layout.rw / k / (canvas._pw / canvas._dpi),
            layout.rh / k / (canvas._ph / canvas._dpi)
        )
        State.flush()
    end)
    drawingToWindow = false
    G.pop()
    applyViewport()
    RenderState.applyScissor()
    if not ok then
        error(err, 0)
    end
end

-- Ends the frame: flushes the drawing and swaps the buffers. The main loop calls it; games do not.
function G.present()
    State.requireReady()
    State.flush()
    assert(not S.canvases, 'present cannot be called while a Canvas is active.')
    -- The steps are named for the native crash report: a GPU driver may fault at any of them.
    Breadcrumbs.phase('present: end GPU timer')
    gpuTimerEnd()
    require('source.katsa.graphics.gl.gl').report()
    if #State.screenshots > 0 then
        local pending = State.screenshots
        State.screenshots = {}
        local image = readBackbuffer()
        for _, request in ipairs(pending) do
            if type(request) == 'function' then
                request(image:clone())
            elseif type(request) == 'string' then
                image:encode('png', request)
            end
        end
    end
    Breadcrumbs.phase('present: draw root canvas')
    M.presentRoot()
    Breadcrumbs.phase('present: swap buffers')
    Core.platform:swap()
    Core.presentedFrames = Core.presentedFrames + 1
    Breadcrumbs.phase('present: read and start GPU timer')
    gpuTimerBegin()
    Breadcrumbs.phase('present: delete GL objects')
    Core.collect()
    stats.drawcalls, stats.drawcallsbatched, stats.canvasswitches, stats.shaderswitches = 0, 0, 0, 0
    applyViewport()
    RenderState.applyScissor()
end

-- Runs `fn` with another OS window (see katsa.window.create) as the render target and the window
-- every platform call refers to, then returns to the main window and its graphics state. Nothing is
-- presented; this also serves loading and updating a scene that lives in that window.
function G.withWindow(record, fn)
    State.requireReady()
    State.flush()
    assert(not S.canvases, 'withWindow cannot be called while a Canvas is active.')
    local platform = Core.platform
    local main = platform.mainWindow or platform.window
    platform:bind(record.raw)
    applyViewport()
    RenderState.applyScissor()
    G.push('all')
    local ok, a, b = pcall(fn)
    G.pop()
    State.flush()
    if ok and not record.raw then
        ok, a = false, 'The window was closed while it was being drawn'
    end
    platform:bind(main)
    applyViewport()
    RenderState.applyScissor()
    if not ok then
        error(a, 0)
    end
    return a, b
end

-- Renders `fn` into the window and presents it. The main window and its graphics state are
-- restored afterwards, so this can run from update or draw.
function G.drawToWindow(record, fn)
    G.withWindow(record, function()
        fn()
        State.flush()
        M.presentRoot()
        Core.platform:swap()
    end)
end

-- Resets the drawing state to its defaults: identity transform, white colour, black background,
-- alpha blending, no scissor, no shader, no canvas.
function G.reset()
    G.origin()
    G.setColor(1, 1, 1, 1)
    G.setBackgroundColor(0, 0, 0, 1)
    G.setBlendMode('alpha')
    G.setColorMask()
    G.setScissor()
    G.setStencilTest()
    G.setDepthMode()
    G.setMeshCullMode('none')
    G.setFrontFaceWinding('ccw')
    G.setWireframe(false)
    G.setLineWidth(1)
    G.setShader()
    G.setCanvas()
end

-- The window module reports every setMode; the first one creates the GL state. Called once all
-- category modules have registered their setup hooks.
function M.attach()
    local katsa = require('source.katsa')
    local Window = require('source.katsa.core.window')
    Window.onModeSet(function()
        if katsa.platform then
            G.setup(katsa.platform)
        end
    end)
    if Window.isOpen() and katsa.platform then
        G.setup(katsa.platform)
    end
end

M.applyViewport = applyViewport
M.rootCanvas = rootCanvas
-- The GPU timer's query set (nil before the first present, false without timer queries): tests
-- check that a deleted render target retires it.
function M.gpuTimerQueries()
    return timer.queries
end

return M
