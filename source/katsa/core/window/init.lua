-- katsa.window: window creation and queries.
local WindowObject = require('./object')
local Log = require('../system.log')
local Dialogs = require('./dialogs')
local Registry = require('./registry')

local Window = {}

local platform
local mode = { open = false }
local hooks = {}

-- Connects the window layer to a platform backend. Called once by the host at start; games do not
-- call it.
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

-- Opens or changes the window: width, height and a flags table (fullscreen, resizable, borderless,
-- vsync, msaa, minwidth, minheight ...). Returns true, or false and a message.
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

-- Returns true while the window is open (until close is called).
function Window.isOpen()
    return mode.open
end

-- Returns width, height and the flags table the window was opened with (fullscreen, resizable,
-- vsync, msaa, borderless ...).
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
    return w,
        h,
        {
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

-- Returns the logical window size: width, height. This is the size scenes lay their UI out in (the
-- window size divided by the UI scale).
function Window.getDimensions()
    local w, h = platform:getMode()
    return w, h
end

-- Returns the logical window width (see getDimensions).
function Window.getWidth()
    return (platform:getMode())
end

-- Returns the logical window height (see getDimensions).
function Window.getHeight()
    local _, h = platform:getMode()
    return h
end

-- Returns the area of the window that is free of notches and system bars: x, y, width, height in
-- logical units. The whole window on desktop platforms.
function Window.getSafeArea()
    return platform:getSafeArea()
end

-- Returns true while the window has keyboard focus.
function Window.hasFocus()
    return platform ~= nil and platform:hasFocus()
end

-- Window state calls, shared by the main window and every other one (see object.lua).
function Window.setVisible(visible)
    platform:setVisible(visible)
end

-- Minimises the window to the taskbar or dock.
function Window.minimize()
    platform:minimize()
end

-- Maximises the window to fill the desktop.
function Window.maximize()
    platform:maximize()
end

-- Restores a minimised or maximised window to its normal size.
function Window.restore()
    platform:restore()
end

-- Brings the window to the front and gives it the keyboard focus.
function Window.focus()
    platform:raise()
end

-- Sets the smallest size the user can resize the window to. Does not change the current size.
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
    record.owned =
        platform:setOwner(record.raw, owned and (platform.mainWindow or platform.window) or nil)
    return record.owned
end

-- Returns true while the window is shown on the desktop.
function Window.isVisible()
    return platform ~= nil and platform:isVisible()
end

-- Sets vertical sync: true or 1 on, false or 0 off, -1 adaptive.
function Window.setVSync(interval)
    if type(interval) == 'boolean' then
        interval = interval and 1 or 0
    end
    platform:setVSync(interval)
end

-- Returns the vertical sync interval: 0 off, 1 on, -1 adaptive.
function Window.getVSync()
    return platform.vsync or 0
end

-- Sets the window title.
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

-- Returns the window icon image set by setIcon (or the default icon).
function Window.getIcon()
    return platform:state().icon
end

-- A system message box; see messageBox.lua for both forms. Attached to the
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

-- Stops a taskbar or dock attention flash started by requestAttention. Returns false when the
-- window system cannot flash.
function Window.cancelAttention()
    return platform ~= nil and platform:cancelFlash()
end

-- Fixes which way a phone may turn the game, or frees it: 'Landscape' (both landscape sides),
-- 'Portrait' (both portrait sides) or 'Any' (every side, following the person's rotation lock).
-- Starts as conf.lua `app.orientation`. Returns true when the screen follows it now (Android); on
-- the desktop nothing turns and this returns false, keeping the setting for getOrientation.
function Window.setOrientation(orientation)
    return platform:setOrientation(orientation, 'katsa.window.setOrientation')
end

-- Returns the orientation the game asked for: 'Any', 'Landscape' or 'Portrait'.
function Window.getOrientation()
    return platform:getOrientation()
end

-- Returns the window title.
function Window.getTitle()
    return platform:getTitle()
end

-- Returns the number of drawable pixels per logical window unit (2 on a high-density display, 1 on
-- a standard one).
function Window.getDPIScale()
    return platform:getDPIScale()
end

-- Content scaling, after Godot's Window.content_scale_*: the game is laid out and drawn at its own
-- size and shown in a window of any size. `options`: width, height (the base size; 0 = none), mode
-- ('Disabled' | 'CanvasItems' | 'Viewport'), aspect ('Ignore' | 'Keep' | 'KeepWidth' | 'KeepHeight'
-- | 'Expand'), scaleMode ('Fractional' | 'Integer'), factor (zoom, default 1), filter ('Nearest' |
-- 'Linear'). Only the given options change. katsa.graphics.getDimensions, the pointer and the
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

-- Returns the content scale configuration of this window (how the game area is scaled to the
-- window).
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

-- Converts logical window units to drawable pixels: multiplies by the DPI scale. A nil y is
-- returned as nil.
function Window.toPixels(x, y)
    local scale = platform:getDPIScale()
    return x * scale, y and y * scale or nil
end

-- Converts drawable pixels back to logical window units: divides by the DPI scale. A nil y is
-- returned as nil.
function Window.fromPixels(x, y)
    local scale = platform:getDPIScale()
    return x / scale, y and y / scale or nil
end

-- What this system can do with windows, so a program can choose another way instead of failing:
-- multipleWindows (false on phones), positioning (false on Wayland, which does not let a program
-- place windows), alwaysOnTop, transparency.
function Window.getCapabilities()
    local driver = platform:getVideoDriver()
    local phone = require('source.katsa.core.native.native').os() == 'Android'
    local wayland = driver == 'wayland'
    return {
        multipleWindows = not phone,
        positioning = not phone and not wayland,
        alwaysOnTop = not phone and not wayland,
        transparency = not phone,
        videoDriver = driver,
    }
end

-- Displays: raw-pixel bounds of display `index` (0 based, the primary by default) as x, y, width,
-- height, or nil for an unknown display. getDesktopSize() is the primary display's width, height.
function Window.getDisplayCount()
    return platform:getDisplayCount()
end

-- Returns x, y, width, height of a display in OS pixels. Index 0 is the primary display.
function Window.getDisplayBounds(index)
    return platform:getDisplayBounds(index)
end

-- Returns the width and height of the primary desktop in OS pixels.
function Window.getDesktopSize()
    local _, _, width, height = platform:getDisplayBounds(0)
    return width, height
end

-- Opacity of the main window (0..1); with the `transparent` window flag the framebuffer also
-- keeps alpha, so a background cleared with alpha 0 shows the desktop where the compositor allows.
function Window.setOpacity(opacity)
    return platform:setOpacity(opacity)
end

-- Returns the window opacity, 0 (invisible) to 1 (opaque).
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

-- Moves the window to x, y on the desktop, in OS pixels.
function Window.setPosition(x, y)
    platform:setPosition(x, y)
end

-- Returns the window position on the desktop in OS pixels: x, y.
function Window.getPosition()
    return platform:getPosition()
end

-- Window state of the main window, named after Godot's DisplayServer. Sizes are raw pixels.
function Window.setSize(width, height)
    platform:setSize(width, height)
end

-- Returns the real window size in OS pixels: width, height. Unlike getDimensions it ignores the UI
-- scale.
function Window.getSize()
    return platform:getRawMode()
end

-- Returns the smallest size the user can resize the window to: width, height.
function Window.getMinimumSize()
    return platform:getMinimumSize()
end

-- The title bar and frame; false gives a borderless window.
function Window.setBorderless(borderless)
    platform:setBordered(not borderless)
end

local overscans = {} -- window key -> { pixels, content = the content settings to restore }

-- Overscan, after Godot's fullscreen window: a window that covers its display is made `pixels`
-- wider (half on each side, 2 when true) and clipped back to the display, so Windows does not
-- treat it as an exclusive fullscreen window (the black frame when it starts to change size). The
-- game does not feel it: the content size stays the display's (the picture is centred in the wider
-- window at scale 1 and the rim is clipped away by setRegion), so layout, pointer and sizes are
-- those of the display. Call it on a window that has the size of its display; setOverscan(0) (or
-- false) takes it away and restores the window and its content settings. It replaces the content
-- settings while it is on. Returns the overscan in pixels.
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
            width = width,
            height = height,
            mode = 'Viewport',
            aspect = 'Keep',
            scaleMode = 'Integer',
            filter = 'Nearest',
            factor = 1,
            displayScale = true,
        })
        platform:setRegion(pixels / 2, 0, width, height)
    end
    return pixels
