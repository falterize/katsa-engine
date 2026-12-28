local Array = require('../../math.array')
local ipairs = require('../../math.array').ipairs
local pairs = require('../../math.array').pairs
local PropertyChanges = require('./propertyChanges')
local Parenting = require('./parenting')
local Hierarchy = require('./hierarchy')
local Signals = require('./signals')
local Lifecycle = require('./lifecycle')
local Attributes = require('./attributes')
local Describe = require('../../core.util.describe')

local Node = {
    classes = {},
}
local ClassPolicy = require('./classPolicy')
local Traceback = require('../../core.util.traceback')
local Properties = require('source.engine.nodes.core.properties')
local inheritInitializers = ClassPolicy.initialize
require('./classDefinition').install(Node)

function Node.getClass(name, context)
    local class = context and context.nodeTypes and context.nodeTypes[name] or Node.classes[name]
    if class then
        return class
    end
    local plugin = type(name) == 'string' and require('source.engine.plugins').owner(name)
    error(
        'Unknown node class: '
            .. tostring(name)
            .. (
                plugin
                    and ('. It belongs to the plugin "%s": enable it with `plugins = { %s = true }` in conf.lua.'):format(
                        plugin,
                        plugin
                    )
                or '. Define the class before creating instances.'
            ),
        0
    )
end

function Node.instantiate(className, properties, parent, context)
    local class = Node.getClass(className, context)
    properties = properties or {}
    properties._registeredClass = class
    properties.className = className
    if class.mount then
        local wasNode = properties._node
        local ok, result = xpcall(class.mount, Traceback.handler, context, properties, parent)
        if not ok then
            if not wasNode and properties._node then
                pcall(properties.destroy, properties)
            end
            error(
                Traceback.prefix(
                    ('Cannot create %s "%s": '):format(
                        className,
                        tostring(properties.name or className)
                    ),
                    result
                ),
                0
            )
        end
        return result
    end
    return Node.new(className, properties, parent)
end

-- True inside ReplicatedStorage/ServerStorage: stored nodes are templates; they are hidden
-- (the containers are invisible) and own no active physics body.
function Node:isStored()
    local node = self
    while node do
        if rawget(node, 'storageContainer') then
            return true
        end
        node = rawget(node, '_parent')
    end
    return false
end

-- Turns the per-frame update of the node on or off (its update, update2D or update3D callbacks run
-- only while it is on). Needs the node to be part of a world. Returns the node.
function Node:setProcess(enabled)
    local tree = self._tree or self._processTree
    if not tree then
        error(
            Describe.node(self)
                .. ': '
                .. 'setProcess requires a node registered with a World3D NodeTree'
        )
    end
    tree:setProcess(self, enabled)
    return self
end

local function unlink(node)
    local parent = rawget(node, '_parent')
    if parent then
        for i, child in ipairs(parent.children) do
            if child == node then
                table.remove(parent.children, i)
                break
            end
        end
    end
end

-- Class initializers, typed values and observed fields of a new node. A module-level function
-- passed to xpcall: a closure made for every node would keep LuaJIT from compiling `adopt`.
local function initialize(class, node)
    inheritInitializers(class, node)
    require('source.engine.math.valueTypes').initialize(node)
    PropertyChanges.initialize(node)
end

function Node.adopt(node, className)
    if rawget(node, '_node') then
        return node
    end
    local parent = rawget(node, 'parent')
    node.parent = nil
    node._node, node.className =
        true,
        (rawget(node, '_registeredClass') and node._registeredClass.name) or className or 'Node'
    node.children = node.children or {}
    node._cleanup = {}
    local class = rawget(node, '_registeredClass') or Node.getClass(node.className)
    rawset(node, '_registeredClass', nil)
    node._class = class
    node.className = class.name
    setmetatable(node, class.instanceMetatable)
    local ok, message = xpcall(initialize, Traceback.handler, class, node)
    if not ok then
        pcall(node.destroy, node)
        error(
            Traceback.prefix(
                ('Cannot create %s "%s": '):format(
                    class.name,
                    tostring(rawget(node, 'name') or class.name)
                ),
                message
            ),
            0
        )
    end
    if parent then
        node:setParent(parent)
    end
    return node
end

function Node.new(className, properties, parent)
    local node = Node.adopt(properties or {}, className)
    node.name = node.name or className
    local ok, message = xpcall(node.setParent, Traceback.handler, node, parent)
    if not ok then
        pcall(node.destroy, node)
        error(message, 0)
    end
    return node
end

