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
    setPlatform = true,
    onModeSet = true,
    setMode = true,
    isOpen = true,
    create = true,
    get = true,
    getIds = true,
    with = true,
    current = true,
    deliver = true,
    close = true,
    moveWindows = true,
    getDisplayCount = true,
    getDisplayBounds = true,
    getDesktopSize = true,
    install = true,
    getWindows = true,
    broadcast = true,
    flushMessages = true,
    getCapabilities = true,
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

-- A stable name for the window: its id, or 'main', or 'window-<number>' without one. Log entries
-- carry it (`entry.window`).
function WindowObject:getKey()
    if self._record.main then
        return 'main'
    end
    return self._id ~= nil and tostring(self._id) or ('window-' .. tostring(self._record.id))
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

-- Messages between windows -----------------------------------------------------------------------
-- `window:send(name, ...)` queues a message; it is delivered at the start of the next frame, run
-- in the receiving window (the platform is aimed at it), never from the middle of the sender's own
-- frame. `window:on(name, fn)` receives it; with no handler for the name the window's scene gets
-- `scene:message(name, ...)`. `katsa.window.broadcast(name, ...)` sends to every other window.

function WindowObject:send(name, ...)
    assert(self:isOpen(), 'The window is closed')
    local record = self._record
    local inbox = record.inbox or {}
    record.inbox = inbox
    inbox[#inbox + 1] = { name = name, n = select('#', ...), ... }
    return self
end

-- Returns a function that removes the handler again.
function WindowObject:on(name, handler)
    local record = self._record
    local handlers = record.handlers or {}
    record.handlers = handlers
    local list = handlers[name] or {}
    handlers[name] = list
    list[#list + 1] = handler
    return function()
        for index, other in ipairs(list) do
            if other == handler then
                table.remove(list, index)
                return
            end
        end
    end
end

local function receive(self, message)
    local record = self._record
    local list = record.handlers and record.handlers[message.name]
    if list and #list > 0 then
        for _, handler in ipairs({ unpack(list) }) do
            handler(unpack(message, 1, message.n))
        end
    elseif record.host then
        record.host.manager:dispatch('message', message.name, unpack(message, 1, message.n))
    end
end

-- Hands one batch of messages to the window's scene. Kept out of `deliverMessages`, which runs every
-- frame for every window: LuaJIT does not compile a function that defines a closure on any of its
-- return paths (bytecode UCLO).
local function deliver(self, inbox)
    self:call(function()
        for _, message in ipairs(inbox) do
            local ok, failure = pcall(receive, self, message)
            if not ok then
                katsa.log.warn(
                    ('Window message "%s" failed: %s'):format(
                        tostring(message.name),
                        tostring(failure)
                    ),
                    'window'
                )
            end
        end
    end)
end

-- Delivers the queued messages; the frame loop does it before the scenes update.
function WindowObject:deliverMessages()
    local record = self._record
    local inbox = record.inbox
    if not inbox or #inbox == 0 or not record.raw then
        return
    end
    record.inbox = nil
    deliver(self, inbox)
end

-- Parent, children, modality ---------------------------------------------------------------------
-- A window's parent defaults to the main window. A child stays above its parent (the system's
-- owner relation), closes with it, and a modal child blocks input to its parent and ancestors.

local function parentOf(window)
    if window._record.main then
        return nil
    end
    return window._record.parent or katsa.window.get('main')
end

-- `parent` is a window or an id; nil goes back to the main window.
function WindowObject:setParent(parent)
    local record = self._record
    assert(not record.main, 'The main window has no parent')
    if parent ~= nil and type(parent) ~= 'table' then
        parent = assert(katsa.window.get(parent), 'No window with the id ' .. tostring(parent))
    end
    assert(parent ~= self, 'A window cannot be its own parent')
    local walk = parent
    while walk do
        assert(walk ~= self, 'A window cannot be the parent of its own parent')
        walk = walk._record.parent
    end
    record.parent = parent
    local owner = parent and parent._record.raw or platform.mainWindow or platform.window
    record.owned = platform:setOwner(record.raw, owner)
    return self
end

function WindowObject:getParent()
    return parentOf(self)
end

function WindowObject:getChildren()
    local children = {}
    for _, window in ipairs(katsa.window.getWindows()) do
        if parentOf(window) == self then
            children[#children + 1] = window
        end
    end
    return children
end

-- A modal window blocks input to its parent (and the parent's own parents) until it is closed;
-- pressing the blocked window brings the modal one to the front.
local modals = 0 -- open modal windows; lets the common case (none) skip the search

function WindowObject:setModal(modal)
    local record = self._record
    assert(not record.main, 'The main window cannot be modal')
    modal = modal == true
    if modal ~= (record.modal == true) then
        modals = modals + (modal and 1 or -1)
    end
    record.modal = modal
    if modal then
        self:focus()
    end
    return self
end

function WindowObject:isModal()
    return self._record.modal == true
end

-- Whether a modal window sits above this one, and which one.
function WindowObject:isBlocked()
    if modals == 0 then
        return false
    end
    for _, window in ipairs(katsa.window.getWindows()) do
        if window._record.modal then
            local walk = parentOf(window)
            while walk do
                if walk == self then
                    return true, window
                end
                walk = parentOf(walk)
            end
        end
    end
    return false
end

-- Closing this window by the user's hand ends the program too. The default is true for the main
-- window and false for the others; any window can be switched (nil restores the default). When the
-- main window is switched off, closing it only hides it and the program runs on until a window that
-- quits on close is closed, or no window is left.
function WindowObject:setQuitOnClose(quit)
    if quit == nil then
        self._record.quitOnClose = nil
    else
        self._record.quitOnClose = quit == true
    end
    return self
end

function WindowObject:getQuitOnClose()
    local flag = self._record.quitOnClose
    if flag == nil then
        return self._record.main == true
    end
    return flag
end

return WindowObject
