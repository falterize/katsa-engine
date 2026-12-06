-- The window object: one class for the main window and every window made with katsa.window.create.
-- `katsa.window.get(id)` returns it; `katsa.window.get('main')` is the main window.
--
-- The methods are not written twice. Every per-window function of katsa.window (setBounds,
-- setTitle, setFullscreen, setIcon, hasFocus, showMessageBox...) works on the window the platform
-- is aimed at, and the object runs it with the platform aimed at its own window. A function added
-- to katsa.window later is therefore a method of every window, the main one included.
--
-- Methods that change the window return the window itself, so calls chain:
--   window:setBounds(10, 10, 300, 200):setTitle('Tools'):setOpacity(0.9)
-- A method that reported a result before (setFullscreen, setAlwaysOnTop, setOwned) returns it
-- second: `local _, ok = window:setFullscreen(true)`.
local WindowObject = {}
WindowObject.__index = WindowObject

-- Functions of katsa.window that are not about one window.
local GLOBAL = {
    setPlatform = true, onModeSet = true, setMode = true, isOpen = true, create = true, get = true,
    getIds = true, with = true, current = true, deliver = true, close = true, moveWindows = true,
    getDisplayCount = true, getDisplayBounds = true, getDesktopSize = true, install = true,
    getWindows = true,
}

-- Calls that change a window but are not named set*; they chain too.
local CHAINING = { center = true, minimize = true, maximize = true, restore = true, focus = true }

local platform

function WindowObject.new(record, id, title)
    return setmetatable({ _record = record, _id = id, _title = title }, WindowObject)
end

-- Runs `fn(...)` with the platform's window calls aimed at this window (up to four results).
local function aimed(self, fn, ...)
    local raw = self._record.raw
    assert(raw, 'The window is closed')
    return platform:aimed(raw, fn, ...)
end

-- Copies the per-window functions of katsa.window onto the class. Called once the module is built.
function WindowObject.install(Window, p)
    platform = p
    for name, fn in pairs(Window) do
        if type(fn) == 'function' and not GLOBAL[name] then
            if name:find('^set') or CHAINING[name] then
                WindowObject[name] = function(self, ...)
                    return self, aimed(self, fn, ...)
                end
            else
                WindowObject[name] = function(self, ...)
                    return aimed(self, fn, ...)
                end
            end
        end
    end
end

-- The id given in the `create` flags ('main' for the main window, nil without one).
function WindowObject:getId()
    return self._id
end

function WindowObject:isMain()
    return self._record.main == true
end

-- Runs `call(platform)` with window calls aimed at this window (no GL switch).
function WindowObject:call(fn)
    return aimed(self, fn, platform)
end

-- Renders `fn` into this window and presents it; clear it yourself with graphics.clear().
function WindowObject:draw(fn)
    assert(self._record.raw, 'The window is closed')
    katsa.graphics.drawToWindow(self._record, fn)
end

function WindowObject:isFocused()
    return self:hasFocus()
end

-- True once the user asked to close it (the window stays open until close() is called).
function WindowObject:isCloseRequested()
    return self._record.closeRequested == true
end

-- `listener(name, ...)` receives the events of this window under the names of the katsa
-- callbacks ('mousepressed', 'keypressed', 'textinput', 'resize', 'focus', 'close'...). A window
-- that runs a scene (`runScene`) gives them to the scene instead.
function WindowObject:setListener(listener)
    self._record.listener = listener
    return self
end

return WindowObject
