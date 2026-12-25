-- A plugin's own settings survive when another plugin that requires it is enabled first
-- (devTools sorts before imgui and requires it).
local Plugins = require('source.engine.plugins')

local Module = {}

function Module.run(self)
    local imgui = Plugins.manifest('imgui')
    local before = imgui.options
    imgui.options = { fontSize = 13 }
    local ok, resolved = pcall(Plugins.resolve, { devTools = true, imgui = { fontSize = 18 } })
    imgui.options = before
    self:check(
        ok and resolved.options.imgui.fontSize == 18,
        'A required plugin keeps the settings the scene gives it: ' .. tostring(ok or resolved)
    )
end

return Module
