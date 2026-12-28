local ipairs = require('../../math.array').ipairs
local Hierarchy = require('./hierarchy')
local Signals = require('./signals')
local Describe = require('../../core.util.describe')

local Lifecycle = {}

-- Registers a callback that runs once when the node is destroyed.
function Lifecycle.onDestroy(self, callback)
    if not (not self.destroyed and not self._destroying and type(callback) == 'function') then
        error(
            ('onDestroy on %s: needs a live node and a function, got %s%s'):format(
                Describe.node(self),
                Describe.value(callback),
                (self.destroyed or self._destroying) and ' (the node is destroyed)' or ''
            )
        )
    end
    self._cleanup[#self._cleanup + 1] = callback
    return callback
end

-- Disconnects a connection when the node is destroyed. Returns the connection.
function Lifecycle.trackConnection(self, connection)
    if not (connection and type(connection.disconnect) == 'function') then
        error(
            ('%s: expected a connection with :disconnect(), got %s'):format(
                Describe.node(self),
                Describe.value(connection)
            )
        )
    end
    self:onDestroy(function()
        connection:disconnect()
    end)
    return connection
end

-- Hands a resource with a release method (a canvas, a sound, a buffer) to the node: it is released
-- when the node is destroyed.
function Lifecycle.own(self, resource)
    if not (resource and type(resource.release) == 'function') then
        error(
            ('%s: own() expects an object with :release(), got %s'):format(
                Describe.node(self),
                Describe.value(resource)
            )
        )
    end
    self:onDestroy(function()
        resource:release()
    end)
    return resource
end

-- Runs one destroy step; the first failure is kept and raised once every step has run. A
-- module-level function: a closure made in every destroy would keep LuaJIT from compiling it
-- (bytecode FNEW), and games destroy nodes every frame (shells, tracers, decals).
local function attempt(firstError, callback, ...)
    local ok, message = pcall(callback, ...)
    if not ok then
        return firstError or message
    end
    return firstError
end

-- Destroys the node and all its descendants: runs the onDestroy callbacks, removes it from its
-- parent and releases what it owns. Destroying twice does nothing.
function Lifecycle.destroy(self)
    if self.destroyed or self._destroying then
        return
    end
    self._destroying = true
    -- Unlink before callbacks: destroying an ancestor from a child's callback
    -- cannot encounter this already-closing child in its live child list.
    local parent = self.parent
    if parent then
        for i, child in ipairs(parent.children) do
            if child == self then
                table.remove(parent.children, i)
                break
            end
        end
    end
    rawset(self, '_parent', nil)
    if self._tree then
        Hierarchy.bind(self, nil, self._sceneWorld)
    end
    local children = self:getChildren()
    local firstError = attempt(nil, Signals.emit, self, 'destroying', self)
    for _, child in ipairs(children) do
        firstError = attempt(firstError, child.destroy, child)
    end
    self.destroyed = true
    Signals.clear(self)
    for i = #self._cleanup, 1, -1 do
        firstError = attempt(firstError, self._cleanup[i], self)
    end
    self._cleanup, self._tags = {}, nil
    if self.ui and self.ui.invalidate then
        firstError = attempt(firstError, self.ui.invalidate, self.ui)
    end
    if firstError then
        error(firstError, 0)
    end
end

return Lifecycle
