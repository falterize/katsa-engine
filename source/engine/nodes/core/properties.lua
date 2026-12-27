-- The properties of a node class, declared in the class file, in the order the Inspector lists them:
--
--   Properties.define(Class, {
--       { 'shape', type = 'string', options = { 'Box', 'Sphere' } },
--       { 'size', type = 'vector3', min = 0 },
--       { 'count', type = 'number', min = 1, max = 64, integer = true },
--       { 'velocity', type = 'vector3', readOnly = true, get = function(node) ... end },
--   })
--
-- An entry is the name followed by its descriptor:
--   type         number, boolean, string, color, vector2, vector3, udim2, node or table
--   min, max     bounds of a number (or of each component); integer = true for whole numbers
--   options      the allowed values (a list, or a function(node) returning one)
--   readOnly     reported by the runtime, not written; `get(node)` reads it when it is computed
--   visibleWhen  shown only when { key = 'name', equals = v } (or oneOf, present, a function)
--   kind, nodeClass  'node' with the class a reference must have, 'bindings' for name -> value
--   hidden       not shown in the Inspector (the property still exists)
--   createOnly   read once when the node is created (a description it builds children or state
--                from); not kept, listed or cloned afterwards
-- A class lists only its own properties; those of its base classes are inherited. An entry may
-- name an inherited property to refine it, `{ 'position', hidden = true }`: the fields it leaves
-- out (the type ...) are the base class's. The names are
-- exactly what `world:create` and `ui:create` accept (nodes/core/propertyNames.lua). Descriptions
-- are editor text and live in the inspectorHints plugin.
--
-- Plugin and scene classes may give a `propertySchema` map (name -> descriptor) instead: its names
-- are listed alphabetically.
local ipairs = require('../../math.array').ipairs
local pairs = require('../../math.array').pairs
local Array = require('../../math.array')

local Properties = {}

local TYPES = {
    number = true,
    boolean = true,
    string = true,
    color = true,
    vector2 = true,
    vector3 = true,
    udim2 = true,
    node = true,
    table = true,
}

-- Declares the own properties of `class` (see the top of this file). Sets `class.propertySchema`
-- (name -> descriptor) and `class.propertyOrder` (the names in order).
function Properties.define(class, list)
    local schema, order = {}, {}
    for index, entry in ipairs(list) do
        local name = entry[1]
        assert(
            type(name) == 'string',
            ('%s property %d: the first field is the name'):format(class.name, index)
        )
        assert(not schema[name], ('%s lists property "%s" twice'):format(class.name, name))
        assert(
            entry.type == nil or TYPES[entry.type],
            ('%s.%s: unknown type %s'):format(class.name, name, tostring(entry.type))
        )
        local descriptor = {}
        for key, value in pairs(entry) do
            if key ~= 1 then
                descriptor[key] = value
            end
        end
        schema[name], order[index] = descriptor, name
    end
    class.propertySchema, class.propertyOrder = schema, order
    return schema
end

-- The own property names of `class` in order (a plain `propertySchema` map: alphabetically).
function Properties.own(class)
    local order = rawget(class, 'propertyOrder')
    local schema = rawget(class, 'propertySchema')
    if order and #order == 0 and schema and next(schema) then
        order = nil
    end
    if order then
        -- Extensions (plugins) may add names to a declared class after it was defined.
        local listed = {}
        for _, name in ipairs(order) do
            listed[name] = true
        end
        local extra
        for name in pairs(schema or {}) do
            if not listed[name] then
                extra = extra or {}
                extra[#extra + 1] = name
            end
        end
        if not extra then
            return order
        end
        table.sort(extra)
        local result = { Array.unpack(order) }
        for _, name in ipairs(extra) do
            result[#result + 1] = name
        end
        return result
    end
    local names = {}
    for name in pairs(schema or {}) do
        names[#names + 1] = name
    end
    table.sort(names)
    return names
end

-- Every property name of `class`, its base classes' first, without the inherited ones it omits
-- (classPolicy.lua). Not cached: extensions can add names at run time.
function Properties.list(class)
    local omitted = require('./classPolicy').omitted(class)
    local names, seen = {}, {}
    local chain = {}
    local level = class
    while level do
        table.insert(chain, 1, level)
        level = level.base
    end
    for _, current in ipairs(chain) do
        for _, name in ipairs(Properties.own(current)) do
            -- An omitted name is one the class drops from its bases; its own list may still have it.
            if not seen[name] and (not omitted[name] or current == class) then
                seen[name] = true
                names[#names + 1] = name
            end
        end
    end
    return names
end

local refined = setmetatable({}, { __mode = 'k' })

-- The descriptor of `name` on `class` or its nearest base class that declares it, or nil. A
-- refinement reads the fields it does not set from the base class's descriptor.
function Properties.descriptor(class, name)
    local level = class
    while level do
        local schema = rawget(level, 'propertySchema')
        local descriptor = schema and schema[name]
        if descriptor then
            if descriptor.type == nil and level.base then
                local base = Properties.descriptor(level.base, name)
                if base then
                    local merged = refined[descriptor]
                    if not merged or getmetatable(merged).__index ~= base then
                        merged = setmetatable({}, { __index = base })
                        for key, value in pairs(descriptor) do
                            merged[key] = value
                        end
                        refined[descriptor] = merged
                    end
                    return merged
                end
            end
            return descriptor
        end
        level = level.base
    end
end

return Properties
