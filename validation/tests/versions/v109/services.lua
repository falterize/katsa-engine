-- Services (modules with `className` that conf.lua switches on) and the settings tables that
-- plugins and services share: layering, defaults, pause or destroy, settings, dependencies.
local ClassNames = require('source.engine.core.classNames')
local Options = require('source.engine.core.options')
local Package = require('source.engine.scenes.package')
local Plugins = require('source.engine.plugins')
local Services = require('source.engine.scenes.runtime.services')

local Module = {}

local FIXTURES = 'validation/tests/fixtures/services/'

local function fails(fn, text)
    local ok, message = pcall(fn)
    return not ok and tostring(message):find(text, 1, true) ~= nil
end

local function taken()
    local text = table.concat(ServicesLog, ',')
    for index = #ServicesLog, 1, -1 do
        ServicesLog[index] = nil
    end
    return text
end

local function settings(self)
    local layered = Options.layer(
        { Audio = { volume = 0.8, mute = false, list = { 1, 2 } }, Saves = true, Hud = true },
        { Audio = { volume = 0.3, list = { 9 } }, Saves = false, Extra = {} }
    )
    local audio = layered.Audio.values
    self:check(
        audio.volume == 0.3 and audio.mute == false and #audio.list == 1 and audio.list[1] == 9,
        'a scene table is merged onto the project table, lists are replaced'
    )
    self:check(
        layered.Saves == nil and layered.Hud.enabled and layered.Extra.enabled,
        'false switches an entry off, true keeps it, a new name is added'
    )
    local resolved = Options.resolve({ volume = 1, name = 'x' }, { volume = 2 }, 'Thing')
    self:check(resolved.volume == 2 and resolved.name == 'x', 'declared defaults fill the gaps')
    self:check(
        fails(function()
            Options.resolve({ volume = 1 }, { loudness = 2 }, 'Thing')
        end, 'has no setting "loudness"; it has: volume'),
        'an unknown setting is an error that lists the known ones'
    )
    self:check(
        fails(function()
            Options.resolve({ volume = 1 }, { volume = 'loud' }, 'Thing')
        end, 'must be a number'),
        'a setting of the wrong type is an error'
    )
    self:check(
        Options.equal({ a = { 1 } }, { a = { 1 } }) and not Options.equal({ a = 1 }, {}),
        'settings compare by value'
    )

    -- Plugins take the same tables; the manifest declares what they accept.
    local manifest = Plugins.manifest('pathfinding')
    manifest.options = { cellSize = 2, label = 'grid' }
    local one = Plugins.resolve({ pathfinding = { cellSize = 5 } })
    self:check(
        one.options.pathfinding.cellSize == 5 and one.options.pathfinding.label == 'grid',
        'plugin settings come from the conf and the manifest defaults'
    )
    self:check(
        fails(function()
            Plugins.resolve({ pathfinding = { cellsize = 5 } })
        end, 'has no setting "cellsize"'),
        'a misspelled plugin setting is reported'
    )
    manifest.options = nil
    self:check(
        fails(function()
            Plugins.resolve({ pathfinding = { cellSize = 5 } })
        end, 'declares no settings'),
        'a plugin that declares no settings takes none'
    )
    self:check(#Plugins.forScene({ pathfinding = true }) >= 1, 'true still switches a plugin on')
end

function Module.run(self)
    settings(self)
    rawset(_G, 'ServicesLog', {})
    local previous = ClassNames.project()
    ClassNames.installProject(FIXTURES .. 'project')
    local manager = { stack = {} }
    local services = Services.new(manager)
    services:startProject({ Audio = { volume = 0.8 }, Saves = true, Needy = true })
    local started = taken()
    self:check(
        started == 'Audio:create 0.8,Saves:create,Needy:create true',
        'project services start by need: Saves before Needy, Audio with its settings: ' .. started
    )
    services:update(0.5)
    self:check(taken() == 'Audio:update', 'update runs the hooks that exist')

    local scene = Package.open(FIXTURES .. 'scene')
    local host = {
        settings = { services = { Hud = true, Audio = false } },
        package = scene,
        tag = 'A',
    }
    services:enter(host)
    self:check(
        taken() == 'Audio:pause,Hud:create A',
        'a scene pauses a project service that can resume and creates its own'
    )
    services:update(0.5)
    self:check(taken() == 'Hud:update', 'a paused service stays quiet')
    self:check(
        scene.environment.Hud == scene.classes.Hud.value and scene.classes.Hud.value ~= nil,
        'a scene service reads as a global of its scene'
    )
    services:leave(host)
    self:check(
        taken() == 'Hud:destroy,Audio:resume',
        'leaving the scene destroys its services and resumes the project ones'
    )

    local other = {
        settings = { services = { Audio = { volume = 0.3 }, Saves = false } },
        package = scene,
    }
    services:enter(other)
    self:check(
        taken() == 'Saves:destroy,Audio:configure 0.3',
        'a service without pause is destroyed, new settings go through configure'
    )
    self:check(
        fails(function()
            return Saves.data
        end, 'is a service that is not on here'),
        'reading a service that is off says so'
    )
    services:leave(other)
    self:check(
        taken() == 'Audio:configure 0.8,Saves:create',
        'leaving restores the project settings and creates the destroyed service again'
    )

    local frozen = { settings = { services = { Hud = true } }, package = scene, tag = 'F' }
    services:enter(frozen)
    taken()
    services:suspend(frozen)
    self:check(taken() == 'Hud:destroy', 'a frozen scene gives up its services')
    services:resumeScene(frozen)
    self:check(taken() == 'Hud:create F', 'a thawed scene gets them back')
    services:leave(frozen)
    taken()

    self:check(
        fails(function()
            services:enter({ settings = { services = { Audioo = true } }, package = scene })
        end, 'known: Audio, Hud, Needy, Saves'),
        'an unknown service name lists the known ones'
    )
    self:check(
        fails(function()
            services:enter({
                settings = { services = { Audio = { loudness = 1 } } },
                package = scene,
            })
        end, 'has no setting "loudness"'),
        'a scene cannot give a service a setting it does not declare'
    )
    services:release()
    self:check(
        taken() == 'Saves:destroy,Audio:destroy',
        'release destroys the services, newest first'
    )
    scene:release()

    ClassNames.installProject(FIXTURES .. 'loop')
    local cycle = Services.new({ stack = {} })
    self:check(
        fails(function()
            cycle:startProject({ Left = true, Right = true })
        end, 'Circular service dependency'),
        'services that need each other in create are reported'
    )

    ClassNames.uninstall()
    rawset(_G, 'ServicesLog', nil)
    ClassNames.installProject()
    return previous
end

return Module
