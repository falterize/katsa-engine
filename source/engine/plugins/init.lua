-- Plugin loader. A plugin is an optional add-on in a folder under `source/plugins/` (directly or in
-- any group folder) with a `plugin.lua`
-- manifest and an `init.lua` entry returning its public API. The core engine never requires a
-- plugin; scenes and games opt in, so unused plugins cost nothing and can be left out of builds.
--
--   local pathfinding = Plugins.require('pathfinding')
--   Plugins.list()          -- manifests of every plugin in this build
local Extensions = require('./extensions')
local Options = require('../core.options')

local Plugins = {}

local ROOT = 'source/plugins'
local PREFIX = 'source.plugins'
local MAX_DEPTH = 4
local loaded, manifests = {}, {}
local index

-- Finds every plugin under `root`: a folder that holds a `plugin.lua` is a plugin (named by its
-- folder), any other folder is only a group and is searched deeper, to `MAX_DEPTH` levels, so plugins
-- can be sorted into folders freely. Returns `name -> module prefix` ('source.plugins.group.name').
function Plugins.scan(root, prefix, found, depth)
    found, depth = found or {}, depth or 1
    for _, entry in ipairs(katsa.filesystem.getDirectoryItems(root)) do
        local path = root .. '/' .. entry
        if entry:sub(1, 1) ~= '.' and katsa.filesystem.getInfo(path, 'directory') then
            local module = prefix .. '.' .. entry
            if katsa.filesystem.getInfo(path .. '/plugin.lua', 'file') then
                assert(not found[entry], 'Two plugins are named ' .. entry .. ': ' .. path)
                found[entry] = module
            elseif depth < MAX_DEPTH then
                Plugins.scan(path, module, found, depth + 1)
            end
        end
    end
    return found
end

local function modules()
    if not index then
        index = Plugins.scan(ROOT, PREFIX)
    end
    return index
end

-- The module name of a plugin's folder ('source.plugins.group.name'), nil for an unknown plugin.
function Plugins.module(name)
    return modules()[name]
end

local function manifest(name)
    if manifests[name] == nil then
        local prefix = modules()[name]
        manifests[name] = prefix and require(prefix .. '.plugin') or false
    end
    return manifests[name] or nil
end

function Plugins.has(name)
    return manifest(name) ~= nil
end

function Plugins.manifest(name)
    return manifest(name)
end

