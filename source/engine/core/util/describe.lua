-- Words for error messages, so a failure says what it got and where without the reader guessing:
--   Describe.value(v)  'string "abc"', 'number 3', 'table {1, 2, 3}', 'node Level/Crate (Mesh3D)'
--   Describe.node(n)   'Level/Crate (Mesh3D)', the path from the top node and the class
local Describe = {}

local TEXT = 48 -- longest string shown in full
local ITEMS = 6 -- most list items shown

local function isNode(value)
    return type(value) == 'table' and type(value.className) == 'string' and value.isA ~= nil
end

function Describe.node(node)
    if node == nil then
        return 'nothing'
    end
    if not isNode(node) then
        return Describe.value(node)
    end
    local path = node.getFullName and node:getFullName() or tostring(node.name or '?')
    return ('%s (%s)'):format(path, node.className)
end

local function short(text)
    if #text > TEXT then
        text = text:sub(1, TEXT) .. '...'
    end
    return text
end

local function list(value)
    local parts, count = {}, #value
    for i = 1, math.min(count, ITEMS) do
        local item = value[i]
        parts[i] = type(item) == 'string' and ('"' .. short(item) .. '"') or tostring(item)
    end
    if count > ITEMS then
        parts[#parts + 1] = ('... %d in all'):format(count)
    end
    return '{' .. table.concat(parts, ', ') .. '}'
end

function Describe.value(value)
    local kind = type(value)
    if kind == 'nil' then
        return 'nil'
    elseif kind == 'string' then
        return ('string "%s"'):format(short(value))
    elseif kind == 'number' or kind == 'boolean' then
        return kind .. ' ' .. tostring(value)
    elseif kind == 'table' then
        if isNode(value) then
            return 'node ' .. Describe.node(value)
        end
        if #value > 0 then
            return 'table ' .. list(value)
        end
        local keys = {}
        for key in pairs(value) do
            keys[#keys + 1] = tostring(key)
            if #keys > ITEMS then
                break
            end
        end
        if #keys == 0 then
            return 'empty table'
        end
        table.sort(keys)
        return 'table with keys ' .. table.concat(keys, ', ', 1, math.min(#keys, ITEMS))
    end
    return kind
end

return Describe
