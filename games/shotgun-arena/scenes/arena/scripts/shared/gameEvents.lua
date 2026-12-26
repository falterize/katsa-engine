-- A small event bus. Gameplay code announces what happened (`shot`, `pelletHit`, `landed`...) and
-- effects, sound, interface and the network layer listen. Nothing that emits knows who listens,
-- which is what keeps every feature a separate module and lets a server run the same gameplay
-- without any of the listeners. Pure Lua: no engine calls.
local GameEvents = { className = 'GameEvents' }
GameEvents.__index = GameEvents

function GameEvents.new()
    return setmetatable({ signals = {} }, GameEvents)
end

local function signalOf(self, name)
    local signal = self.signals[name]
    if not signal then
        signal = Signal.new()
        self.signals[name] = signal
    end
    return signal
end

-- Calls `callback(...)` every time `name` is emitted. Returns the connection.
function GameEvents:on(name, callback)
    return signalOf(self, name):connect(callback)
end

function GameEvents:emit(name, ...)
    local signal = self.signals[name]
    if signal then
        signal:emit(...)
    end
end

function GameEvents:release()
    for _, signal in pairs(self.signals) do
        signal:clear()
    end
    self.signals = {}
end

return GameEvents
