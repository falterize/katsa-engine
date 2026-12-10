-- Tool hotkeys (Console F1, Stats F3, Debug F4, Editor F2) are handled in the scene's `keypressed`
-- consume stage, which runs before the InputMap sees the key, so a tool key wins over a game action
-- bound to the same key (the InputMap itself has no priorities).
local TextFocus = require('../ui.widgets.textFocus')

local ToolKey = {}

-- True when `key` may act as a tool hotkey: not while text is being typed and not when it is the
-- scene's own menu key.
function ToolKey.allowed(scene, key)
    local input = scene.input
    return not TextFocus.current and not (input and input.menuKey == key)
end

return ToolKey
