-- Node signals are fields declared on the class: lazy, read-only, never shadowed by a property or a
-- method, and the signal of one attribute or property comes from a getter.
local World = require('source.engine.world.world')
local Node = require('source.engine.nodes.core.baseNode')
local Signals = require('source.engine.nodes.core.signals')

local Module = {}

-- Names a class declares that a method or a property of the same class chain would hide.
local function clashes()
    local found = {}
    for name, class in pairs(Node.classes) do
        for signal in pairs(Signals.list(class)) do
            local level, property = class, false
            while level and not property do
                property = (rawget(level, 'propertySchema') or {})[signal] ~= nil
                level = rawget(level, 'base')
            end
            if type(class[signal]) == 'function' or property then
                found[#found + 1] = name .. '.' .. signal
            end
        end
    end
    table.sort(found)
    return found
end

function Module.run(self)
    local world = World.new(self.manager.resources:scope())
    local frame = world:create('Node3D', { name = 'Quiet' })
    Signals.emit(frame, 'parentChanged')
    self:check(
        rawget(frame, '_signals') == nil,
        'Emitting a signal nobody asked for creates nothing'
    )
    self:check(frame.clicked == nil, 'A name the class does not declare is nil')
    self:check(not pcall(function()
        frame.parentChanged = 1
    end), 'A signal field is read-only')

    local seen = {}
    frame.parentChanged:connect(function(parent)
        seen[#seen + 1] = parent
    end)
    local parent = world:create('Node3D', { name = 'Parent' })
    frame:setParent(parent)
    self:check(seen[1] == parent, 'The engine emits to the signal field')

    world:registerNodeType('Door', {
        base = 'Node3D',
        signals = { 'closed', opened = { 'who' } },
    })
    local door = world:create('Door', { name = 'Door' })
    local log = {}
    door.opened:connect(function(who)
        log[#log + 1] = 'opened ' .. who
    end)
    door.closed:connect(function()
        log[#log + 1] = 'closed'
    end)
    door.opened:emit('ann')
    door.closed:emit()
    self:check(table.concat(log, ',') == 'opened ann,closed', 'Both declaration forms make signals')

    local values = {}
    door:getAttributeSignal('health'):connect(function(value)
        values[#values + 1] = value
    end)
    door:setAttribute('health', 5)
    door:setAttribute('mana', 9)
    self:check(#values == 1 and values[1] == 5, 'getAttributeSignal fires for its attribute only')
    self:check(
        door:getPropertySignal('size') == door:getPropertySignal('size'),
        'One signal per key'
    )

    local clash = clashes()
    self:check(
        #clash == 0,
        'No signal shares a name with a property or method: ' .. table.concat(clash, ', ')
    )

    door:destroy()
    self:check(not pcall(function()
        return door.opened
    end), 'A destroyed node has no signals to connect to')
end

return Module
