local Traceback = require('./util.traceback')
local Describe = require('../core.util.describe')

-- A list of callbacks that are called together. `Signal` is a global in projects:
--   local died = Signal.new()
--   local connection = died:connect(function(killer) end)
--   died:emit(killer)
--   connection:disconnect()
--
-- Rules every signal keeps:
--   * callbacks run in connection order;
--   * a callback connected during an emission first runs on the next one;
--   * a disconnect takes effect at once, even in the middle of an emission;
--   * an emission may start another emission of the same signal;
--   * an error in a callback does not stop the others: the first one is raised after all ran, with
--     the stack of the callback (not of the emit).
local Signal = {}
Signal.__index = Signal

local Connection = {}
Connection.__index = Connection

-- Drops disconnected entries. Only called while no emission walks the list: an emission relies on
-- positions staying put.
local function compact(self)
    local write = 1
    for read = 1, #self do
        local connection = self[read]
        if connection.connected then
            self[write] = connection
            write = write + 1
        end
    end
    for index = #self, write, -1 do
        self[index] = nil
    end
    self.dirty = false
end

-- Disconnects the connections of `callback`, or every connection when `callback` is nil. Returns
-- how many were disconnected.
local function release(self, callback)
    local removed = 0
    self.depth = self.depth + 1
    for index = 1, #self do
        local connection = self[index]
        if
            connection.connected
            and (callback == nil or (connection.original or connection.callback) == callback)
        then
            connection:disconnect()
            removed = removed + 1
        end
    end
    self.depth = self.depth - 1
    if self.depth == 0 and self.dirty then
        compact(self)
    end
    return removed
end

function Signal.new()
    return setmetatable({ depth = 0, dirty = false }, Signal)
end

-- Calls `callback(...)` on every emission. Returns the connection.
function Signal:connect(callback)
    if not (type(callback) == 'function') then
        error('Signal:connect needs a function, got ' .. Describe.value(callback))
    end
    local connection =
        setmetatable({ connected = true, callback = callback, signal = self }, Connection)
    self[#self + 1] = connection
    return connection
end

-- Like connect, but the callback runs once and disconnects itself before it is called.
function Signal:once(callback)
    if not (type(callback) == 'function') then
        error('Signal:once needs a function, got ' .. Describe.value(callback))
    end
    local connection
    connection = self:connect(function(...)
        connection:disconnect()
        return callback(...)
    end)
    connection.original = callback
    return connection
end

-- Disconnects every connection of `callback`; returns how many there were.
function Signal:disconnect(callback)
    if not (type(callback) == 'function') then
        error(
            'Signal:disconnect needs the function that was connected, got '
                .. Describe.value(callback)
        )
    end
    return release(self, callback)
end

-- Disconnects everything (a node does this when it is destroyed).
function Signal:clear()
    return release(self, nil)
end

function Signal:isConnected(callback)
    for index = 1, #self do
        local connection = self[index]
        if connection.connected and (connection.original or connection.callback) == callback then
            return true
        end
    end
    return false
end

-- Whether any callback is connected. UI hit-testing asks this for every node, so it stays a length
-- check while no emission is running.
function Signal:hasConnections()
    if self.depth == 0 then
        return #self > 0
    end
    for index = 1, #self do
        if self[index].connected then
            return true
        end
    end
    return false
end

function Signal:emit(...)
    local count = #self
    if count == 0 then
        return
    end
    self.depth = self.depth + 1
    local failure
    for index = 1, count do
        local connection = self[index]
        if connection.connected then
            local ok, message = xpcall(connection.callback, Traceback.handler, ...)
            if not ok and failure == nil then
                failure = message
            end
        end
    end
    self.depth = self.depth - 1
    if self.depth == 0 and self.dirty then
        compact(self)
    end
    if failure ~= nil then
        error(failure, 0)
    end
end

function Connection:disconnect()
    if not self.connected then
        return
    end
    local signal = self.signal
    self.connected, self.callback, self.signal = false, nil, nil
    signal.dirty = true
    if signal.depth == 0 then
        compact(signal)
    end
end

return Signal
