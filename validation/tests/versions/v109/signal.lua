-- Signal runs callbacks in order, survives changes during an emission and keeps the first error;
-- the value classes and Signal are globals in projects.
local Globals = require('source.engine.core.globals')

local Module = {}

function Module.run(self)
    local seen = {}
    local signal = Signal.new()
    local first = signal:connect(function(a, b)
        seen[#seen + 1] = 'a' .. a .. b
        -- Connected during an emission: runs from the next one.
        signal:connect(function()
            seen[#seen + 1] = 'late'
        end)
    end)
    signal:connect(function()
        seen[#seen + 1] = 'b'
    end)
    signal:emit(1, 2)
    self:check(table.concat(seen, ',') == 'a12,b', 'Callbacks run in order; a new one waits')
    signal:emit(3, 4)
    self:check(seen[#seen] == 'late' and #seen == 5, 'A callback connected earlier runs next time')

    seen = {}
    local gone = Signal.new()
    local second
    gone:connect(function()
        second:disconnect()
        seen[#seen + 1] = 'one'
    end)
    second = gone:connect(function()
        seen[#seen + 1] = 'two'
    end)
    gone:emit()
    self:check(#seen == 1 and not second.connected, 'A disconnect inside an emission is at once')

    local count, once = 0, Signal.new()
    local function bump()
        count = count + 1
    end
    once:once(bump)
    once:emit()
    once:emit()
    self:check(count == 1 and not once:hasConnections(), 'once runs one time and disconnects')
    once:connect(bump)
    self:check(once:isConnected(bump), 'isConnected finds a connected function')
    self:check(
        once:disconnect(bump) == 1 and not once:isConnected(bump),
        'disconnect(fn) removes it'
    )

    local ran, failing = false, Signal.new()
    failing:connect(function()
        error('boom', 0)
    end)
    failing:connect(function()
        ran = true
    end)
    local ok, message = pcall(failing.emit, failing)
    self:check(ran and not ok and tostring(message):find('boom'), 'An error does not stop the rest')
    self:check(tostring(message):find('stack traceback', 1, true), 'The error keeps the stack')

    local nested, depth = Signal.new(), 0
    nested:connect(function()
        depth = depth + 1
        if depth < 3 then
            nested:emit()
        end
    end)
    nested:emit()
    self:check(depth == 3, 'A callback may emit the same signal again')
    first:disconnect()
    signal:clear()
    self:check(not signal:hasConnections(), 'clear disconnects everything')

    for name, path in pairs(Globals.list()) do
        self:check(rawget(_G, name) == require(path), name .. ' is a global of ' .. path)
    end
    local env = { CFrame = 'mine' }
    Globals.install(env)
    self:check(env.CFrame == 'mine' and env.Vector3 == Vector3, 'Install keeps user globals')
end

return Module
