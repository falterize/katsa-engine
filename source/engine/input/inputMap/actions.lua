-- Defining and editing actions and their bindings.
local ipairs = require('source.engine.math.array').ipairs
local pairs = require('source.engine.math.array').pairs
local InputMap = require('./class')
local Events = require('./events')

local DEFAULT_DEADZONE, parseBinding = Events.DEFAULT_DEADZONE, Events.parseBinding

function InputMap.new(definitions)
    local self = setmetatable({
        actions = {}, -- name -> { bindings, deadzone, raw, strength, down, virtual }
        order = {}, -- names in definition order
        atoms = {}, -- event -> { any = strength, [pad] = strength }
        index = nil, -- event -> bindings that use it, rebuilt when a binding changes
        axes = {}, -- gamepad axes some action listens to (read by pollGamepads)
        polledPads = 0,
        pressedNow = {},
        releasedNow = {},
        pressedNext = {},
        releasedNext = {},
        listeners = {},
    }, InputMap)
    if definitions then
        self:loadData(definitions)
    end
    return self
end

local function get(self, name)
    return assert(self.actions[name], 'Unknown input action "' .. tostring(name) .. '"')
end

local function entryList(events)
    -- One binding on its own: a string, or a table with a deadzone ({ 'axis:leftx.left', deadzone = 0.4 }).
    if type(events) == 'string' or type(events) == 'table' and events.deadzone ~= nil then
        return { events }
    end
    return events or {}
end

-- Defines an action. `deadzone` (0..1, default 0.2) is how far an axis must travel before the
-- binding counts as down. Defining a name twice is an error: use `setEvents` to rebind.
function InputMap:addAction(name, events, deadzone)
    assert(type(name) == 'string' and name ~= '', 'Input action name must be a non-empty string')
    assert(not self.actions[name], 'Input action "' .. name .. '" already exists')
    local action = {
        name = name,
        bindings = {},
        raw = 0,
        strength = 0,
        down = false,
        deadzone = DEFAULT_DEADZONE,
    }
    self.actions[name], self.order[#self.order + 1] = action, name
    if deadzone then
        self:setDeadzone(name, deadzone)
    end
    return self:setEvents(name, events)
end

-- Adds the actions of `definitions` (the toData format) that do not exist yet and returns their
-- names. Rebinding the player made is kept: a scene's defaults never overwrite an action.
function InputMap:addMissing(definitions)
    local added = {}
    for name, entry in pairs(definitions or {}) do
        if not self.actions[name] then
            local events, deadzone = entry, nil
            if type(entry) == 'table' and entry.events then
                events, deadzone = entry.events, entry.deadzone
            end
            self:addAction(name, events, deadzone)
            added[#added + 1] = name
        end
    end
    return added
end

-- Replaces every binding of an action (the rebinding call).
function InputMap:setEvents(name, events)
    local action = get(self, name)
    action.bindings = {}
    for _, entry in ipairs(entryList(events)) do
        local binding = parseBinding(entry)
        binding.action = action
        action.bindings[#action.bindings + 1] = binding
    end
    self.index = nil
    self:refresh(action)
    return self
end

function InputMap:setDeadzone(name, deadzone)
    assert(
        type(deadzone) == 'number' and deadzone >= 0 and deadzone < 1,
        'deadzone must be in 0..1'
    )
    local action = get(self, name)
    action.deadzone = deadzone
    self:refresh(action)
    return self
end

function InputMap:getDeadzone(name)
    return get(self, name).deadzone
end

function InputMap:hasAction(name)
    return self.actions[name] ~= nil
end

function InputMap:getActions()
    local list = {}
    for i, name in ipairs(self.order) do
        list[i] = name
    end
    return list
end

-- The binding texts of an action (a copy): 'key:space', 'key:ctrl+key:s', 'pad:a@2'.
function InputMap:getEvents(name)
    local list = {}
    for i, binding in ipairs(get(self, name).bindings) do
        list[i] = binding.text
    end
    return list
end

-- Adds one binding (a string or `{ text, deadzone = n }`); binding the same one twice is harmless.
function InputMap:addEvent(name, event)
    local action = get(self, name)
    local binding = parseBinding(event)
    for _, known in ipairs(action.bindings) do
        if known.text == binding.text then
            return self
        end
    end
    binding.action = action
    action.bindings[#action.bindings + 1] = binding
    self.index = nil
    self:refresh(action)
    return self
end

function InputMap:removeEvent(name, event)
    local action = get(self, name)
    local text = parseBinding(event).text
    for i, binding in ipairs(action.bindings) do
        if binding.text == text then
            table.remove(action.bindings, i)
            self.index = nil
            self:refresh(action)
            break
        end
    end
    return self
end

-- Removes every binding of an action but keeps the action (a rebinding screen starts here).
function InputMap:clearEvents(name)
    return self:setEvents(name, {})
end

function InputMap:removeAction(name)
    if not self.actions[name] then
        return self
    end
    self.actions[name], self.listeners[name] = nil, nil
    for i, known in ipairs(self.order) do
        if known == name then
            table.remove(self.order, i)
            break
        end
    end
    self.index = nil
    return self
end

-- Rebuilds event -> bindings, and the list of gamepad axes the owner has to read.
local function buildIndex(self)
    local index, axes = {}, {}
    for _, action in pairs(self.actions) do
        for _, binding in ipairs(action.bindings) do
            for _, part in ipairs(binding.parts) do
                local list = index[part.atom]
                if not list then
                    list = {}
                    index[part.atom] = list
                end
                list[#list + 1] = binding
                local axis = part.atom:match('^axis:(%a+)')
                if axis then
                    axes[axis] = true
                end
            end
        end
    end
    self.index, self.axes = index, axes
    return index
end

return { get = get, buildIndex = buildIndex }
