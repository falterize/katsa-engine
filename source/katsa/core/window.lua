-- katsa.window: window creation and queries.
local WindowObject = require('./windowObject')
local Log = require('./log')

local Window = {}

local platform
local mode = { open = false }
local hooks = {}

function Window.setPlatform(p)
    platform = p
    Window.install(p)
end

-- Called after a window (re)creation so graphics can rebuild its default framebuffer state.
function Window.onModeSet(fn)
    hooks[#hooks + 1] = fn
end

local function normalizeFlags(flags)
    flags = flags or {}
    local normalized = {}
    for key, value in pairs(flags) do
        normalized[key] = value
    end
    if normalized.fullscreen == true then
        local exclusive = normalized.fullscreentype == 'exclusive'
        normalized.fullscreen = exclusive and 'exclusive' or 'desktop'
    elseif normalized.fullscreen == false then
        normalized.fullscreen = nil
    end
    if normalized.vsync == true then
        normalized.vsync = 1
    elseif normalized.vsync == false then
        normalized.vsync = 0
    end
    return normalized
end

function Window.setMode(width, height, flags)
    assert(platform, 'No platform backend is active')
    local normalized = normalizeFlags(flags)
    local ok, message = platform:setMode(width, height, normalized)
    if not ok then
        return false, message
    end
    mode.open = true
    mode.flags = normalized
    for _, hook in ipairs(hooks) do
        hook(width, height, normalized)
    end
    return true
end

function Window.isOpen()
    return mode.open
end

function Window.getMode()
    local w, h = platform:getMode()
    local f = mode.flags or {}
    -- Another window was not opened by setMode: its flags are read from the system.
    if platform.window ~= (platform.mainWindow or platform.window) then
        f = {
            fullscreen = platform:isFullscreen() and platform:getFullscreen() or nil,
            resizable = platform:isResizable(),
            borderless = not platform:isBordered(),
        }
    end
    return w, h, {
        fullscreen = f.fullscreen ~= nil,
        fullscreentype = f.fullscreen == 'exclusive' and 'exclusive' or 'desktop',
        vsync = platform.vsync or 0,
        msaa = f.msaa or 0,
        stencil = f.stencil ~= false,
        depth = f.depth or 24,
        resizable = f.resizable == true,
        borderless = f.borderless == true,
        centered = f.x == nil,
        display = 1,
        minwidth = f.minwidth or 1,
        minheight = f.minheight or 1,
        highdpi = f.highdpi ~= false,
        x = f.x or 0,
        y = f.y or 0,
    }
end

function Window.getDimensions()
    local w, h = platform:getMode()
    return w, h
end

function Window.getWidth()
    return (platform:getMode())
end

function Window.getHeight()
    local _, h = platform:getMode()
    return h
end

function Window.getSafeArea()
    return platform:getSafeArea()
end

function Window.hasFocus()
    return platform ~= nil and platform:hasFocus()
end

-- Window state calls, shared by the main window and every other one (see windowObject.lua).
function Window.setVisible(visible)
    platform:setVisible(visible)
end

function Window.minimize()
    platform:minimize()
end

function Window.maximize()
    platform:maximize()
end

function Window.restore()
    platform:restore()
end

-- Brings the window to the front and gives it the keyboard focus.
function Window.focus()
    platform:raise()
end

function Window.setMinimumSize(width, height)
    platform:setMinimumSize(width, height)
end

-- Index (0 based) of the display the window is on; see getDisplayBounds.
function Window.getDisplay()
    return platform:getDisplayIndex()
end

-- Centers the window on display `index` (0 based, see getDisplayBounds); false for an unknown one.
function Window.moveToDisplay(index)
    local x, y, width, height = platform:getDisplayBounds(index)
    if not x then
        return false
    end
    local w, h = platform:getRawMode()
    platform:setBounds(x + math.floor((width - w) / 2), y + math.floor((height - h) / 2), w, h)
    return true
end

-- Owned (the default of created windows): stays above the main window and minimises with it. Free:
-- an independent top-level window. The main window has no owner.
function Window.setOwned(owned)
    local record = platform:state()
    if record == platform then
        return false
    end
    record.owned = platform:setOwner(record.raw, owned and (platform.mainWindow or platform.window) or nil)
    return record.owned
end

function Window.isVisible()
    return platform ~= nil and platform:isVisible()
end

function Window.setVSync(interval)
    if type(interval) == 'boolean' then
        interval = interval and 1 or 0
    end
    platform:setVSync(interval)
end

function Window.getVSync()
    return platform.vsync or 0
end

function Window.setTitle(title)
    platform:setTitle(title)
end

-- Sets the window icon from an ImageData or an image path (any size; the OS scales it).
function Window.setIcon(source)
    local data = source
    if type(source) == 'string' then
        data = katsa.image.newImageData(source)
    end
    local width, height = data:getDimensions()
    local ok = platform ~= nil and platform:setIcon(data:getFFIPointer(), width, height)
    if ok then
        platform:state().icon = data
    end
    return ok == true
end

function Window.getIcon()
    return platform:state().icon
end

-- A system message box; see source/katsa/core/messageBox.lua for both forms. Attached to the
-- main window unless `attach` is false (the button-list form passes it fifth).
function Window.showMessageBox(...)
    return require('./messageBox').show(platform, ...)
end

-- The native handle of the window on Windows (an HWND pointer), nil elsewhere.
function Window.getNativeHandle()
    return platform ~= nil and platform:getNativeWindow() or nil
end

-- Draws the player's attention to the window while it is in the background (Godot:
-- DisplayServer.window_request_attention). `continuous` (default true) lasts until the window is
-- focused, false flashes briefly. Returns whether the system accepted it.
function Window.requestAttention(continuous)
    return platform ~= nil and platform:flashWindow(continuous ~= false)
