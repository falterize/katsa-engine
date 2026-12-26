local ipairs = require('../../math.array').ipairs
local Hierarchy = require('./hierarchy')
local Signals = require('./signals')
local Describe = require('../../core.util.describe')

local function process(record, dt, tree)
    local node = record.node
    if not node._started then
        node._started = true
        if node.start then
            node:start()
        end
        if not node.destroyed then
            Signals.emit(node, 'started', node)
        end
    end
    -- A disabled node is not updated, unless its class says it must notice being disabled.
    local active = node.enabled ~= false or node._class.runsWhenDisabled
    if record.enabled and active and not node.destroyed and node._tree == tree then
        if record.engineUpdate then
            record.engineUpdate(node, dt)
        end
        record.update(node, dt)
    end
end
local NodeTree = {}
NodeTree.__index = NodeTree

function NodeTree.new(root)
    local self = setmetatable({ root = root, records = {}, byNode = {} }, NodeTree)
    Hierarchy.bind(root, self, root._world)
    return self
end

function NodeTree:setProcess(node, enabled)
    assert(not self.released, 'NodeTree has been released')
    local record = self.byNode[node]
    if not enabled then
        if record then
            record.enabled = false
        end
        return
    end
    if
        not (
            not node.destroyed
            and not node._destroying
            and type(node._class.scriptUpdate or node.update) == 'function'
        )
    then
        error(('Processing %s requires a live node with update(dt)'):format(Describe.node(node)))
    end
    if not (node._tree == self) then
        error(("%s belongs to another world's NodeTree"):format(Describe.node(node)))
    end
    if not not node._startFailed then
        error(
            ('The start() of %s failed earlier; fix the script and create the node again'):format(
                Describe.node(node)
            )
        )
    end
    if not record then
        record = { node = node }
        self.records[#self.records + 1], self.byNode[node] = record, record
        node._processTree = self
        node:onDestroy(function()
            record.enabled = false
            self.byNode[node], node._processTree = nil, nil
        end)
    end
    local owner = node
    while owner and not owner:isA('World2D') and not owner:isA('World3D') do
        owner = owner.parent
    end
    record.plane = owner and owner:isA('World2D') and owner or nil
    record.update, record.enabled = node._class.scriptUpdate or node.update, true
    record.late = node._class.lateUpdate == true
    record.engineUpdate = node._class.scriptUpdate
            and node:isA('Body3D')
            and require('source.engine.nodes').getClass('Body3D').update
        or nil
end

-- Runs the processed nodes of one world: `plane` is a World2D for the nodes inside it, nil for the
-- World3D's own. `dt` is that world's delta, already scaled by its TimeScale. Each world is stepped
-- by its own `updateNodes`, so the two clocks never mix.
function NodeTree:update(dt, plane)
    if self.released or dt <= 0 then
        return
    end
    assert(not self.updating, 'NodeTree:update is not reentrant')
    self.updating = true
    local firstError
    local count = #self.records
    -- Nodes of a `lateUpdate` class run after all the others, so they read poses that
    -- bodies, animators and scripts have already written this frame.
    for pass = 1, 2 do
        local late = pass == 2
        for i = 1, count do
            local record = self.records[i]
            if
                record
                and record.plane == plane
                and (record.late == true) == late
                and record.enabled
                and not record.node.destroyed
                and record.node._tree == self
            then
                local node = record.node
                local starting = not node._started
                local ok, message = pcall(process, record, dt, self)
                if not ok then
                    local world = node._world or node._sceneWorld
                    local journal = world and world.resources.store.journal
                    if journal then
                        local info = debug.getinfo(record.update, 'S')
                        journal:record('Node update', message, node, info and info.short_src)
                    end
                    if starting then
                        node._startFailed, record.enabled = true, false
                    end
                    firstError = firstError
                        or (
                            'Node '
                            .. tostring(node.name)
                            .. ' ('
                            .. node.className
                            .. ') update: '
                            .. tostring(message)
                        )
                end
            end
        end
    end
    self.updating = false
    local write = 1
    for _, record in ipairs(self.records) do
        if not record.node.destroyed then
            self.records[write] = record
            write = write + 1
        end
    end
    for i = #self.records, write, -1 do
        self.records[i] = nil
    end
    if firstError then
        error(firstError, 0)
    end
end

function NodeTree:release()
    self.released = true
    for _, record in ipairs(self.records) do
        record.enabled = false
        if record.node._processTree == self then
            record.node._processTree = nil
        end
    end
    Hierarchy.bind(self.root, nil, self.root._sceneWorld)
    self.records, self.byNode = {}, {}
end

return NodeTree
