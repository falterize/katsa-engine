-- The developer tools of a scene: the ImGui tool bar, Console, Debug, Explorer and Properties, and
-- the in-scene Debug menu for machines without the ImGui library. The scene host installs the
-- modules listed as `sceneModules` in plugin.lua; this table only names them for code that wants
-- to reach them directly (`Plugins.require('devTools').Editor.install(scene)`).
local DevTools = {
    Editor = require('./editor'),
    DebugMenu = require('./debugMenu'),
    ShadowProbe = require('./shadowProbe'),
}

return DevTools