end

function Window.cancelAttention()
    return platform ~= nil and platform:cancelFlash()
end

-- Godot's DisplayServer.file_dialog_show: a native file dialog that answers through `callback(ok,
-- paths, filterIndex)`. `mode` is 'openFile', 'openFiles', 'openDir', 'openAny' or 'saveFile';
-- `filters` are Godot strings such as '*.png, *.jpg ; Images'. The call blocks until the dialog
-- closes; the callback is optional, the paths (a list, empty when cancelled) are also returned.
function Window.fileDialogShow(title, directory, filename, showHidden, mode, filters, callback)
    local paths, index = require('source.katsa.dialog').pickFiles({
        title = title,
        directory = directory ~= '' and directory or nil,
        filename = filename ~= '' and filename or nil,
        showHidden = showHidden,
        mode = mode,
        filters = filters,
    })
    katsa.timer.step()
    if callback then
        callback(paths ~= nil and #paths > 0, paths or {}, index or 0)
    end
    return paths, index
end

-- Godot's DisplayServer.dialog_input_text: asks for a line of text in a system dialog. Answers
-- through `callback(text)` and returns the text; nil when cancelled or unavailable.
function Window.dialogInputText(title, description, existingText, callback, password)
    local text, reason = require('source.katsa.dialog').inputText({
        title = title,
        description = description,
        text = existingText,
        password = password,
    })
    katsa.timer.step()
    if callback and text ~= nil then
        callback(text)
    end
    return text, reason
end

-- Godot's DisplayServer.dialog_show: a message box with your own buttons; `callback(index)` gets
-- the 1-based number of the pressed button. Returns it too.
function Window.dialogShow(title, description, buttons, callback)
    local index = Window.showMessageBox(title, description, buttons, 'info')
    if callback and index then
        callback(index)
    end
    return index
end

function Window.getTitle()
    return platform:getTitle()
end

function Window.getDPIScale()
    return platform:getDPIScale()
end

-- Content scaling, after Godot's Window.content_scale_*: the game is laid out and drawn at its own
-- size and shown in a window of any size. `options`: width, height (the base size; 0 = none), mode
-- ('disabled' | 'canvasItems' | 'viewport'), aspect ('ignore' | 'keep' | 'keepWidth' | 'keepHeight'
-- | 'expand'), scaleMode ('fractional' | 'integer'), factor (zoom, default 1), filter ('nearest' |
-- 'linear'). Only the given options change. katsa.graphics.getDimensions, the pointer and the
-- canvases follow the content size; `getDimensions`/`getSize` stay the real window size.
-- See contentScale.lua for what each option does.
function Window.setContentScale(options)
    local config = platform:setContentScale(options)
    -- The size the scenes see may have changed: the main window's scene hears of it as of a resize
    -- (another window's host notices when it draws).
    local main = platform.mainWindow or platform.window
    if platform.window == main and katsa.resize then
        katsa.resize(platform:getContentSize())
    end
    return config
end

function Window.getContentScale()
    return platform:getContentScale()
end

-- The size the game sees (the window size when the content is not scaled).
function Window.getContentSize()
    return platform:getContentSize()
end

-- The geometry of the scaled content (see contentScale.lua `layout`), nil when it is not scaled.
function Window.getContentLayout()
    return platform:getContentLayout()
end

function Window.toPixels(x, y)
    local scale = platform:getDPIScale()
    return x * scale, y and y * scale or nil
end

function Window.fromPixels(x, y)
    local scale = platform:getDPIScale()
    return x / scale, y and y / scale or nil
end

-- Creates another window on the same graphics context. flags: title, x, y, resizable, borderless,
-- alwaysontop, hidden, opacity, fullscreen, minwidth/minheight, owner (default true: the window
-- stays above the main window without being topmost), id (see `get`), parent (a window or id: the
-- window stays above it and closes with it), modal (blocks input to the parent), quitonclose (the
-- program quits when the user closes it). Returns the window, which has
-- every method of the main window, or nil and a message.
local MAIN_ID = 'main'
local named = {} -- id -> window made with `create(..., { id = ... })`
local bySystemId = {} -- the system's window id -> window, for event delivery
local mainWindow

-- The main window as an object. Its native window can be replaced by setMode, so the record
-- looks it up each time.
local function mainRecord()
    return setmetatable({ main = true }, {
        __index = function(_, key)
            if key == 'raw' then
                return platform.mainWindow or platform.window
            end
        end,
    })
end

function Window.create(width, height, flags)
    assert(platform and mode.open, 'Open the main window before creating another one')
    local id = flags and flags.id
    if id ~= nil and (id == MAIN_ID or Window.get(id)) then
        return nil, 'The window id ' .. tostring(id) .. ' is already used'
    end
    local record, message = platform:createWindow(width, height, flags)
    if not record then
        return nil, message
    end
    local window = WindowObject.new(record, id, flags and flags.title)
    bySystemId[record.id] = window
    if id ~= nil then
        named[id] = window
    end
    if flags then
        if flags.parent ~= nil then
            window:setParent(flags.parent)
        end
        window:setQuitOnClose(flags.quitonclose)
        if flags.modal then
            window:setModal(true)
        end
    end
    return window
end

-- The window with this id: the id given in `create` flags (a string, number or any other value),
-- or 'main' (the default) for the main window. The returned object has the same methods for both
-- (`window:setBounds(...)`, `window:getSize()`, `window:runScene(...)`...). Returns nil for an
-- unknown or closed window.
function Window.get(id)
    if id == nil or id == MAIN_ID then
        return mainWindow
    end
    local window = named[id]
    if window and not window:isOpen() then
        named[id] = nil -- closed: the id is free again
        window = nil
    end
    return window
end

-- The window the calls are aimed at: the one whose callback is running, the one `with` or
-- `window:call` named, otherwise the main window.
function Window.current()
    return bySystemId[platform:getWindowId()] or mainWindow
end

-- Runs `fn` with the plain `katsa.window.*` calls (setBounds, getSize, setTitle...) aimed at the
-- window with this id, then aims them back. `with` returns what `fn` returns (up to four values):
--   katsa.window.with('tools', function()
--       katsa.window.setBounds(300, 200, 260, 170)
--       katsa.window.setTitle('Tools')
--   end)
-- The same aiming is in place inside `window:draw(fn)` and the callbacks of a window's scene, so
-- such a scene calls katsa.window.* for its own window.
function Window.with(id, fn)
    local window = Window.get(id)
    assert(window, 'No window with the id ' .. tostring(id))
    return window:call(fn)
end

-- The ids of the open windows, 'main' first.
function Window.getIds()
    local ids = { MAIN_ID }
    for id in pairs(named) do
        if Window.get(id) then
            ids[#ids + 1] = id
        end
    end
    return ids
end

-- The window objects that are open, the main window first.
function Window.getWindows()
    local list = { mainWindow }
    for _, window in pairs(bySystemId) do
        if window:isOpen() then
            list[#list + 1] = window
        end
    end
    return list
end

-- Sends a message to every window except the current one (see window:send).
function Window.broadcast(name, ...)
    local sender = Window.current()
    for _, window in ipairs(Window.getWindows()) do
        if window ~= sender then
            window:send(name, ...)
        end
    end
end

-- Delivers the queued window messages; the frame loop calls it before the scenes update.
function Window.flushMessages()
    for _, window in ipairs(Window.getWindows()) do
        window:deliverMessages()
    end
end

-- What this system can do with windows, so a program can choose another way instead of failing:
-- multipleWindows (false on phones), positioning (false on Wayland, which does not let a program
-- place windows), alwaysOnTop, transparency.
function Window.getCapabilities()
    local driver = platform:getVideoDriver()
    local phone = require('source.katsa.core.native').os() == 'Android'
    local wayland = driver == 'wayland'
    return {
        multipleWindows = not phone,
        positioning = not phone and not wayland,
        alwaysOnTop = not phone and not wayland,
        transparency = not phone,
        videoDriver = driver,
    }
end

-- Hands an event of another window (see Platform:translateFor) to that window: its listener gets
-- `listener(name, ...)` with the platform aimed at the window. Called by the frame loop.
function Window.deliver(id, event)
    local window = bySystemId[id]
    if not window or not window:isOpen() then
        return
    end
    local record = window._record
    if event[1] == 'close' then
        record.closeRequested = true
    end
    local listener = record.listener
    if listener then
        window:call(function()
            listener(unpack(event))
        end)
    end
end

-- Displays: raw-pixel bounds of display `index` (0 based, the primary by default) as x, y, width,
-- height, or nil for an unknown display. getDesktopSize() is the primary display's width, height.
function Window.getDisplayCount()
    return platform:getDisplayCount()
end

function Window.getDisplayBounds(index)
    return platform:getDisplayBounds(index)
end

function Window.getDesktopSize()
    local _, _, width, height = platform:getDisplayBounds(0)
    return width, height
end

-- Opacity of the main window (0..1); with the `transparent` window flag the framebuffer also
-- keeps alpha, so a background cleared with alpha 0 shows the desktop where the compositor allows.
function Window.setOpacity(opacity)
    return platform:setOpacity(opacity)
end

function Window.getOpacity()
    return platform:getOpacity()
end

-- Moves several windows at once: `moves` is a list of { window, x, y } where `window` is a window
-- from `Window.create`. Cheaper than separate setPosition calls on Windows. Returns whether the
-- OS batch was used.
function Window.moveWindows(moves)
    local list = {}
    for _, move in ipairs(moves) do
        local record = move[1]._record
        assert(record and record.raw, 'The window is closed')
        list[#list + 1] = { record.raw, move[2], move[3] }
    end
    return platform:moveWindows(list)
end

function Window.setPosition(x, y)
    platform:setPosition(x, y)
end

function Window.getPosition()
    return platform:getPosition()
end

-- Window state of the main window, named after Godot's DisplayServer. Sizes are raw pixels.
function Window.setSize(width, height)
    platform:setSize(width, height)
end

function Window.getSize()
    return platform:getRawMode()
end

function Window.getMinimumSize()
    return platform:getMinimumSize()
end

-- The title bar and frame; false gives a borderless window.
function Window.setBorderless(borderless)
    platform:setBordered(not borderless)
end

-- Clips the window to a rectangle of its client area, in raw pixels (nothing outside is drawn or
-- hit); no arguments remove the clip. Windows only, returns whether it was applied. Godot makes a
-- fullscreen window two pixels wider than the display and clips them away so that Windows does not
-- switch it to exclusive fullscreen (no black frame when it changes size).
function Window.setRegion(x, y, width, height)
    return platform:setRegion(x, y, width, height)
end

-- Overscan, after Godot's fullscreen window: a window that covers its display is made `pixels`
-- wider (half on each side, 2 when true) and clipped back to the display, so Windows does not
-- treat it as an exclusive fullscreen window (the black frame when it starts to change size). The
-- game does not feel it: the content size stays the display's (the picture is centred in the wider
-- window at scale 1 and the rim is clipped away by setRegion), so layout, pointer and sizes are
-- those of the display. Call it on a window that has the size of its display; setOverscan(0) (or
-- false) takes it away and restores the window and its content settings. It replaces the content
-- settings while it is on. Returns the overscan in pixels.
local overscans = {} -- window key -> { pixels, content = the content settings to restore }

function Window.setOverscan(pixels)
    pixels = pixels == true and 2 or math.max(0, tonumber(pixels) or 0)
    local key = platform:getWindowKey()
    local state = overscans[key]
    if state then
        local x, y, width, height = platform:getBounds()
        platform:setRegion()
        platform:setContentScale(state.content)
        platform:setBounds(x + state.pixels / 2, y, width - state.pixels, height)
        overscans[key] = nil
    end
    if pixels > 0 then
        local x, y, width, height = platform:getBounds()
        overscans[key] = { pixels = pixels, content = platform:getContentScale() }
        platform:setBounds(x - pixels / 2, y, width + pixels, height)
        platform:setContentScale({
            width = width, height = height, mode = 'viewport', aspect = 'keep',
            scaleMode = 'integer', filter = 'nearest', factor = 1,
        })
        platform:setRegion(pixels / 2, 0, width, height)
    end
    return pixels
end

function Window.getOverscan()
    local state = overscans[platform:getWindowKey()]
    return state and state.pixels or 0
end

function Window.isBorderless()
    return not platform:isBordered()
end

function Window.setResizable(resizable)
    platform:setResizable(resizable)
end

function Window.isResizable()
    return platform:isResizable()
end

-- mode: false/true or 'desktop' (borderless at desktop size) / 'exclusive'.
function Window.setFullscreen(mode)
    local ok = platform:setFullscreen(mode)
    -- The mode change makes the compositor discard the window contents, sometimes more than once,
    -- and a change to the same size sends no resize: queue one so the loop redraws a few frames.
    if ok and katsa.event then
        local w, h = platform:getMode()
        katsa.event.push('resize', w, h)
    end
    return ok
end

function Window.isFullscreen()
    return platform:isFullscreen()
end

-- The current mode: false, 'desktop' or 'exclusive' (truthy whenever fullscreen is on).
function Window.getFullscreen()
    return platform:getFullscreen()
end

function Window.toggleFullscreen()
    Window.setFullscreen(not Window.isFullscreen())
    return Window.isFullscreen()
end

-- Moves and resizes the window in one operation (position of the client area, size in pixels).
-- Prefer it to setPosition + setSize when both change every frame: two calls leave the window
-- half-changed in between, and on Windows each one re-applies the z-order.
function Window.setBounds(x, y, width, height)
    platform:setBounds(x, y, width, height)
end

function Window.getBounds()
    return platform:getBounds()
end

function Window.setAlwaysOnTop(onTop)
    return platform:setAlwaysOnTop(onTop)
end

function Window.center()
    platform:center()
end

-- Lets the desktop show through where the frame is cleared with alpha 0 (see guides/katsa/windows).
function Window.setTransparent(enabled)
    return platform:setTransparent(enabled)
end

function Window.close()
    if platform and platform.window then
        platform:close()
        mode.open = false
    end
end

-- Methods that only a window object has. The main window closes by quitting the program (a scene
-- may refuse, see `quit` in the scene guide); another window is destroyed.
function WindowObject:isOpen()
    if self._record.main then
        return Window.isOpen()
    end
    return self._record.raw ~= nil
end

function WindowObject:close()
    if self._record.main then
        katsa.event.quit()
        return
    end
    local record = self._record
    if not record.raw then
        return
    end
    for _, child in ipairs(self:getChildren()) do
        child:close()
    end
    self:setModal(false)
    -- A window that runs scenes releases them first (the host then closes the window itself).
    if record.host and not record.host.closed then
        return record.host:close()
    end
    bySystemId[record.id] = nil
    platform:destroyWindow(record)
end

function Window.install(p)
    platform = p
    WindowObject.install(Window, p)
    mainWindow = WindowObject.new(mainRecord(), MAIN_ID, nil)
    -- Log entries are tagged with the window they were written for.
    Log.setContext(function()
        if not platform or not platform.window then
            return nil
        end
        return Window.current():getKey()
    end)
end

return Window
