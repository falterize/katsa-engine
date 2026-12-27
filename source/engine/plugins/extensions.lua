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
--
-- Plugins also talk to each other this way. A plugin that reads optional files of other plugins
-- names a kind; a plugin that has such a file lists it with the short form, one module named
-- after the plugin:
--
--   extensions = { propertyHints = './hints' }      -- = { [plugin name] = { module = ... } }
--   for _, entry in ipairs(Extensions.modules('propertyHints')) do use(entry.module) end
--
-- Only plugins a scene enabled are listed, and a module is loaded only when it is asked for, so
-- the files of plugins that are off, or that nobody reads, are never loaded.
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

-- The entries of a kind that name a `module`, each with the module loaded (on the first call):
-- `{ name, plugin, spec, module }` in the order of Extensions.list.
function Extensions.modules(kind)
    local result = {}
    for _, entry in ipairs(Extensions.list(kind)) do
        if entry.spec.module then
            entry.module = entry.module or require(entry.spec.module)
            result[#result + 1] = entry
        end
    end
    return result
end

function Extensions.get(kind, name)
    local list = kinds[kind]
    return list and list.byName[name]
end

return Extensions
