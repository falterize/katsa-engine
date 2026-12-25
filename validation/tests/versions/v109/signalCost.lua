-- Diagnostic probe (not a pass/fail suite): what signals cost. Prints node creation time and
-- memory, and the time of an emit with 0, 1 and 3 listeners, for node signals and standalone
-- signals. Run it before and after a signal change and compare the lines.
local World = require('source.engine.world.world')
local Signal = require('source.engine.core.signal')
local Signals = require('source.engine.nodes.core.signals')

local Module = {}

local NODES, EMITS = 10000, 1000000

local function clock()
    return os.clock() * 1000
end

local function memory()
    collectgarbage('collect')
    collectgarbage('collect')
    return collectgarbage('count')
end

-- Node signals: connect through the field (`node.name:connect(fn)`), emit the way the engine does
-- (`Signals.emit(node, name, ...)`), and read the field once per call to price a script's access.
local function nodeConnect(node, name, fn)
    return node[name]:connect(fn)
end

local function nodeEmit(node, name, ...)
    return Signals.emit(node, name, ...)
end

local function newSignal()
    return Signal.new(), 'emit'
end

-- Every call gets a different argument and every listener consumes it, so the JIT cannot hoist or
-- drop the emission and the numbers stay honest.
local sink = 0

local function listener(a)
    sink = sink + (a or 0)
end

local function timeEmits(emit)
    for i = 1, 1000 do
        emit(i)
    end
    local start = clock()
    for i = 1, EMITS do
        emit(i)
    end
    return (clock() - start) / EMITS * 1e6
end

local function report(label, ns)
    print(('signalcost: %s: %.1f ns'):format(label, ns))
end

function Module.run(self)
    local world = World.new(self.manager.resources:scope())

    local before, start = memory(), clock()
    local nodes = {}
    for i = 1, NODES do
        nodes[i] = world:create('Node3D', { name = 'N' .. i })
    end
    local created = clock() - start
    local after = memory()
    print(
        ('signalcost: create %d nodes: %.1f ms, %.1f KB (%.0f bytes per node)'):format(
            NODES,
            created,
            after - before,
            (after - before) * 1024 / NODES
        )
    )

    -- Node signals: 64 different nodes are emitted in turn so the signal table is not a constant.
    report(
        'node emit, 0 listeners',
        timeEmits(function(i)
            nodeEmit(nodes[i % 64 + 1], 'descendantAdded', i)
        end)
    )
    for k = 1, 64 do
        nodeConnect(nodes[k], 'descendantAdded', listener)
    end
    report(
        'node emit, 1 listener',
        timeEmits(function(i)
            nodeEmit(nodes[i % 64 + 1], 'descendantAdded', i)
        end)
    )
    for k = 1, 64 do
        nodeConnect(nodes[k], 'descendantAdded', listener)
        nodeConnect(nodes[k], 'descendantAdded', listener)
    end
    report(
        'node emit, 3 listeners',
        timeEmits(function(i)
            nodeEmit(nodes[i % 64 + 1], 'descendantAdded', i)
        end)
    )

    report(
        'node field read, node.descendantAdded',
        timeEmits(function(i)
            local signal = nodes[i % 64 + 1].descendantAdded
            sink = sink + (signal and 1 or 0)
        end)
    )

    local signals, verb = {}, nil
    for k = 1, 64 do
        signals[k], verb = newSignal()
    end
    report(
        'standalone ' .. verb .. ', 0 listeners',
        timeEmits(function(i)
            local signal = signals[i % 64 + 1]
            signal[verb](signal, i)
        end)
    )
    for k = 1, 64 do
        signals[k]:connect(listener)
    end
    report(
        'standalone ' .. verb .. ', 1 listener',
        timeEmits(function(i)
            local signal = signals[i % 64 + 1]
            signal[verb](signal, i)
        end)
    )
    for k = 1, 64 do
        signals[k]:connect(listener)
        signals[k]:connect(listener)
    end
    report(
        'standalone ' .. verb .. ', 3 listeners',
        timeEmits(function(i)
            local signal = signals[i % 64 + 1]
            signal[verb](signal, i)
        end)
    )

    -- Connect and disconnect churn: one connection per call.
    local churn = newSignal()
    local startChurn = clock()
    for _ = 1, 200000 do
        local connection = churn:connect(listener)
        if type(connection) == 'function' then
            connection()
        else
            connection:disconnect()
        end
    end
    report('connect+disconnect', (clock() - startChurn) / 200000 * 1e6)
    print('signalcost: sink ' .. sink)

    self:check(true, 'Signal cost probe ran')
end

return Module
