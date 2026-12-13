local ipairs = require('../../math.array').ipairs
local pairs = require('../../math.array').pairs

local Signals = {}

-- Signal names the engine emits itself. A custom signal may use any other name; this list only
-- lets `connect` spot a near miss (wrong case, a past tense such as 'clicked').
local engineNames, byLower = {}, {}
for name in
    ([[afterRender afterUI afterUpdate arrived attributeChanged beforeUI beforeUpdate broken cancel
    changed click closeRequested closed completed created descendantAdded exit finished focusLost
    focused linkReached looped marker opened parentChanged pathFailed press propertyChanged
    ready release resized resumed started stateChanged stopped submitted textChanged triggerEnter
    triggerExit]]):gmatch('%a+')
do
    engineNames[name] = true
    byLower[name:lower()] = name
end
local warned = {}

-- The engine name `event` probably meant, or nil when it is a valid or a custom name.
function Signals.suggest(event)
    if engineNames[event] then
        return nil
    end
    local lower = event:lower()
    return byLower[lower] or byLower[lower:gsub('ed$', ''):gsub('d$', '')]
end

local function compact(list)
    local write = 1
    for _, connection in ipairs(list) do
        if connection.connected then
            list[write] = connection
            write = write + 1
        end
    end
    for i = #list, write, -1 do
        list[i] = nil
    end
end

-- Connects a callback to a signal by name: node:connect('click', function(...) end). Returns a
-- connection with a disconnect method. A new callback first runs on the next emission of the
-- signal.
function Signals.connect(self, event, callback)
    assert(not self.destroyed and not self._destroying, 'Cannot connect to a closing node')
    assert(
        type(event) == 'string' and type(callback) == 'function',
        'Events require a name and callback'
    )
    local suggestion = not warned[event] and Signals.suggest(event)
    if suggestion then
        warned[event] = true
        katsa.log.warn(
            ("%s: the engine has no signal '%s'; did you mean '%s'?"):format(
                tostring(self.name or self.className),
                event,
                suggestion
            )
        )
    end
    self._signals = self._signals or {}
    local list = self._signals[event]
    if not list then
        list = { depth = 0 }
        self._signals[event] = list
    end
    if list.depth == 0 then
        compact(list)
    end
    local connection = { connected = true, callback = callback }

    function connection:disconnect()
        self.connected, self.callback = false, nil
    end
    list[#list + 1] = connection
    return connection
end

-- Whether the event has at least one live connection (UI hit-testing treats such nodes as input
-- targets).
function Signals.hasConnections(self, event)
    local list = self._signals and self._signals[event]
    if list then
        for _, connection in ipairs(list) do
            if connection.connected then
                return true
            end
        end
    end
    return false
end

-- Fires a signal: calls every connected callback with the given arguments, in connection order. An
-- error in a callback is raised after all callbacks ran.
function Signals.emit(self, event, ...)
    local list = self._signals and self._signals[event]
    if not list then
        return
    end
    list.depth = list.depth + 1
    local firstError
    -- Newly connected callbacks wait for the next emission; disconnections
    -- take effect immediately. Nested emission has its own starting count.
    local count = #list
    for i = 1, count do
        local connection = list[i]
        if connection and connection.connected then
            local ok, message = pcall(connection.callback, ...)
            if not ok then
                firstError = firstError or message
            end
        end
    end
    list.depth = list.depth - 1
    if list.depth == 0 then
        compact(list)
    end
    if firstError then
        error(firstError, 0)
    end
end

function Signals.clear(self)
    if self._signals then
        for _, list in pairs(self._signals) do
            for _, connection in ipairs(list) do
                connection:disconnect()
            end
        end
        self._signals = nil
    end
end

return Signals
