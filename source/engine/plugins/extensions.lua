-- Generic extension points. A subsystem that wants plugins to add to it names a *kind* and reads
-- the entries of that kind; a plugin manifest adds entries under `extensions`. Neither side knows
-- the other: the loader (plugins/init.lua) does not know any kind, and a plugin needs no change in
-- the core.
--
--   -- manifest of a plugin
--   extensions = { videoDecoder = { mine = { module = './decoder', library = './library' } } }
--   -- a subsystem of the engine
--   for _, entry in ipairs(Extensions.list('videoDecoder')) do
--       local decoder = require(entry.spec.module) ... end
--
-- An entry is `{ name, plugin, spec }`; strings of a spec that start with './' are already
-- turned into absolute module names (relative to the plugin folder), the subsystem requires them.
-- Entries are global, added when a world first activates the plugin, in activation order.
local Extensions = {}

local kinds = {}

-- Adds or replaces `name` of `kind`.
function Extensions.add(kind, name, spec, plugin)
    local list = kinds[kind]
    if not list then
        list = { order = {}, byName = {} }
        kinds[kind] = list
    end
    local entry = { name = name, plugin = plugin, spec = spec }
    if not list.byName[name] then
        list.order[#list.order + 1] = name
    end
    list.byName[name] = entry
end

-- Entries of a kind in the order they were added (an empty list when there are none).
function Extensions.list(kind)
    local entries = {}
    local list = kinds[kind]
    for _, name in ipairs(list and list.order or {}) do
        entries[#entries + 1] = list.byName[name]
    end
    return entries
end

function Extensions.get(kind, name)
    local list = kinds[kind]
    return list and list.byName[name]
end

return Extensions
