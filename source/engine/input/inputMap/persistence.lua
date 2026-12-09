-- Reset and the plain-data form of a map (save files).
local ipairs = require('source.engine.math.array').ipairs
local pairs = require('source.engine.math.array').pairs
local InputMap = require('./class')
local DEFAULT_DEADZONE = require('./events').DEFAULT_DEADZONE

-- Releases everything (focus loss, scene change) without publishing release edges.
function InputMap:reset()
    self.atoms = {}
    for _, action in pairs(self.actions) do
        action.virtual, action.raw, action.strength, action.down = nil, 0, 0, false
    end
    for name in pairs(self.pressedNext) do
        self.pressedNext[name] = nil
    end
    for name in pairs(self.releasedNext) do
        self.releasedNext[name] = nil
    end
    self.capture = nil
end

-- Plain data for save files: { jump = { 'key:space', 'pad:a' }, aim = { events = {...}, deadzone = 0.4 } };
-- a binding with its own deadzone is `{ 'axis:leftx.left', deadzone = 0.4 }`.
function InputMap:toData()
    local data = {}
    for _, name in ipairs(self.order) do
        local action = self.actions[name]
        local events = {}
        for i, binding in ipairs(action.bindings) do
            events[i] = binding.deadzone and { binding.text, deadzone = binding.deadzone }
                or binding.text
        end
        if action.deadzone == DEFAULT_DEADZONE then
            data[name] = events
        else
            data[name] = { events = events, deadzone = action.deadzone }
        end
    end
    return data
end

-- Defines or rebinds every action of `data` (the format of toData). Actions of the map that
-- `data` does not mention stay as they are, so a save from an older version keeps new actions at
-- their defaults.
function InputMap:loadData(data)
    local names = {}
    for name in pairs(data) do
        names[#names + 1] = name
    end
    table.sort(names)
    for _, name in ipairs(names) do
        local entry = data[name]
        local events, deadzone = entry, nil
        if type(entry) == 'table' and entry.events then
            events, deadzone = entry.events, entry.deadzone
        end
        if self.actions[name] then
            self:setEvents(name, events)
            if deadzone then
                self:setDeadzone(name, deadzone)
            end
        else
            self:addAction(name, events, deadzone)
        end
    end
    return self
end

return InputMap
