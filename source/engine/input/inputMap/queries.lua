local Describe = require('../../core.util.describe')
-- Per-frame edges, listeners and what gameplay asks: strengths, axes and vectors.
local ipairs = require('source.engine.math.array').ipairs
local pairs = require('source.engine.math.array').pairs
local Vector2 = require('source.engine.math.vector2')
local Signal = require('source.engine.core.signal')
local InputMap = require('./class')
local Actions = require('./actions')

local get = Actions.get

-- Publishes the edges collected since the last call and runs the listeners. Call once per frame,
-- before gameplay reads the map.
function InputMap:update()
    self.frame = self.frame + 1
    self.pressedNow, self.pressedNext = self.pressedNext, self.pressedNow
    self.releasedNow, self.releasedNext = self.releasedNext, self.releasedNow
    for name in pairs(self.pressedNext) do
        self.pressedNext[name] = nil
    end
    for name in pairs(self.releasedNext) do
        self.releasedNext[name] = nil
    end
    for name in pairs(self.pressedNow) do
        local signals = self.listeners[name]
        if signals then
            signals.pressed:emit(name)
        end
    end
    for name in pairs(self.releasedNow) do
        local signals = self.listeners[name]
        if signals then
            signals.released:emit(name)
        end
    end
end

-- Listeners are engine signals, so a listener may disconnect itself (or another one) while they
-- run, and an error in one does not stop the others.
local function connect(self, name, callback, phase)
    get(self, name)
    if not (type(callback) == 'function') then
        error('listener needs a callback, got ' .. Describe.value(callback))
    end
    local signals = self.listeners[name]
    if not signals then
        signals = { pressed = Signal.new(), released = Signal.new() }
        self.listeners[name] = signals
    end
    return signals[phase]:connect(callback)
end

-- Runs `callback(name)` when the action is pressed. Returns a connection with :disconnect().
function InputMap:onPressed(name, callback)
    return connect(self, name, callback, 'pressed')
end

function InputMap:onReleased(name, callback)
    return connect(self, name, callback, 'released')
end

function InputMap:isDown(name)
    return get(self, name).down
end

-- True for the update that follows the press (`justReleased` likewise), even when the key was
-- released again before that update.
function InputMap:justPressed(name)
    get(self, name)
    return self.pressedNow[name] == true
end

function InputMap:justReleased(name)
    get(self, name)
    return self.releasedNow[name] == true
end

-- 0 while up; keys give 1, an axis gives its travel past the deadzone rescaled to 0..1.
function InputMap:getStrength(name)
    return get(self, name).strength
end

-- Strength before the deadzone, 0..1: what a stick reports. `getVector` works on it.
function InputMap:getRawStrength(name)
    return get(self, name).raw
end

-- `positive` minus `negative`, -1..1: map:getAxis('left', 'right').
function InputMap:getAxis(negative, positive)
    return self:getStrength(positive) - self:getStrength(negative)
end

local function vectorOf(self, left, right, up, down, out)
    local x = self:getRawStrength(right) - self:getRawStrength(left)
    local y = self:getRawStrength(down) - self:getRawStrength(up)
    local zone = (
        self:getDeadzone(left)
        + self:getDeadzone(right)
        + self:getDeadzone(up)
        + self:getDeadzone(down)
    ) / 4
    local length = math.sqrt(x * x + y * y)
    if length <= zone or length == 0 then
        x, y = 0, 0
    else
        local scale = math.min(1, (length - zone) / (1 - zone)) / length
        x, y = x * scale, y * scale
    end
    return x, y
end

-- A vector from four actions (x = right - left, y = down - up), as Godot's Input.get_vector:
-- the deadzone cuts the vector as a whole (round, not square), the length is at most 1, so a stick
-- pushed a little left and up gives a short vector pointing there. Fills `out` (an array {x, y})
-- or returns a new Vector2. Y grows downwards like the screen; for a Y-up world use getWorldVector.
function InputMap:getVector(left, right, up, down, out)
    local x, y = vectorOf(self, left, right, up, down)
    if out then
        out[1], out[2] = x, y
        return out
    end
    return Vector2.new(x, y)
end

-- The same vector with Y up (y = up - down), the axes of Node2D and Node3D worlds.
function InputMap:getWorldVector(left, right, up, down, out)
    local x, y = vectorOf(self, left, right, up, down)
    if out then
        out[1], out[2] = x, -y
        return out
    end
    return Vector2.new(x, -y)
end

-- Sets four actions from a vector (an array or Vector2), the way a stick would: `{ -0.3, -0.5 }`
-- presses `left` at 0.3 and `up` at 0.5. For on-screen sticks; `releaseVector` lets go.
function InputMap:pressVector(left, right, up, down, vector)
    local x, y = vector[1], vector[2]
    self:pressAction(left, x < 0 and -x or 0)
    self:pressAction(right, x > 0 and x or 0)
    self:pressAction(up, y < 0 and -y or 0)
    self:pressAction(down, y > 0 and y or 0)
    return self
end

function InputMap:releaseVector(left, right, up, down)
    for _, name in ipairs({ left, right, up, down }) do
        self:releaseAction(name)
    end
    return self
end