-- Moves the node under another node (nil detaches it). Returns the node. The parent must be alive
-- and allowed for this class.
function Node:setParent(parent)
    if not not self.destroyed then
        error(Describe.node(self) .. ': ' .. 'Cannot reparent a destroyed node')
    end
    assert(
        parent == nil or (Array.is(parent) and parent._node and not parent.destroyed),
        'Parent must be a live Node instance'
    )
    Parenting.validate(self, parent)
    if self.parent == parent then
        return self
    end
    local oldParent = self.parent
    unlink(self)
    rawset(self, '_parent', parent)
    PropertyChanges.touch(self)
    self._parentRevision = nil
    if parent then
        if not (parent.children and not parent.destroyed) then
            error(Describe.node(self) .. ': ' .. 'Parent must be a live node or UI root')
        end
        parent.children[#parent.children + 1] = self
    end
    Hierarchy.bind(
        self,
        parent and (parent._tree or parent._nodeTree),
        parent and (parent._sceneWorld or parent._world)
    )
    if self.ui then
        self.ui:invalidate()
    end
    if parent then
        Hierarchy.announce(self, parent)
    end
    Signals.emit(self, 'parentChanged', parent, oldParent)
    return self
end

-- Returns true when the node is of the class or of a class derived from it: part:isA('Node3D').
function Node:isA(className)
    return self._class._types[className] == true
end
Node.onDestroy, Node.destroy = Lifecycle.onDestroy, Lifecycle.destroy
Node.trackConnection, Node.own = Lifecycle.trackConnection, Lifecycle.own
for _, key in ipairs({
    'getChildren',
    'getDescendants',
    'find',
    'findAll',
    'findAncestor',
    'isDescendantOf',
    'getFullName',
    'waitFor',
    'addTag',
    'removeTag',
    'hasTag',
    'getTags',
}) do
    Node[key] = Hierarchy[key]
end

Node.setAttribute, Node.getAttribute = Attributes.set, Attributes.get
Node.getAttributes, Node.getAttributeNames = Attributes.all, Attributes.names
Node.setAttributeReference, Node.getAttributeSignal = Attributes.setReference, Attributes.signal
Node.isAttributeReference, Node.attributeView = Attributes.isReference, Attributes.view

-- The signal of one property: `node:getPropertySignal('size'):connect(function(value, component) end)`
-- runs when the editor writes that property, like `propertyChanged` for that one property.
function Node:getPropertySignal(key)
    if not (type(key) == 'string' and key ~= '') then
        error(Describe.node(self) .. ': ' .. 'Property name must be a nonempty string')
    end
    return Signals.get(self, 'propertyChanged:' .. key)
end

-- Deep copy of this node and its descendants; `properties` overrides the copy's fields
-- (for example { Name = 'Copy' }) and `parent` defaults to this node's parent.
function Node:clone(properties, parent)
    return require('source.engine.nodes.core.clone').node(self, properties, parent)
end

-- Creates a node as a child of this one and returns the child, so calls chain:
-- `world:create('Mesh3D', {...}):create('Decal', {...})`. The nearest World3D/World2D above (the
-- node itself for a world) builds it, so 2D and 3D classes get the right owner and defaults.
function Node:create(className, properties)
    local owner, scope = self, nil
    while owner and not (owner:isA('World3D') or owner:isA('World2D')) do
        owner = owner.parent
    end
    if not owner then
        error('Node:create needs a node inside a World3D or World2D: ' .. self:getFullName())
    end
    -- A prefab copy (packed/scope.lua) rewrites its resource names and picks parents for UI nodes.
    local node = self
    while node and not scope do
        scope = node._creationScope
        node = node.parent
    end
    if scope then
        return scope.create(owner, className, properties, self)
    end
    return owner:create(className, properties, self)
end

-- Creates an Attachment3D child of this node: a named point that follows it. Returns the
-- attachment.
function Node:attachment(properties)
    return Node.new('Attachment3D', properties or {}, self)
end
local BaseNode = Node.define('Node')
Properties.define(BaseNode, {
    { 'name', type = 'string' },
    { 'visible', type = 'boolean' },
    { 'enabled', type = 'boolean' },
    { 'replicated', type = 'boolean' },
    -- Edited through its own Inspector row, which exists only while the node is replicated.
    { 'replicatedProperties', type = 'table', hidden = true },
})
Signals.declare(BaseNode, {
    'started',
    'destroying',
    'parentChanged',
    'descendantAdded',
    'attributeChanged',
    'propertyChanged',
})
-- Network: a node with `replicated = true` is mirrored on every client (net/replication/init.lua).
-- The class default makes the flag visible and editable in the inspector without a field per node.
BaseNode.replicated = false
for _, key in ipairs({
    'setParent',
    'find',
    'isA',
    'onDestroy',
    'destroy',
    'attachment',
    'create',
    'clone',
    'setProcess',
    'isStored',
    'trackConnection',
    'own',
    'getChildren',
    'getDescendants',
    'findAll',
    'findAncestor',
    'isDescendantOf',
    'getFullName',
    'waitFor',
    'addTag',
    'removeTag',
    'hasTag',
    'getTags',
    'setAttribute',
    'getAttribute',
    'getAttributes',
    'getAttributeNames',
    'setAttributeReference',
    'getAttributeSignal',
    'getPropertySignal',
    'isAttributeReference',
    'attributeView',
}) do
    BaseNode[key] = Node[key]
end

return Node
