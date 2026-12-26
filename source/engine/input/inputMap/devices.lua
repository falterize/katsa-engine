local Describe = require('../../core.util.describe')
-- Device input: events, axes and gamepads feed the actions; code-driven presses; rebinding capture.
local ipairs = require('source.engine.math.array').ipairs
local pairs = require('source.engine.math.array').pairs
local InputMap = require('./class')
local Actions = require('./actions')

local AXES = require('./events').AXES
local get, buildIndex = Actions.get, Actions.buildIndex

-- Strength of one part right now: the strength of its event on its pad (any pad when none).
local function partValue(self, part)
    local state = self.atoms[part.atom]
    if not state then
        return 0
    end
    return part.pad and state[part.pad] or part.pad == nil and state.any or 0
end

-- Strength of a binding: a chord is as strong as its weakest part.
local function bindingValue(self, binding)
    local value = 1
    for _, part in ipairs(binding.parts) do
        local partStrength = partValue(self, part)
        if partStrength < value then
            value = partStrength
        end
    end
    return value
end

local function isDown(self, binding)
    local value = bindingValue(self, binding)
    return value > 0 and value >= (binding.deadzone or binding.action.deadzone)
end

-- `a` outranks `b`: the higher priority of its action, then the longer chord.
local function outranks(a, b)
    local first, second = a.action.priority, b.action.priority
    if first ~= second then
        return first > second
    end
    return #a.parts > #b.parts
end

-- True when a consuming action that outranks `binding` is holding one of its events.
local function consumed(self, binding)
    local index = self.index or buildIndex(self)
    if not self.claims then
        return false
    end
    for _, part in ipairs(binding.parts) do
        for _, other in ipairs(index[part.atom] or {}) do
            if
                other.action ~= binding.action
                and other.action.consume
                and outranks(other, binding)
                and isDown(self, other)
            then
                return true
            end
        end
    end
    return false
end

-- Recomputes an action from its bindings (the strongest wins) and records the edge when it
-- changed. `raw` ignores the deadzone.
local function recompute(self, action)
    local raw, strength = 0, 0
    local function consider(value, deadzone)
        if value > raw then
            raw = value
        end
        if value > 0 and value >= deadzone then
            local scaled = (value - deadzone) / (1 - deadzone)
            if scaled > strength then
                strength = scaled
            end
        end
    end
    for _, binding in ipairs(action.bindings) do
        if not consumed(self, binding) then
            consider(bindingValue(self, binding), binding.deadzone or action.deadzone)
        end
    end
    if action.virtual then
        consider(action.virtual, action.deadzone)
    end
    action.raw, action.strength = raw, strength
    local down = strength > 0
    if down ~= action.down then
        action.down = down
        if down then
            self.pressedNext[action.name] = true
        else
            self.releasedNext[action.name] = true
        end
    end
end

-- Refreshes an action; a consuming one also refreshes the actions that share its events, because
-- it may have just taken them (or given them back).
function InputMap:refresh(action)
    recompute(self, action)
    if action.consume then
        local index = self.index or buildIndex(self)
        for _, binding in ipairs(action.bindings) do
            for _, part in ipairs(binding.parts) do
                for _, other in ipairs(index[part.atom] or {}) do
                    if other.action ~= action then
                        recompute(self, other.action)
                    end
                end
            end
        end
    end
end

-- After a priority or consume change: every action is recomputed against the new ranking.
function InputMap:rearbitrate()
    for _, action in pairs(self.actions) do
        recompute(self, action)
    end
    return self
end

-- Device input: `strength` 0 releases the event, 1 is a plain press, axes pass their travel.
-- `pad` is the gamepad number (1-based) for pad and axis events. While `listenForEvent` waits,
-- the first pressed event goes to the listener and reaches no action.
function InputMap:setEventStrength(event, strength, pad)
    local capture = self.capture
    if capture then
        if strength >= 0.5 then
            self.capture = nil
            capture(event)
        end
        return
    end
    local state = self.atoms[event]
    if not state then
        state = { any = 0 }
        self.atoms[event] = state
    end
    local before = state.any
    if pad then
        state[pad] = strength
        local strongest = 0
        for key, value in pairs(state) do
            if key ~= 'any' and value > strongest then
                strongest = value
            end
        end
        state.any = strongest
    else
        state.any = strength
    end
    local bindings = (self.index or buildIndex(self))[event]
    if not bindings or before == state.any and not pad then
        return
    end
    for i = 1, #bindings do
        self:refresh(bindings[i].action)
    end
end

-- A gamepad axis value -1..1 becomes the events of its two directions (a trigger has one).
function InputMap:setAxisValue(axis, value, pad)
    local directions = AXES[axis]
    if not (directions ~= nil) then
        error('Unknown gamepad axis "' .. tostring(axis) .. '"')
    end
    if directions then
        self:setEventStrength(
            'axis:' .. axis .. '.' .. directions[1],
            value < 0 and -value or 0,
            pad
        )
        self:setEventStrength(
            'axis:' .. axis .. '.' .. directions[2],
            value > 0 and value or 0,
            pad
        )
    else
        self:setEventStrength('axis:' .. axis, value > 0 and value or 0, pad)
    end
end

-- Reads every connected pad for the axes some action listens to. `gamepads` is katsa.gamepad
-- (getCount, byIndex). Pads that disappeared read zero once, so no direction stays stuck.
function InputMap:pollGamepads(gamepads)
    if not self.index then
        buildIndex(self)
    end
    local count = gamepads.getCount()
    local polled = count > self.polledPads and count or self.polledPads
    for number = 1, polled do
        local pad = number <= count and gamepads.byIndex(number) or nil
        for axis in pairs(self.axes) do
            self:setAxisValue(axis, pad and pad:getAxis(axis) or 0, number)
        end
    end
    self.polledPads = count
end

-- A momentary event (a wheel notch): pressed and released at once.
function InputMap:tapEvent(event)
    self:setEventStrength(event, 1)
    self:setEventStrength(event, 0)
end

-- Code-driven input, for on-screen buttons and tests: the action behaves as if one of its own
-- bindings was pressed, whatever it is bound to. `strength` is 0..1 (default 1) like an axis.
-- Pressed from code stays down until `releaseAction`, independent of real devices.
function InputMap:pressAction(name, strength)
    local action = get(self, name)
    action.virtual = strength or 1
    self:refresh(action)
    return self
end

function InputMap:releaseAction(name)
    local action = get(self, name)
    action.virtual = nil
    self:refresh(action)
    return self
end

-- Press and release in one go: the action reports `justPressed` and `justReleased` next update.
function InputMap:triggerAction(name)
    return self:pressAction(name):releaseAction(name)
end

-- Calls `callback(event)` once with the next pressed event, for "press a key to rebind". The event
-- is consumed: no action sees it. Returns false while another listen is waiting.
function InputMap:listenForEvent(callback)
    if not (type(callback) == 'function') then
        error('listenForEvent needs a callback, got ' .. Describe.value(callback))
    end
    if self.capture then
        return false
    end
    self.capture = callback
    return true
end

function InputMap:cancelListen()
    self.capture = nil
end