end

-- Returns the overscan in pixels that setOverscan applied to this window (0 when off).
function Window.getOverscan()
    local state = overscans[platform:getWindowKey()]
    return state and state.pixels or 0
end

-- Returns true when the window has no border or title bar.
function Window.isBorderless()
    return not platform:isBordered()
end

-- Lets the user resize the window by dragging its edge (true) or not (false).
function Window.setResizable(resizable)
    platform:setResizable(resizable)
end

-- Returns true when the user may resize the window by dragging its edge.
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

-- Returns true while the window is fullscreen.
function Window.isFullscreen()
    return platform:isFullscreen()
end

-- The current mode: false, 'desktop' or 'exclusive' (truthy whenever fullscreen is on).
function Window.getFullscreen()
    return platform:getFullscreen()
end

-- Switches between fullscreen and windowed and returns the new state.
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

-- Returns the position and size of the window on the desktop in OS pixels: x, y, width, height.
function Window.getBounds()
    return platform:getBounds()
end

-- Keeps the window above all others (true) or lets it stack normally (false).
function Window.setAlwaysOnTop(onTop)
    return platform:setAlwaysOnTop(onTop)
end

-- Centres the window on its display.
function Window.center()
    platform:center()
end

-- Lets the desktop show through where the frame is cleared with alpha 0 (see docs/manual/platforms/02-windows.md).
function Window.setTransparent(enabled)
    return platform:setTransparent(enabled)
end

-- Closes the window. Closing the main window ends the program unless the scene refuses to quit.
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
    Registry.forget(record)
    platform:destroyWindow(record)
end

-- Connects the window layer to a platform backend and starts logging per window. Called once by the
-- host at start; games do not call it.
function Window.install(p)
    platform = p
    WindowObject.install(Window, p)
    Registry.setPlatform(p)
    -- Log entries are tagged with the window they were written for.
    Log.setContext(function()
        if not platform or not platform.window then
            return nil
        end
        return Window.current():getKey()
    end)
end

Registry.install(Window)
Dialogs.install(Window)

return Window
