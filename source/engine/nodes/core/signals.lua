local Signal = require('../../core.signal')
local pairs = require('../../math.array').pairs
local Describe = require('../../core.util.describe')

-- Node signals. A class declares its signals once; each one is then a field of its nodes:
--
--   Signals.declare(Door, { 'opened', 'closed' })
--   Signals.declare(Button, { click = { 'button', 'id' } })   -- argument names are optional notes
--   door.opened:connect(function() end)
--
-- The `Signal` of a node is created when someone first reads the field, so a node nobody listens to
-- holds nothing. The engine emits through `Signals.emit(node, 'name', ...)`, which does nothing
-- (and allocates nothing) while no signal of that name exists.
local Signals = {}

-- Declares signals on a class: `names` is a list of names, a map name -> argument names, or both.
-- The names become read-only fields of the class's nodes (and of the classes derived from it).
function Signals.declare(class, names)
    local set = rawget(class, 'signalSet')
    if not set then
        set = {}
        rawset(class, 'signalSet', set)
    end
    -- Node lookups cache what each key is; a new signal name changes that.
    require('./classDefinition').changed()
    for key, value in pairs(names) do
        local name = type(key) == 'string' and key or value
        if not (type(name) == 'string' and name ~= '') then
            error(
                ('A signal name of %s must be a nonempty string, got %s'):format(
                    tostring(class.name),
                    Describe.value(name)
                )
            )
        end
        if not (type(rawget(class, name)) ~= 'function') then
            error(('%s already has a method named %s'):format(tostring(class.name), name))
        end
        set[name] = {
            get = function(node)
                return Signals.get(node, name)
            end,
            arguments = type(value) == 'table' and value or nil,
        }
    end
end

-- The signal of the node with that name, created on first use. Names that carry a key
-- ('attributeChanged:health') come from the node's get...Signal methods.
function Signals.get(node, name)
    if not (not node.destroyed and not node._destroying) then
        error(('Cannot connect to %s: the node is destroyed'):format(Describe.node(node)))
    end
    local signals = rawget(node, '_signals')
    if not signals then
        signals = {}
        rawset(node, '_signals', signals)
    end
    local signal = signals[name]
    if not signal then
        signal = Signal.new()
        signals[name] = signal
    end
    return signal
end

-- Calls the callbacks of a signal of the node; does nothing when nobody ever asked for it.
function Signals.emit(node, name, ...)
    local signals = rawget(node, '_signals')
    local signal = signals and signals[name]
    if signal then
        signal:emit(...)
    end
end

-- The same for a signal made per key: Signals.emitKeyed(node, 'attributeChanged', 'health', value)
-- calls the signal of `node:getAttributeSignal('health')`.
function Signals.emitKeyed(node, prefix, key, ...)
    local signals = rawget(node, '_signals')
    if signals then
        local signal = signals[prefix .. ':' .. key]
        if signal then
            signal:emit(...)
        end
    end
end

-- Whether the signal exists and has a callback (UI hit-testing treats such nodes as input targets).
function Signals.has(node, name)
    local signals = rawget(node, '_signals')
    local signal = signals and signals[name]
    return signal ~= nil and signal:hasConnections()
end

-- Disconnects everything the node's signals hold (a destroyed node does this).
function Signals.clear(node)
    local signals = rawget(node, '_signals')
    if signals then
        rawset(node, '_signals', nil)
        for _, signal in pairs(signals) do
            signal:clear()
        end
    end
end

-- Every signal the class declares, own and inherited: name -> argument names (or true when none
-- were written).
function Signals.list(class)
    local list = {}
    while class do
        local set = rawget(class, 'signalSet')
        for name, entry in pairs(set or {}) do
            if list[name] == nil then
                list[name] = entry.arguments or true
            end
        end
        class = rawget(class, 'base')
    end
    return list
end

return Signals
