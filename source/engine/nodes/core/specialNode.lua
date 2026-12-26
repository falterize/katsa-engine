local Tables = require('../../core.util.tables')
local Array = require('../../math.array')
local ipairs = require('../../math.array').ipairs
local pairs = require('../../math.array').pairs
local Describe = require('../../core.util.describe')
-- Definitions are reusable game modules; registrations belong to one World3D.
local Node = require('./baseNode')
local Signals = require('./signals')

local Registry = {}

function Registry.register(world, name, definition)
    if not (type(name) == 'string' and name ~= '' and Array.is(definition)) then
        error(
            ('registerType needs a nonempty name and a definition table, got %s and %s'):format(
                Describe.value(name),
                Describe.value(definition)
            )
        )
    end
    assert(not world._node.destroyed, 'Cannot register types in a released World3D')
    if not not Node.classes[name] then
        error('Custom types cannot replace global classes: ' .. name)
    end
    local properties = definition.properties or {}
    if not (Array.is(properties)) then
        error(
            ('Type %s: properties must be a table of descriptors, got %s'):format(
                name,
                Describe.value(properties)
            )
        )
    end
    for key, descriptor in pairs(properties) do
        if not (type(key) == 'string' and key:sub(1, 1) ~= '_' and Array.is(descriptor)) then
            error(
                ('Type %s: property %s needs a public name (not starting with _) and a descriptor table, got %s'):format(
                    name,
                    Describe.value(key),
                    Describe.value(descriptor)
                )
            )
        end
    end
    for _, hook in ipairs({ 'initialize', 'start', 'update' }) do
        if not (definition[hook] == nil or type(definition[hook]) == 'function') then
            error(
                ('Type %s: the %s hook must be a function, got %s'):format(
                    name,
                    hook,
                    Describe.value(definition[hook])
                )
            )
        end
    end
    local base = definition.base or 'Node3D'
    if type(base) == 'string' then
        base = Node.getClass(base, world)
    end
    assert(
        not base.registrationWorld or base.registrationWorld == world,
        'Custom base class must belong to the same World3D'
    )
    -- Validate before inserting anything: failed registration does not reserve a name.
    world.nodeTypes = world.nodeTypes or {}
    local class = Node.define(name, base, world.nodeTypes)
    class.propertySchema = Tables.copyAuthored(properties)
    class.scriptUpdate = definition.update or base.scriptUpdate
    for key, value in pairs(definition) do
        if
            key ~= 'base'
            and key ~= 'properties'
            and key ~= 'signals'
            and (key ~= 'update' or not base.update)
        then
            class[key] = value
        end
    end
    local initialize = definition.initialize
    class.initialize = function(node)
        node.enabled = node.enabled ~= false
        if not require('source.engine.nodes.core.classPolicy').omitted(class).visible then
            node.visible = node.visible ~= false
        end
        for key, descriptor in pairs(class.propertySchema) do
            if node[key] == nil and descriptor.default ~= nil then
                node[key] = Tables.copyAuthored(descriptor.default)
            end
        end
        if initialize then
            initialize(node)
        end
    end
    if definition.signals then
        Signals.declare(class, definition.signals)
    end
    class.registrationWorld = world
    return class
end

return Registry
