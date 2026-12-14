-- The value of one switch in a conf.lua table such as `plugins = { ik = true }` or
-- `services = { Audio = { volume = 0.8 }, Saves = false }`: `true` (on), `false` (off) or a table
-- of settings (on, with these settings). Plugins and services share it, and a scene's table is laid
-- over the project's the same way for both.
local Options = {}

local function isList(value)
    return type(value) == 'table' and value[1] ~= nil
end

local function copy(value)
    if type(value) ~= 'table' then
        return value
    end
    local result = {}
    for key, item in pairs(value) do
        result[key] = copy(item)
    end
    return result
end

-- A fresh deep copy; settings never share tables with a conf or a default.
Options.copy = copy

-- Validates a conf table `{ name = true | false | { settings } }` and returns it (an empty table
-- for nil). `label` names the table in errors ('Project plugins').
function Options.checked(entries, label, example)
    for name, value in pairs(entries or {}) do
        local kind = type(value)
        assert(
            type(name) == 'string' and (kind == 'boolean' or kind == 'table'),
            ('%s must look like %s (got %s = %s)'):format(label, example, tostring(name), kind)
        )
        assert(
            kind ~= 'table' or not isList(value),
            label .. ': ' .. name .. ' takes a table of named settings'
        )
    end
    return entries or {}
end

-- Deep merge for settings: tables merge key by key, lists and other values replace.
local function merge(base, over)
    local result = copy(base or {})
    for key, value in pairs(over) do
        if type(value) == 'table' and type(result[key]) == 'table' and not isList(value) then
            result[key] = merge(result[key], value)
        else
            result[key] = copy(value)
        end
    end
    return result
end

Options.merge = merge

-- Lays `over` on `base`, both `{ name = true | false | { ... } }`. A name only `over` has is added;
-- `false` switches it off; `true` keeps the settings below it; a table is merged onto them.
-- Returns a new table of `{ enabled = boolean, values = table }` entries.
function Options.layer(base, over)
    local result = {}
    for name, value in pairs(base or {}) do
        if value ~= false then
            result[name] = { enabled = true, values = type(value) == 'table' and copy(value) or {} }
        end
    end
    for name, value in pairs(over or {}) do
        if value == false then
            result[name] = nil
        elseif value == true then
            result[name] = result[name] or { enabled = true, values = {} }
        else
            local below = result[name] and result[name].values or {}
            result[name] = { enabled = true, values = merge(below, value) }
        end
    end
    return result
end

-- The entries of `layer` as a conf table again (`{ name = settings }`), to lay the next one on.
function Options.toConf(entries)
    local conf = {}
    for name, entry in pairs(entries) do
        conf[name] = entry.values
    end
    return conf
end

-- The settings an entry resolves to: `declared` (name -> default) fills what the conf leaves out.
-- An unknown name or a value of the wrong type is an error that lists what is allowed.
function Options.resolve(declared, values, label)
    declared = declared or {}
    local names = {}
    for name in pairs(declared) do
        names[#names + 1] = name
    end
    table.sort(names)
    for name, value in pairs(values or {}) do
        if declared[name] == nil then
            error(
                ('%s has no setting "%s"%s'):format(
                    label,
                    tostring(name),
                    #names > 0 and ('; it has: ' .. table.concat(names, ', '))
                        or ' (it declares no settings)'
                ),
                0
            )
        end
        assert(
            type(value) == type(declared[name]),
            ('%s: setting "%s" must be a %s, not a %s'):format(
                label,
                name,
                type(declared[name]),
                type(value)
            )
        )
    end
    return merge(declared, values or {})
end

-- Deep equality of two settings tables.
function Options.equal(a, b)
    if type(a) ~= 'table' or type(b) ~= 'table' then
        return a == b
    end
    for key, value in pairs(a) do
        if not Options.equal(value, b[key]) then
            return false
        end
    end
    for key in pairs(b) do
        if a[key] == nil then
            return false
        end
    end
    return true
end

return Options