-- Names of the plugins present in this build (in any folder under source/plugins), sorted.
function Plugins.names()
    local names = {}
    for name in pairs(modules()) do
        names[#names + 1] = name
    end
    table.sort(names)
    return names
end

function Plugins.list()
    local list = {}
    for _, name in ipairs(Plugins.names()) do
        list[#list + 1] = manifest(name)
    end
    return list
end

-- The plugin whose manifest declares the node class (`nodes`) or extends it (`extend`), nil when
-- no plugin does. Used to say which plugin to enable when a class is unknown.
function Plugins.owner(className)
    for _, name in ipairs(Plugins.names()) do
        local info = manifest(name)
        if (info.nodes and info.nodes[className]) or (info.extend and info.extend[className]) then
            return name
        end
    end
end

-- Loads (once) and returns the plugin API. Dependencies listed in `requires` load first.
function Plugins.require(name)
    if loaded[name] then
        return loaded[name]
    end
    local info = manifest(name)
    assert(info, 'Unknown plugin: ' .. tostring(name))
    assert(info.name == name, 'Plugin manifest name does not match its folder: ' .. name)
    for _, dependency in ipairs(info.requires or {}) do
        Plugins.require(dependency)
    end
    local api = require(modules()[name])
    loaded[name] = api
    return api
end

-- Contributions -----------------------------------------------------------------------------
--
-- A manifest can extend the engine for the scenes that opt in with `plugins = { name = true }` in
-- their conf.lua. Nothing is added for scenes that do not list the plugin.
--
--   options = { cellSize = 2 }
--       The settings a conf can give the plugin (`plugins = { name = { cellSize = 4 } }`): name to
--       default value. Read them with `Plugins.options(world, name)`.
--   nodes = { NavMap3D = 'source.plugins.world.pathfinding.nodes.navMap3D' }
--       Node types, registered in the scene's world exactly like `world:registerNodeType`
--       (the module returns the definition table).
--   extend = { Body3D = 'source.plugins.world.pathfinding.extensions.body3D' }
--       Settings and methods added to existing node classes (see nodes/core/extensions.lua).
--   importers = { lodGroups = './autoLod' }
--       Modules run after every model instantiation in worlds that activated the plugin. A module
--       returns `apply(world, model, objects, settings)`; its result is stored as `model.<key>`.
--   extensions = { videoDecoder = { mine = { module = './decoder', library = './library' } } }
--       Entries for extension points that a subsystem declares (plugins/extensions.lua). The loader
--       knows no kind: it stores the entries, './x' strings made absolute, and the subsystem reads
--       them with `Extensions.list(kind)`. Global, added at the first activation.
--   extensions = { propertyHints = './hints' }
--       The short form: one module of this plugin for a kind another plugin reads (how plugins
--       work together without requiring each other); read with `Extensions.modules(kind)`, which
--       loads the module only then.
--   quality = { Low = { lodBias = 1.5 }, High = { lodBias = 1 } }
--       Extra Environment.render values a quality profile (Low / Medium / High) sets.
--   debug = { key = 'pathfinding', title = 'Pathfinding', defaults = { enabled = false, ... },
--             draw = 'source.plugins.world.pathfinding.debug' }
--       (or a list of such tables for several independent sections)
--       A section `Environment.debug.<key>` seeded from `defaults`, listed in the editor and the
--       debug menu. When `enabled` is true the module's `draw(world, camera, settings)` runs
--       after the 3D scene each frame.

-- Activates plugins for one world. Safe to call twice with the same names.
-- A manifest names its modules relative to the plugin folder ('./nodes.navMap3D') or absolutely.
local function absolute(name, path)
    if path:sub(1, 2) == './' then
        return modules()[name] .. '.' .. path:sub(3)
    end
    return path
end

-- Copies a spec table, turning every './module' string into an absolute module name.
local function absolutes(name, value)
    if type(value) == 'string' then
        return absolute(name, value)
    elseif type(value) ~= 'table' then
        return value
    end
    local copy = {}
    for key, item in pairs(value) do
        copy[key] = absolutes(name, item)
    end
    return copy
end

local function load(name, path)
    return require(absolute(name, path))
end

-- The scene modules (absolute names) of the given plugins, in plugin order: what a scene host
-- installs where its module list says '@plugins'. A manifest lists them as `sceneModules`.
function Plugins.sceneModules(names)
    local list = {}
    for _, name in ipairs(names or {}) do
        local info = assert(manifest(name), 'Unknown plugin: ' .. tostring(name))
        for _, path in ipairs(info.sceneModules or {}) do
            list[#list + 1] = absolute(name, path)
        end
    end
    return list
end

-- Services replace what the engine keeps as a null object on the scene manager (`profiler`): a
-- manifest names `services = { profiler = './profiler' }`, a module whose `new(manager)` returns the
-- service. Installed once per manager from the project's enabled plugins; a slot the manager does
-- not have is an error. Without the plugin the null object stays and costs nothing.
function Plugins.installServices(manager)
    for _, name in ipairs(Plugins.forScene()) do
        for slot, path in pairs(manifest(name).services or {}) do
            assert(manager[slot] ~= nil, 'Plugin ' .. name .. ' names an unknown service: ' .. slot)
            manager[slot] = load(name, path).new(manager)
        end
    end
end

-- The project's `plugins = { ik = true }` apply to every scene; a scene's own `plugins` table is laid
-- over them (`name = false` switches one off for that scene).
local defaults = {}

function Plugins.setDefaults(plugins)
    defaults = Plugins.checked(plugins, 'Project plugins')
end

-- Validates a conf `plugins` table: `{ name = true | false | { settings } }`.
function Plugins.checked(plugins, label)
    local example = '{ ik = true, pathfinding = { cellSize = 2 }, devTools = false }'
    Options.checked(plugins, label, example)
    for name in pairs(plugins or {}) do
        assert(manifest(name), label .. ' names an unknown plugin: ' .. name)
    end
    return plugins or {}
end

-- What a scene runs with: `{ names = sorted plugin names, options = { name = settings } }`. The
-- project's table and the scene's are laid together (`false` switches a plugin off for the scene, a
-- table of settings is merged key by key onto the project's) and each plugin's settings are checked
-- against the `options` its manifest declares (`options = { cellSize = 2 }`: name -> default).
function Plugins.resolve(plugins)
    local merged = Options.layer(
        Plugins.checked(defaults, 'Project plugins'),
        Plugins.checked(plugins, 'Scene plugins')
    )
    local options, names = {}, {}
    -- A plugin brings the ones it `requires`: with the settings the tables give them, else the
    -- defaults (a dependency reached first must not lose its own settings).
    local function enable(name)
        if options[name] then
            return
        end
        local info = assert(manifest(name), 'Unknown plugin: ' .. name)
        local values = merged[name] and merged[name].values or {}
        options[name] = Options.resolve(info.options, values, 'Plugin "' .. name .. '"')
        names[#names + 1] = name
        for _, dependency in ipairs(info.requires or {}) do
            enable(dependency)
        end
    end
    local requested = {}
    for name in pairs(merged) do
        requested[#requested + 1] = name
    end
    table.sort(requested)
    for _, name in ipairs(requested) do
        enable(name)
    end
    table.sort(names)
    return { names = names, options = options }
end

-- The sorted names a scene runs with: project defaults plus the scene's table.
function Plugins.forScene(plugins)
    return Plugins.resolve(plugins).names
end

-- Activates what a scene's conf asks for, on top of the project's defaults.
function Plugins.activateFor(world, plugins)
    local resolved = Plugins.resolve(plugins)
    Plugins.activate(world, resolved.names, resolved.options)
end

-- The settings `name` runs with in `world` (its manifest defaults plus the conf's), nil when the
-- plugin is not active there.
function Plugins.options(world, name)
    return world.plugins and world.plugins.options[name]
end

function Plugins.activate(world, names, options)
    world.plugins = world.plugins
        or { names = {}, debug = {}, importers = {}, quality = {}, options = {} }
    local state = world.plugins
    rawset(world.environment, '_pluginDebug', state.debug) -- read by the editor tree
    for _, name in ipairs(names or {}) do
        if not state.names[name] then
            state.names[name] = true
            local info = assert(manifest(name), 'Unknown plugin: ' .. tostring(name))
            state.options[name] = options and options[name]
                or Options.resolve(info.options, {}, 'Plugin "' .. name .. '"')
            Plugins.require(name)
            for typeName, modulePath in pairs(info.nodes or {}) do
                world:registerNodeType(typeName, load(name, modulePath))
            end
            for className, modulePath in pairs(info.extend or {}) do
                local spec = load(name, modulePath)
                spec.plugin = name
                require('source.engine.nodes.core.extensions').add(className, spec)
            end
            for kind, entries in pairs(info.extensions or {}) do
                if type(entries) == 'string' then
                    -- The short form: one module of this plugin, named after it.
                    entries = { [name] = { module = entries } }
                end
                for entryName, spec in pairs(entries) do
                    Extensions.add(kind, entryName, absolutes(name, spec), name)
                end
            end
            for key, modulePath in pairs(info.importers or {}) do
                state.importers[#state.importers + 1] =
                    { key = key, module = load(name, modulePath) }
            end
            for profile, values in pairs(info.quality or {}) do
                local merged = state.quality[profile] or {}
                state.quality[profile] = merged
                for key, value in pairs(values) do
                    merged[key] = value
                end
            end
            local sections = info.debug and (info.debug.key and { info.debug } or info.debug) or {}
            for _, debug in ipairs(sections) do
                local settings = world.environment.debug[debug.key] or {}
                for key, value in pairs(debug.defaults or {}) do
                    if settings[key] == nil then
                        settings[key] = value
                    end
                end
                world.environment.debug[debug.key] = settings
                -- The inspector lists these keys, in this order, as the section's properties.
                local keys = debug.keys
                if not keys then
                    keys = {}
                    for key in pairs(debug.defaults or {}) do
                        keys[#keys + 1] = key
                    end
                    table.sort(keys, function(a, b)
                        return a == 'enabled' or (b ~= 'enabled' and a < b)
                    end)
                end
                Plugins.settingsKeys[settings] = keys
                state.debug[#state.debug + 1] = {
                    key = debug.key,
                    title = debug.title or debug.key,
                    settings = settings,
                    drawer = debug.draw and load(name, debug.draw) or nil,
                }
            end
        end
    end
end

-- Runs the importers of the plugins active in `world` on a model that was just instantiated.
function Plugins.afterImport(world, model, objects, settings)
    for _, importer in ipairs(world.plugins and world.plugins.importers or {}) do
        model[importer.key] = importer.module.apply(world, model, objects, settings)
    end
end

-- Extra Environment.render values the active plugins give a quality profile (or nil).
function Plugins.qualityValues(world, profile)
    return world and world.plugins and world.plugins.quality[profile]
end

-- Debug sections of the active plugins: { key, title, settings } in activation order.
Plugins.settingsKeys = setmetatable({}, { __mode = 'k' })

function Plugins.debugSections(world)
    return world.plugins and world.plugins.debug or {}
end

-- Runs the draw hook of every enabled plugin debug section (called by the renderer).
function Plugins.drawDebug(world, camera)
    for _, section in ipairs(Plugins.debugSections(world)) do
        if section.settings.enabled and section.drawer then
            section.drawer.draw(world, camera, section.settings)
        end
    end
end

return Plugins
