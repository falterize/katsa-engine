local ipairs = require('../../math.array').ipairs
local pairs = require('../../math.array').pairs
local Array = require('../../math.array')
local Managed = require('../../math.managedValue')
local Describe = require('../../core.util.describe')

-- Node:clone(properties, parent): a deep copy of the node and its descendants, like Roblox's
-- Instance:Clone(). The copy is built from the same public property list the Workspace
-- inspector edits, so it never copies runtime caches, native handles or signal connections.
local Clone = {}

-- Runtime/identity keys that must not travel to a copy.
local SKIPPED = { parent = true, className = true, children = true, destroyed = true }

-- Copies plain tables deeply; node references, resources and functions are shared.
local function copyValue(value, seen)
    if type(value) ~= 'table' then
        return value
    end
    if Managed.is(value) then
        return Managed.toArray(value)
    end
    if rawget(value, '_node') or getmetatable(value) then
        return value
    end
    seen = seen or {}
    if seen[value] then
        return seen[value]
    end
    local result = {}
    seen[value] = result
    for key, item in pairs(value) do
        result[key] = copyValue(item, seen)
    end
    return result
end

function Clone.collect(node)
    local Properties = require('./properties')
    local result = { name = node.name }
    for _, key in ipairs(Properties.list(node._class)) do
        local descriptor = Properties.descriptor(node._class, key)
        -- What the runtime reports (a body's velocity, an emitter's live count) is not authored;
        -- a creation-time description was already turned into the node's state or children.
        if
            not SKIPPED[key]
            and not (descriptor and (descriptor.readOnly or descriptor.createOnly))
        then
            local value = node[key]
            if value ~= nil and type(value) ~= 'function' then
                result[key] = copyValue(value)
            end
        end
    end
    return result
end

-- A free name for tools that want unique names (editors): 'Wheel' becomes 'Wheel_2', 'Wheel_3'...
-- while `world.byName` has the name. Cloning itself keeps the name: names may repeat.
function Clone.uniqueName(world, name)
    local registry = world and world.byName
    if not registry or not name or not registry[name] then
        return name
    end
    local base = name:gsub('_%d+$', '')
    local index = 2
    while registry[base .. '_' .. index] do
        index = index + 1
    end
    return base .. '_' .. index
end

local function build(node, overrides, parent)
    local properties = Clone.collect(node)
    for key, value in pairs(overrides or {}) do
        -- Roblox-style capitalised names are accepted for the common identity fields.
        if key == 'Name' then
            key = 'name'
        elseif key == 'Parent' then
            key = 'parent'
        end
        if key ~= 'parent' then
            properties[key] = value
        end
    end
    local world = node._sceneWorld
    local copy
    if world and world.create then
        copy = world:create(node.className, properties, parent)
    else
        copy = require('source.engine.nodes.core.baseNode').instantiate(
            node.className,
            properties,
            parent
        )
    end
    for _, name in ipairs(node:getAttributeNames()) do
        if node:isAttributeReference(name) then
            copy:setAttributeReference(name, node:getAttribute(name))
        else
            copy:setAttribute(name, copyValue(node:getAttribute(name)))
        end
    end
    return copy
end

function Clone.node(node, overrides, parent)
    if not not node.destroyed then
        error(('Cannot clone %s: the node is destroyed'):format(Describe.node(node)))
    end
    overrides = overrides or {}
    if parent == nil then
        parent = overrides.parent or overrides.Parent
    end
    if parent == nil then
        parent = node.parent
    end
    local copy = build(node, overrides, parent)
    -- A class may create required children itself (an Environment inside a World): each such
    -- child stands for one source child of the same name and class. Only the children present
    -- right after the build count, so siblings that share a name are all copied.
    local created = {}
    for _, child in ipairs(copy.children) do
        created[#created + 1] = child
    end
    for _, child in ipairs(node.children) do
        if not child.destroyed and not child._transientClone then
            local own = false
            for index, existing in ipairs(created) do
                if existing.name == child.name and existing.className == child.className then
                    table.remove(created, index)
                    own = true
                    break
                end
            end
            if not own then
                Clone.node(child, nil, copy)
            end
        end
    end
    return copy
end

return Clone
