local Describe = require('../../core.util.describe')
-- Defining and editing actions and their bindings.
local ipairs = require('source.engine.math.array').ipairs
local pairs = require('source.engine.math.array').pairs
local InputMap = require('./class')
local Events = require('./events')

local DEFAULT_DEADZONE, parseBinding = Events.DEFAULT_DEADZONE, Events.parseBinding

function InputMap.new(definitions)
    local self = setmetatable({
        actions = {}, -- name -> { bindings, deadzone, priority, consume, raw, strength, down, virtual }
        order = {}, -- names in definition order
        atoms = {}, -- event -> { any = strength, [pad] = strength }
        index = nil, -- event -> bindings that use it, rebuilt when a binding changes
        claims = false, -- some action consumes events (priority arbitration is needed)
        axes = {}, -- gamepad axes some action listens to (read by pollGamepads)
        polledPads = 0,
        frame = 0, -- counts `update` calls (consumers that must act once per published frame)
        pressedNow = {},
        releasedNow = {},
        pressedNext = {},
        releasedNext = {},
        listeners = {},
        sceneUses = {}, -- action added by scenes -> how many open scenes declare it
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

-- The two shapes an action takes in data: a binding list, or `{ events = {...}, deadzone = n,
-- priority = n, consume = bool }`. Returns the events and the options table.
local function split(entry)
    if type(entry) == 'table' and entry.events then
        return entry.events, entry
    end
    return entry, nil
end

-- Applies the options of an action: `deadzone` (0..1, default 0.2) is how far an axis must travel
-- before a binding counts as down; `priority` (default 0) and `consume` (default false) decide who
-- gets an event that several actions share (see `setPriority`). A bare number is the deadzone.
function InputMap:configure(name, options)
    if type(options) == 'number' then
        options = { deadzone = options }
    end
    if options then
        if options.deadzone ~= nil then
            self:setDeadzone(name, options.deadzone)
        end
        if options.priority ~= nil then
            self:setPriority(name, options.priority)
        end
        if options.consume ~= nil then
            self:setConsume(name, options.consume)
        end
    end
    return self
end

-- Defines an action; `options` is described at `configure`. Defining a name twice is an error:
-- use `setEvents` to rebind.
function InputMap:addAction(name, events, options)
    if not (type(name) == 'string' and name ~= '') then
        error('Input action name must be a non-empty string, got ' .. Describe.value(name))
    end
    if not not self.actions[name] then
        error('Input action "' .. name .. '" already exists')
    end
    local action = {
        name = name,
        bindings = {},
        raw = 0,
        strength = 0,
        down = false,
        deadzone = DEFAULT_DEADZONE,
        priority = 0,
        consume = false,
    }
    self.actions[name], self.order[#self.order + 1] = action, name
    self:setEvents(name, events)
    return self:configure(name, options)
end

-- Adds the actions of `definitions` (the toData format) that do not exist yet and returns their
-- names. Rebinding the player made is kept: a scene's defaults never overwrite an action.
function InputMap:addMissing(definitions)
    local added = {}
    for name, entry in pairs(definitions or {}) do
        if not self.actions[name] then
            self:addAction(name, split(entry))
            added[#added + 1] = name
        end
    end
    return added
end

-- A scene's `settings.input`: adds the missing actions like addMissing and counts every scene
-- that declares an action a scene added, so `releaseSceneActions` keeps it while another scene
-- (the next one of a switch, which opens before the old one closes) still declares it. Actions
-- that existed before (project actions) are not counted and stay. Returns the counted names.
function InputMap:useSceneActions(definitions)
    local uses = self.sceneUses
    for _, name in ipairs(self:addMissing(definitions)) do
        uses[name] = 0
    end
    local used = {}
    for name in pairs(definitions or {}) do
        if uses[name] then
            uses[name] = uses[name] + 1
            used[#used + 1] = name
        end
    end
    return used
end

-- The scene that declared `names` (useSceneActions) closed: an action no open scene declares
-- any more leaves the map.
function InputMap:releaseSceneActions(names)
    local uses = self.sceneUses
    for _, name in ipairs(names) do
        local count = uses[name]
        if count and count > 1 then
            uses[name] = count - 1
        elseif count then
            self:removeAction(name)
        end
    end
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

-- When several actions are bound to the same event, a *consuming* action takes it from every
-- action that ranks lower: the higher `priority` wins, and at equal priority the longer chord
-- (`ctrl+s` beats `s`). Actions that do not consume are never blocked by their own settings, so by
-- default nothing changes; priority only matters against a consuming action.
function InputMap:setPriority(name, priority)
    if not (type(priority) == 'number') then
        error('priority must be a number, got ' .. Describe.value(priority))
    end
    get(self, name).priority = priority
    return self:rearbitrate()
end

function InputMap:getPriority(name)
    return get(self, name).priority
end

function InputMap:setConsume(name, consume)
    get(self, name).consume = consume and true or false
    self.index = nil
    return self:rearbitrate()
end

function InputMap:getConsume(name)
    return get(self, name).consume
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
    self.actions[name], self.listeners[name], self.sceneUses[name] = nil, nil, nil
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
    local index, axes, claims = {}, {}, false
    for _, action in pairs(self.actions) do
        claims = claims or action.consume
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
    self.index, self.axes, self.claims = index, axes, claims
    return index
end

return { get = get, buildIndex = buildIndex, split = split }
