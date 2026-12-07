-- SDL2 platform: keyboard, mouse, cursor, text input, clipboard and process queries (the input
-- half of the backend described in init.lua).
local ffi = require('ffi')
local bit = require('bit')
local Keys = require('source.katsa.platform.sdl2.keys')

return function(Platform)
    -- The table that keeps focus, visibility and pointer position of the window the calls are aimed
    -- at: the platform itself for the main window, the window's record for any other.
    function Platform:state()
        if self.mainWindow and self.window ~= self.mainWindow and self.subWindows then
            return self.subWindows[self.sdl.SDL_GetWindowID(self.window)] or self
        end
        return self
    end

    function Platform:hasFocus()
        return self:state().focus == true
    end

    function Platform:isVisible()
        return self:state().visible ~= false
    end

    function Platform:setRelativeMouse(enabled)
        self.sdl.SDL_SetRelativeMouseMode(enabled and 1 or 0)
    end

    function Platform:getRelativeMouse()
        return self.sdl.SDL_GetRelativeMouseMode() ~= 0
    end

    function Platform:getMousePosition()
        local x, y = self.rects[1], self.rects[2]
        self.sdl.SDL_GetMouseState(x, y)
        -- getShortSide() reuses the same rects buffers, so copy the pointer position out first.
        local px, py = x[0], y[0]
        local scale = self:getUIScale(self:getShortSide())
        return self:toContent(px / scale, py / scale)
    end

    -- Where the operating system's pointer is on the desktop, in raw pixels. Unlike
    -- getMousePosition it is not what the window last saw: it is right when the pointer is outside
    -- the window or was just moved by the program.
    function Platform:getScreenMousePosition()
        local x, y = self.rects[1], self.rects[2]
        self.sdl.SDL_GetGlobalMouseState(x, y)
        return x[0], y[0]
    end

    function Platform:isScancodeDown(name)
        local code = Keys.scancodeByName[name]
        if not code then
            return false
        end
        return self.sdl.SDL_GetKeyboardState(nil)[code] ~= 0
    end

    -- button: katsa numbering (1 left, 2 right, 3 middle, 4/5 extra).
    function Platform:isMouseDown(button)
        local mask = self.sdl.SDL_GetMouseState(nil, nil)
        local bitIndex = button == 1 and 0 or button == 2 and 2 or button == 3 and 1 or button - 1
        return bit.band(mask, bit.lshift(1, bitIndex)) ~= 0
    end

    function Platform:setCursorVisible(visible)
        self.sdl.SDL_ShowCursor(visible and 1 or 0)
    end

    function Platform:isCursorVisible()
        return self.sdl.SDL_ShowCursor(-1) == 1 -- -1 only queries
    end

    -- Moves the pointer; x, y are in the same units getMousePosition returns.
    function Platform:setMousePosition(x, y)
        local scale = self:getUIScale(self:getShortSide())
        x, y = self:fromContent(x, y)
        self.sdl.SDL_WarpMouseInWindow(
            self.window,
            math.floor(x * scale + 0.5),
            math.floor(y * scale + 0.5)
        )
    end

    function Platform:setMouseGrab(grabbed)
        self.sdl.SDL_SetWindowGrab(self.window, grabbed and 1 or 0)
    end

    function Platform:getMouseGrab()
        return self.sdl.SDL_GetWindowGrab(self.window) ~= 0
    end

    -- SDL_SystemCursor ids by name.
    local SYSTEM_CURSORS = {
        arrow = 0,
        ibeam = 1,
        wait = 2,
        crosshair = 3,
        waitarrow = 4,
        sizenwse = 5,
        sizenesw = 6,
        sizewe = 7,
        sizens = 8,
        sizeall = 9,
        no = 10,
        hand = 11,
    }

    -- Returns an SDL cursor that is freed with the platform's other resources; nil for unknown
    -- names.
    function Platform:getSystemCursor(name)
        local id = SYSTEM_CURSORS[name]
        if not id then
            return nil
        end
        self.cursors = self.cursors or {}
        if not self.cursors[name] then
            local cursor = self.sdl.SDL_CreateSystemCursor(id)
            if cursor == nil then
                return nil
            end
            self.cursors[name] = ffi.gc(cursor, self.sdl.SDL_FreeCursor)
        end
        return self.cursors[name]
    end

    function Platform:setCursor(cursor)
        self.activeCursor = cursor
        self.sdl.SDL_SetCursor(cursor)
    end

    function Platform:setTextInput(enabled)
        if enabled then
            self.sdl.SDL_StartTextInput()
        else
            self.sdl.SDL_StopTextInput()
        end
        self.textInput = enabled
    end

    function Platform:getClipboard()
        local text = self.sdl.SDL_GetClipboardText()
        if text == nil then
            return ''
        end
        local value = ffi.string(text)
        self.sdl.SDL_free(text)
        return value
    end

    function Platform:setClipboard(text)
        self.sdl.SDL_SetClipboardText(text)
    end

    function Platform:openURL(url)
        return self.sdl.SDL_OpenURL(url) == 0
    end

    function Platform:getPrefPath(organization, application)
        local path = self.sdl.SDL_GetPrefPath(organization, application)
        if path == nil then
            return nil
        end
        local value = ffi.string(path):gsub('[\\/]+$', '')
        self.sdl.SDL_free(path)
        return value
    end

    function Platform:getProcessorCount()
        return self.sdl.SDL_GetCPUCount()
    end

    local buttonNames = { 'l', 'm', 'r', 'x1', 'x2' }
    local loveButtons = { 1, 3, 2, 4, 5 } -- SDL left, middle, right, x1, x2 -> katsa 1, 3, 2 ...
end
