-- Extra OS windows for the SDL2 platform. All windows share the main window's OpenGL context and
-- pixel format; drawing into one makes it current, renders and swaps, then returns to the main
-- window (see graphics.drawToWindow). Positions and sizes are in raw pixels.
local ffi = require('ffi')

return function(Platform, K)
    -- Quiet entries (history and log file only) for window events that need to be traceable.
    local function log(message)
        require('source.katsa.core.system.log').write('log', message, 'window', true)
    end

    -- Window opacity (0..1, the whole window) of the main window.
    function Platform:setOpacity(opacity)
        return self.sdl.SDL_SetWindowOpacity(self.window, math.max(0, math.min(1, opacity))) == 0
    end

    function Platform:getOpacity()
        local value = ffi.new('float[1]', 1)
        self.sdl.SDL_GetWindowOpacity(self.window, value)
        return value[0]
    end

    -- What the game itself asked for, per window id: SDL reports these moves and resizes with
    -- the same numbers, which is how the live-resize watch tells them from a drag by the user.
    function Platform:remember(kind, a, b)
        self.requested = self.requested or {}
        self.requested[self.sdl.SDL_GetWindowID(self.window)] = { a, b, kind = kind }
    end

    function Platform:setPosition(x, y)
        self:remember('move', x, y)
        self.sdl.SDL_SetWindowPosition(self.window, x, y)
    end

    -- Places the window (main, or the one a window object aimed the platform at) by its client
    -- area in one operation. SDL's setSize and setPosition
    -- each call SetWindowPos on Windows without SWP_NOZORDER (the z-order is applied again each
    -- time) and leave the window half-changed in between, which the shell and the compositor
    -- both see: a window animated through two calls per frame flickers and makes the taskbar
    -- come and go. Here it is one call that keeps the z-order and does not activate. Other
    -- platforms, and any failure, use the two SDL calls.
    function Platform:setBounds(x, y, width, height)
        -- A call that changes nothing still makes the system resize or move the window.
        local cx, cy = self:getPosition()
        local cw, ch = self:getRawMode()
        if cx == x and cy == y and cw == width and ch == height then
            return
        end
        self:remember('size', width, height)
        if ffi.os == 'Windows' then
            local ok = pcall(function()
                if not self.boundsDeclared then
                    ffi.cdef([[
                        int SetWindowPos(void* window, void* after, int x, int y, int w, int h, unsigned flags);
                    ]])
                    self.boundsDeclared = true
                end
                local handle = nativeHandle(self, self.window)
                assert(handle, 'no native handle')
                local top, left = ffi.new('int[1]'), ffi.new('int[1]')
                local bottom, right = ffi.new('int[1]'), ffi.new('int[1]')
                self.sdl.SDL_GetWindowBordersSize(self.window, top, left, bottom, right)
                -- NOZORDER | NOACTIVATE | NOOWNERZORDER | NOCOPYBITS; SDL positions the client
                -- area, Windows the frame around it.
                local flags = 0x4 + 0x10 + 0x200 + 0x100
                assert(
                    ffi.load('user32').SetWindowPos(
                        handle,
                        nil,
                        x - left[0],
                        y - top[0],
                        width + left[0] + right[0],
                        height + top[0] + bottom[0],
                        flags
                    ) ~= 0,
                    'SetWindowPos failed'
                )
            end)
            if ok then
                self.rawSize = nil
                return
            end
        end
        self.sdl.SDL_SetWindowSize(self.window, width, height)
        self.sdl.SDL_SetWindowPosition(self.window, x, y)
        self.rawSize = nil
    end

    function Platform:getBounds()
        local x, y = self:getPosition()
        local width, height = self:getRawMode()
        return x, y, width, height
    end

    -- Moves several windows in one call: `moves` is a list of { raw, x, y } (x, y as for
    -- setPosition). Windows moves them in a single batch (BeginDeferWindowPos), which the desktop
    -- compositor handles as one change; every other platform moves them one by one.
    function Platform:moveWindows(moves)
        self.requested = self.requested or {}
        local batched = false
        if ffi.os == 'Windows' and #moves > 1 then
            batched = pcall(function()
                if not self.batchDeclared then
                    ffi.cdef([[
                        void* BeginDeferWindowPos(int count);
                        void* DeferWindowPos(void* batch, void* window, void* after, int x, int y, int w, int h, unsigned flags);
                        int EndDeferWindowPos(void* batch);
                    ]])
                    self.batchDeclared = true
                end
                local user = ffi.load('user32')
                local batch = user.BeginDeferWindowPos(#moves)
                assert(batch ~= nil, 'BeginDeferWindowPos failed')
                local top, left = ffi.new('int[1]'), ffi.new('int[1]')
                local bottom, right = ffi.new('int[1]'), ffi.new('int[1]')
                for _, move in ipairs(moves) do
                    -- SDL positions the client area, Windows the frame around it.
                    top[0], left[0] = 0, 0
                    self.sdl.SDL_GetWindowBordersSize(move[1], top, left, bottom, right)
                    -- NOSIZE | NOZORDER | NOACTIVATE | NOOWNERZORDER
                    batch = user.DeferWindowPos(
                        batch,
                        nativeHandle(self, move[1]),
                        nil,
                        move[2] - left[0],
                        move[3] - top[0],
                        0,
                        0,
                        0x1 + 0x4 + 0x10 + 0x200
                    )
                    assert(batch ~= nil, 'DeferWindowPos failed')
                end
                assert(user.EndDeferWindowPos(batch) ~= 0, 'EndDeferWindowPos failed')
            end)
        end
        for _, move in ipairs(moves) do
            self.requested[self.sdl.SDL_GetWindowID(move[1])] = { move[2], move[3], kind = 'move' }
            if not batched then
                self.sdl.SDL_SetWindowPosition(move[1], move[2], move[3])
            end
        end
        return batched
    end

    function Platform:getPosition()
        local x, y = ffi.new('int[1]'), ffi.new('int[1]')
        self.sdl.SDL_GetWindowPosition(self.window, x, y)
        return x[0], y[0]
    end

    -- Window state of the main window, in raw pixels, with the names of Godot's DisplayServer.
    function Platform:setSize(width, height)
        self:remember('size', width, height)
        self.sdl.SDL_SetWindowSize(self.window, width, height)
        self.rawSize = nil
    end

    function Platform:getMinimumSize()
        local w, h = ffi.new('int[1]'), ffi.new('int[1]')
        self.sdl.SDL_GetWindowMinimumSize(self.window, w, h)
        return w[0], h[0]
    end

    local function hasFlag(self, flag)
        return require('bit').band(self.sdl.SDL_GetWindowFlags(self.window), flag) ~= 0
    end

    function Platform:isBordered()
        return not hasFlag(self, K.BORDERLESS)
    end

    function Platform:setBordered(bordered)
        self.sdl.SDL_SetWindowBordered(self.window, bordered and 1 or 0)
    end

    function Platform:isResizable()
        return hasFlag(self, K.RESIZABLE)
    end

    function Platform:setResizable(resizable)
        self.sdl.SDL_SetWindowResizable(self.window, resizable and 1 or 0)
    end

    function Platform:isFullscreen()
        return hasFlag(self, K.FULLSCREEN)
    end

    -- false, 'desktop' or 'exclusive'. SDL's desktop flag includes the exclusive bit.
    function Platform:getFullscreen()
        local flags =
            require('bit').band(self.sdl.SDL_GetWindowFlags(self.window), K.FULLSCREEN_DESKTOP)
        if flags == K.FULLSCREEN_DESKTOP then
            return 'desktop'
        end
        return flags ~= 0 and 'exclusive' or false
    end

    -- mode: false (windowed), true or 'desktop' (borderless at desktop size), 'exclusive'.
    function Platform:setFullscreen(mode)
        local flag = 0
        if mode == 'exclusive' then
            flag = K.FULLSCREEN
        elseif mode then
            flag = K.FULLSCREEN_DESKTOP
        end
        local visible = self:isCursorVisible()
        local ok = self.sdl.SDL_SetWindowFullscreen(self.window, flag) == 0
        self.rawSize = nil
        -- Windows shows the taskbar over a fullscreen window that is not the foreground one, and
        -- the mode change can leave the window briefly behind it: raise it so the taskbar stays
        -- hidden instead of flickering in and out.
        if ok and flag ~= 0 then
            self.sdl.SDL_RaiseWindow(self.window)
        end
        -- Windows can drop the cursor image and its visibility when the window changes mode; set
        -- both again (the scene's own cursor when it chose one, otherwise the system arrow).
        self.sdl.SDL_SetCursor(self.activeCursor or self.sdl.SDL_GetDefaultCursor())
        self.sdl.SDL_ShowCursor(visible and 1 or 0)
        return ok
    end

    -- SDL_SetWindowAlwaysOnTop needs SDL 2.0.16; older libraries keep the creation-time flag only.
    function Platform:setAlwaysOnTop(onTop)
        local ok = pcall(function()
            self.sdl.SDL_SetWindowAlwaysOnTop(self.window, onTop and 1 or 0)
        end)
        return ok
    end

    function Platform:center()
        self.sdl.SDL_SetWindowPosition(self.window, K.CENTERED, K.CENTERED)
    end

    -- Native handle of a window on Windows (nil elsewhere or when SDL cannot provide it).
    local function nativeHandle(self, raw)
        local info = ffi.new('SDL_SysWMinfo')
        self.sdl.SDL_GetVersion(ffi.cast('uint8_t*', info.version))
        if self.sdl.SDL_GetWindowWMInfo(raw, info) == 0 then
            return nil
        end
        return info.info.win.window
    end

    -- The name of the video driver ('windows', 'x11', 'wayland', 'cocoa', 'android'...).
    function Platform:getVideoDriver()
        local name = self.sdl.SDL_GetCurrentVideoDriver()
        return name ~= nil and ffi.string(name) or ''
    end

    -- The system's id of the window the calls are aimed at.
    function Platform:getWindowId()
        return self.sdl.SDL_GetWindowID(self.window)
    end

    function Platform:setVisible(visible)
        -- The shown/hidden event arrives later; isVisible answers at once meanwhile.
        self:state().visible = visible and true or false
        if visible then
            self.sdl.SDL_ShowWindow(self.window)
        else
            self.sdl.SDL_HideWindow(self.window)
        end
    end

    function Platform:minimize()
        self.sdl.SDL_MinimizeWindow(self.window)
    end

    function Platform:maximize()
        self.sdl.SDL_MaximizeWindow(self.window)
    end

    function Platform:restore()
        self.sdl.SDL_RestoreWindow(self.window)
    end

    -- Brings the window to the front and gives it the keyboard focus.
    function Platform:raise()
        self.sdl.SDL_RaiseWindow(self.window)
        self.sdl.SDL_SetWindowInputFocus(self.window)
    end

    function Platform:setMinimumSize(width, height)
        self.sdl.SDL_SetWindowMinimumSize(self.window, width, height)
    end

    -- Native handle of the current window (Windows only; nil elsewhere).
    function Platform:getNativeWindow()
        if ffi.os ~= 'Windows' then
            return nil
        end
        return nativeHandle(self, self.window)
    end

    -- Makes `owner` the owner of `raw`: it stays above it, minimises with it and never fights the
    -- other windows for the top of the z-order (unlike always-on-top, which lets every such window
    -- flicker over the next one). Windows uses an owned window; X11 and Wayland a transient one.
    function Platform:setOwner(raw, owner)
        if ffi.os == 'Windows' then
            return (
                pcall(function()
                    ffi.cdef('intptr_t SetWindowLongPtrW(void* window, int index, intptr_t value);')
                    local user = ffi.load('user32')
                    -- A nil owner frees the window again (owner handle 0).
                    local parent = owner and nativeHandle(self, owner) or ffi.cast('void*', 0)
                    assert(parent, 'no native handle')
                    user.SetWindowLongPtrW(
                        nativeHandle(self, raw),
                        -8,
                        ffi.cast('intptr_t', parent)
                    )
                end)
            )
        end
        return (
            pcall(function()
                return self.sdl.SDL_SetWindowModalFor(raw, owner) == 0
            end)
        )
    end

    -- user32's window style accessors (declared once; ffi.cdef raises on a repeated type).
    function Platform:userStyles()
        if not self.userStyleDeclared then
            ffi.cdef([[
                intptr_t GetWindowLongPtrW(void* window, int index);
                intptr_t SetWindowLongPtrW(void* window, int index, intptr_t value);
            ]])
            self.userStyleDeclared = true
        end
        return ffi.load('user32')
    end

    -- An owned window has no taskbar button, and the taskbar's hover list shows only windows with
    -- one. WS_EX_APPWINDOW gives it a button (grouped under the game's icon); the window is hidden
    -- and shown once because Windows reads the style when a window becomes visible. Windows only:
    -- other platforms list every window already.
    function Platform:setTaskbar(raw, enabled)
        if ffi.os ~= 'Windows' then
            return true
        end
        return (
            pcall(function()
                local user = self:userStyles()
                local handle = nativeHandle(self, raw)
                assert(handle, 'no native handle')
                local style = tonumber(user.GetWindowLongPtrW(handle, -20))
                local bit = require('bit')
                style = enabled and bit.bor(style, 0x40000) or bit.band(style, bit.bnot(0x40000))
                self.sdl.SDL_HideWindow(raw)
                user.SetWindowLongPtrW(handle, -20, ffi.cast('intptr_t', style))
                self.sdl.SDL_ShowWindow(raw)
            end)
        )
    end

    -- Points the window calls (position, size, flags...) at `raw` without touching the GL context.
    -- Callers restore the previous window with the same call.
    function Platform:target(raw)
        self.mainWindow = self.mainWindow or self.window
        self.window = raw
    end

    -- Runs `fn(...)` with the window calls aimed at `raw`, then aims them back, also when `fn`
    -- fails. The one place that does this (the methods of a window object and katsa.window.with
    -- use it).
    function Platform:aimed(raw, fn, ...)
        local previous = self.window
        self:target(raw)
        local ok, a, b, c, d = pcall(fn, ...)
        self:target(previous)
        if not ok then
            error(a, 0)
        end
        return a, b, c, d
    end

    -- Displays: bounds of display `index` (0 based) in raw pixels, the primary one by default.
    function Platform:getDisplayCount()
        return self.sdl.SDL_GetNumVideoDisplays()
    end

    function Platform:getDisplayBounds(index)
        local rect = ffi.new('SDL_Rect')
        if self.sdl.SDL_GetDisplayBounds(index or 0, rect) ~= 0 then
            return nil
        end
        return rect.x, rect.y, rect.w, rect.h
    end

    function Platform:getDisplayIndex()
        return self.sdl.SDL_GetWindowDisplayIndex(self.window)
    end

    -- ffi.cdef redefining a type raises, so the declarations are made once (setTransparent runs
    -- again when a scene leaves and restores the opaque window).
    local dwmDeclared
    local function declareDwm()
        if dwmDeclared then
            return
        end
        ffi.cdef([[
            typedef struct { uint32_t flags; int enable; void* region; int transition; } KatsaBlurBehind;
            int DwmEnableBlurBehindWindow(void* window, const KatsaBlurBehind* behind);
            void* CreateRectRgn(int left, int top, int right, int bottom);
            int DeleteObject(void* object);
        ]])
        dwmDeclared = true
    end

    -- Per-pixel transparency of the main window. Linux and macOS compositors honour the alpha
    -- channel of the framebuffer by themselves; on Windows the window must be told to blend with
    -- the desktop (DWM), the way GLFW does it. Returns whether the call could be made.
    function Platform:setTransparent(enabled)
        self.transparent = enabled
        if ffi.os ~= 'Windows' then
            return true
        end
        local ok, message = pcall(function()
            declareDwm()
            local handle = nativeHandle(self, self.window)
            if not handle then
                error('SDL_GetWindowWMInfo failed')
            end
            -- A layered window (SDL makes one whenever the opacity is not exactly 1) ignores the
            -- per-pixel alpha that DWM would apply, so the layered style goes while the window is
            -- fully opaque.
            local user = self:userStyles()
            local bit = require('bit')
            local style = tonumber(user.GetWindowLongPtrW(handle, -20))
            if enabled and bit.band(style, 0x80000) ~= 0 and self:getOpacity() >= 1 then
                user.SetWindowLongPtrW(
                    handle,
                    -20,
                    ffi.cast('intptr_t', bit.band(style, bit.bnot(0x80000)))
                )
            end
            local dwm, gdi = ffi.load('dwmapi'), ffi.load('gdi32')
            -- An empty blur region switches per-pixel alpha on without blurring anything.
            local region = gdi.CreateRectRgn(0, 0, -1, -1)
            local behind = ffi.new('KatsaBlurBehind', 3, enabled and 1 or 0, region, 0)
            local result = dwm.DwmEnableBlurBehindWindow(handle, behind)
            gdi.DeleteObject(region)
            -- Written to the log: this is the one place to look when the window stays opaque.
            log(
                ('transparent window %s: DwmEnableBlurBehindWindow = 0x%08x'):format(
                    enabled and 'on' or 'off',
                    bit.band(result, 0xffffffff)
                )
            )
        end)
        if not ok then
            io.stderr:write('Transparent window unavailable: ', tostring(message), '\n')
        end
        return ok
    end

    -- Clips the window to a rectangle of its own client area (x, y, width, height in raw pixels);
    -- without arguments the clip is removed. What lies outside is neither drawn nor hit. This is
    -- how Godot hides the two extra pixels it adds to a fullscreen window so Windows does not
    -- treat it as an exclusive fullscreen window (SetWindowRgn). Windows only; elsewhere it does
    -- nothing and returns false. The system owns the region once it is set.
    function Platform:setRegion(x, y, width, height)
        if ffi.os ~= 'Windows' then
            return false
        end
        return (
            pcall(function()
                if not self.regionDeclared then
                    declareDwm() -- CreateRectRgn
                    ffi.cdef('int SetWindowRgn(void* window, void* region, int redraw);')
                    self.regionDeclared = true
                end
                local handle = nativeHandle(self, self.window)
                assert(handle, 'no native handle')
                local region = nil
                if x ~= nil then
                    region = ffi.load('gdi32').CreateRectRgn(x, y, x + width, y + height)
                end
                ffi.load('user32').SetWindowRgn(handle, region, 1)
            end)
        )
    end

    -- Creates another window on the main OpenGL context. flags: title, x, y, resizable,
    -- borderless, alwaysontop, hidden. Returns a record { raw, id, listener } or nil, message.
    function Platform:createWindow(width, height, flags)
        flags = flags or {}
        assert(self.window and self.context, 'Open the main window before creating another one')
        local sdl = self.sdl
        local bit = require('bit')
        local windowFlags = bit.bor(K.OPENGL, K.HIGHDPI)
        windowFlags = bit.bor(windowFlags, flags.hidden and 0 or K.SHOWN)
        for flag, value in pairs({
            resizable = K.RESIZABLE,
            borderless = K.BORDERLESS,
            alwaysontop = K.ALWAYS_ON_TOP,
        }) do
            if flags[flag] then
                windowFlags = bit.bor(windowFlags, value)
            end
        end
        local raw = sdl.SDL_CreateWindow(
            flags.title or 'Katsa',
            flags.x or K.CENTERED,
            flags.y or K.CENTERED,
            width,
            height,
            windowFlags
        )
        if raw == nil then
            return nil, 'Could not create window: ' .. ffi.string(sdl.SDL_GetError())
        end
        -- focus / visible / mouseX / mouseY of the window are kept here (see Platform:state).
        local record =
            { raw = raw, id = sdl.SDL_GetWindowID(raw), focus = false, visible = not flags.hidden }
        self.subWindows = self.subWindows or {}
        self.subWindows[record.id] = record
        -- Present without waiting: the main loop already paces the frame.
        self:bind(raw)
        sdl.SDL_GL_SetSwapInterval(0)
        self:bind(self.mainWindow or self.window)
        if flags.opacity then
            sdl.SDL_SetWindowOpacity(raw, flags.opacity)
        end
        if flags.minwidth and flags.minheight then
            sdl.SDL_SetWindowMinimumSize(raw, flags.minwidth, flags.minheight)
        end
        -- Owned by the main window unless `owner = false`: it stays above it without topmost.
        if flags.owner ~= false and not flags.alwaysontop then
            record.owned = self:setOwner(raw, self.mainWindow or self.window)
        end
        -- Every extra window gets a taskbar button unless `taskbar = false`.
        if flags.taskbar ~= false and not flags.hidden then
            self:setTaskbar(raw, true)
        end
        if flags.fullscreen then
            sdl.SDL_SetWindowFullscreen(
                raw,
                flags.fullscreen == 'exclusive' and K.FULLSCREEN or K.FULLSCREEN_DESKTOP
            )
        end
        return record
    end

    -- Makes `raw` the window every other platform call refers to, and its drawable current.
    function Platform:bind(raw)
        self.mainWindow = self.mainWindow or self.window
        self.window = raw
        self.sdl.SDL_GL_MakeCurrent(raw, self.context)
        -- The interval belongs to the drawable on some drivers and to the context on others, so it
        -- is stated at every switch: extra windows present at once, the main one follows vsync.
        -- Otherwise each extra window's swap could wait a whole refresh and stall the frame.
        local wanted = raw ~= self.mainWindow and 0 or self.vsync
        -- Setting the interval can stall the driver, so it is only set when the query says the
        -- current drawable does not have it yet.
        if wanted and math.abs(self.sdl.SDL_GL_GetSwapInterval()) ~= math.abs(wanted) then
            self.sdl.SDL_GL_SetSwapInterval(wanted)
        end
    end

    -- Waits for the GL work queued on the shared context. Software rasterizers (llvmpipe) draw on
    -- worker threads that still write to the window's surface; destroying the window before they
    -- are done frees memory under them and crashes the process, sometimes only at exit.
    function Platform:settle()
        if self.glFinish == nil then
            local address = self:getProcAddress('glFinish')
            self.glFinish = address ~= nil and ffi.cast('void (*)(void)', address) or false
        end
        if self.glFinish then
            self.glFinish()
        end
    end

    -- Destroys an SDL window that no record owns any more. Each step is logged (silently, in the
    -- history and the log file): a freeze while closing windows shows which call it stopped in.
    local function destroyRaw(self, raw, id)
        local sdl, main = self.sdl, self.mainWindow or self.window
        -- Never destroy the window that owns the current context or the call target.
        if self.window == raw then
            self:bind(main)
        end
        log('window ' .. tostring(id) .. ': context to main')
        sdl.SDL_GL_MakeCurrent(main, self.context)
        self:settle()
        local aimed = self.window
        self.window = raw
        self:forgetContentScale()
        self.window = aimed
        log('window ' .. tostring(id) .. ': hide')
        sdl.SDL_HideWindow(raw)
        log('window ' .. tostring(id) .. ': destroy')
        sdl.SDL_DestroyWindow(raw)
        log('window ' .. tostring(id) .. ': raise main')
        sdl.SDL_RaiseWindow(main)
        sdl.SDL_SetWindowInputFocus(main)
        log('window ' .. tostring(id) .. ': closed')
    end

    function Platform:destroyWindow(record)
        local raw = record.raw
        if not raw then
            return
        end
        self.subWindows[record.id] = nil
        record.listener = nil
        record.raw = nil
        if self.liveResizing then
            -- Inside the OS's own move/size loop (a frame run from an event watch): destroying a
            -- window from here would pull it out from under the event being dispatched. Hide it
            -- now and destroy it when the loop is over.
            self.sdl.SDL_HideWindow(raw)
            self.closedWindows = self.closedWindows or {}
            self.closedWindows[#self.closedWindows + 1] = { raw = raw, id = record.id }
            return
        end
        destroyRaw(self, raw, record.id)
    end

    -- Destroys the windows whose closing was deferred; run at the start of every event poll, never
    -- from inside a watch.
    function Platform:flushClosedWindows()
        local list = self.closedWindows
        if not list or #list == 0 or self.liveResizing then
            return
        end
        self.closedWindows = {}
        for _, entry in ipairs(list) do
            destroyRaw(self, entry.raw, entry.id)
        end
    end
end
