-- The Inspector's property descriptions. The engine has none of its own: they are editor text, so
-- plugins bring them as `propertyHints` extensions (plugins/extensions.lua): devTools for the
-- engine's classes, every other plugin for its own nodes. Only enabled plugins are read, and their
-- hint files load on the first lookup. See devTools/hints/init.lua for the shape of a module.
local Extensions = require('source.engine.plugins.extensions')

local Hints = {}

local function modules()
    return Extensions.modules('propertyHints')
end

local function find(field, name, key)
    for _, entry in ipairs(modules()) do
        local entries = entry.module[field] and entry.module[field][name]
        if entries and entries[key] then
            return entries[key]
        end
    end
end

-- The description of `key` on `target` (a node, or an editor settings table), nil without one.
-- Order: the settings kind, the class then its base classes, the `hint` a project's own node type
-- (world:registerNodeType) wrote into its property, then the text shared by name.
function Hints.get(target, key, authored)
    local kind = target._settingsKind or target._inputKind
    local text = kind and find('settings', kind, key)
    if text then
        return text
    end
    local class = target._class
    while class do
        text = find('classes', class.name, key)
        if text then
            return text
        end
        class = class.base
    end
    if authored then
        return authored
    end
    for _, entry in ipairs(modules()) do
        text = entry.module.keys and entry.module.keys[key]
        if text then
            return text
        end
    end
end

-- The description of one of the Inspector's own rows (`rows` of a hints module).
function Hints.row(name)
    for _, entry in ipairs(modules()) do
        local text = entry.module.rows and entry.module.rows[name]
        if text then
            return text
        end
    end
end

return Hints
