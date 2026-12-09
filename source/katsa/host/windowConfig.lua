local Display = require('./displayDpi')

local Config = {}

function Config.apply(settings, project)
    Display.initialize()
    local window = project.window or {}
    settings.identity = assert(project.identity, 'Project requires a stable save identity')
    settings.version = '11.5'
    settings.console = project.console == true
    settings.window.title = project.title or 'Katsa Game'
    settings.window.width, settings.window.height =
        Display.initialSize(window.width or 1280, window.height or 720)
    local scale = Display.systemScale()
    settings.window.minwidth =
        math.min(settings.window.width, math.floor((window.minwidth or 320) * scale + 0.5))
    settings.window.minheight =
        math.min(settings.window.height, math.floor((window.minheight or 240) * scale + 0.5))
    settings.window.resizable = true
    settings.window.highdpi = true
    settings.window.depth, settings.window.stencil = 24, 8
    -- Phones need vertical sync for even frame pacing (an uncapped swap loop gives 80+ FPS on
    -- average but uneven frames, and heats the device); desktop keeps it off for benchmarks.
    -- Environment.rendering.vsync takes this value as its default.
    settings.window.vsync = require('source.katsa.core.native.native').os() == 'Android'
    for key, value in pairs(window) do
        if key ~= 'width' and key ~= 'height' and key ~= 'minwidth' and key ~= 'minheight' then
            settings.window[key] = value
        end
    end
    -- conf.lua says `vsync = true | false | 'adaptive'`; the platform takes the swap interval.
    local vsync = settings.window.vsync
    settings.window.vsync = vsync == 'adaptive' and -1 or vsync == true and 1 or 0
    settings.modules.physics = true
    settings.modules.video = false
    settings.externalstorage = project.externalStorage == true
end

return Config
