-- The windows of katsa.window beyond the main one: creating them, finding them by id, the window
-- the calls are aimed at, and the delivery of messages and events between windows.
local WindowObject = require('./windowObject')

local WindowRegistry = {}

local MAIN_ID = 'main'
local named = {} -- id -> window made with `create(..., { id = ... })`
local bySystemId = {} -- the system's window id -> window, for event delivery
local mainWindow
local platform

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

-- Called when the platform backend is set: the main window becomes an object.
function WindowRegistry.setPlatform(p)
    platform = p
    mainWindow = WindowObject.new(mainRecord(), MAIN_ID, nil)
end

-- Forgets a window the platform destroyed.
function WindowRegistry.forget(record)
    bySystemId[record.id] = nil
end

-- Adds create, get, current, with, getIds, getWindows, broadcast, flushMessages and deliver.
function WindowRegistry.install(Window)
    -- Creates another window on the same graphics context. flags: title, x, y, resizable,
    -- borderless, alwaysontop, hidden, opacity, fullscreen, minwidth/minheight, owner (default
    -- true: the window stays above the main window without being topmost), id (see `get`), parent
    -- (a window or id: the window stays above it and closes with it), modal (blocks input to the
    -- parent), quitonclose (the program quits when the user closes it). Returns the window, which
    -- has every method of the main window, or nil and a message.
    function Window.create(width, height, flags)
        assert(platform and Window.isOpen(), 'Open the main window before creating another one')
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

    -- The window with this id: the id given in `create` flags (a string, number or any other
    -- value), or 'main' (the default) for the main window. The returned object has the same methods
    -- for both (`window:setBounds(...)`, `window:getSize()`, `window:runScene(...)`...). Returns
    -- nil for an unknown or closed window.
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

    -- Runs `fn` with the plain `katsa.window.*` calls (setBounds, getSize, setTitle...) aimed at
    -- the window with this id, then aims them back. `with` returns what `fn` returns (up to four
    -- values):
    --   katsa.window.with('tools', function()
    --       katsa.window.setBounds(300, 200, 260, 170)
    --       katsa.window.setTitle('Tools')
    --   end)
    -- The same aiming is in place inside `window:draw(fn)` and the callbacks of a window's scene,
    -- so such a scene calls katsa.window.* for its own window.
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

    -- Hands an event of another window (see Platform:translateFor) to that window: its listener
    -- gets `listener(name, ...)` with the platform aimed at the window. Called by the frame loop.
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
end

return WindowRegistry
