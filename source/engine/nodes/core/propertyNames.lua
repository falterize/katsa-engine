-- The property names a class accepts when a node is created: the ones it declares and inherits
-- (nodes/core/properties.lua), minus those it omits (classPolicy.lua).
-- An unknown name is an error that names the closest known one: a typo such as
-- `backgroundColour` would otherwise be kept on the node and silently do nothing.
local ipairs = require('../../math.array').ipairs
local pairs = require('../../math.array').pairs
local Properties = require('./properties')
local ClassPolicy = require('./classPolicy')
local Describe = require('../../core.util.describe')

local PropertyNames = {}

-- Keys the engine itself writes into a properties table before or while adopting it.
local structural = { className = true, parent = true, children = true }

local cache = setmetatable({}, { __mode = 'k' })

-- The set of names `class` accepts.
function PropertyNames.of(class)
    local set = cache[class]
    if set then
        return set
    end
    set = {}
    for _, key in ipairs(Properties.list(class)) do
        set[key] = true
    end
    cache[class] = set
    return set
end

-- Forgets the sets: an extension added names to a class (nodes/core/extensions.lua).
function PropertyNames.invalidate()
    cache = setmetatable({}, { __mode = 'k' })
end

-- Edit distance between two names, letter case ignored (Levenshtein, two rows).
local function distance(a, b)
    a, b = a:lower(), b:lower()
    local previous, current = {}, {}
    for j = 0, #b do
        previous[j] = j
    end
    for i = 1, #a do
        current[0] = i
        local ca = a:byte(i)
        for j = 1, #b do
            local cost = ca == b:byte(j) and 0 or 1
            current[j] = math.min(previous[j] + 1, current[j - 1] + 1, previous[j - 1] + cost)
        end
        previous, current = current, previous
    end
    return previous[#b]
end

-- The known name closest to `name`, or nil when none is close enough to be a typo: at most a
-- third of the longer name differs (and at least two letters are allowed), or one contains the
-- other (`radius` for `cornerRadius`).
function PropertyNames.suggest(class, name)
    local best, bestScore
    for key in pairs(PropertyNames.of(class)) do
        local score = distance(name, key)
        local limit = math.max(2, math.floor(math.max(#name, #key) / 3))
        local lowerName, lowerKey = name:lower(), key:lower()
        if score > limit and #key >= 4 and #name >= 4 then
            if lowerName:find(lowerKey, 1, true) or lowerKey:find(lowerName, 1, true) then
                score = limit
            end
        end
        if
            score <= limit
            and (not bestScore or score < bestScore or (score == bestScore and key < best))
        then
            best, bestScore = key, score
        end
    end
    return best
end

-- Raises an error for the first name in `properties` that `class` does not accept. Names that
-- start with `_` are the engine's own state and are not checked.
function PropertyNames.check(class, properties)
    local known = PropertyNames.of(class)
    local unknown
    for key in pairs(properties) do
        if
            type(key) == 'string'
            and not known[key]
            and not structural[key]
            and key:sub(1, 1) ~= '_'
            and (not unknown or key < unknown)
        then
            unknown = key
        end
    end
    if not unknown then
        return
    end
    local name = type(properties.name) == 'string' and (' "' .. properties.name .. '"') or ''
    local message = ('Cannot create %s%s: %s has no property "%s"'):format(
        class.name,
        name,
        class.name,
        unknown
    )
    if ClassPolicy.omitted(class)[unknown] then
        message = message .. ' (' .. class.name .. ' omits it)'
    end
    local suggestion = PropertyNames.suggest(class, unknown)
    if suggestion then
        message = message .. ('; perhaps you meant "%s"'):format(suggestion)
    end
    error(message .. ' (value ' .. Describe.value(properties[unknown]) .. ')', 0)
end

return PropertyNames
