-- Test helper: presses a tool hotkey (F1, F2, F4 ...) the way the loop does. Tool keys are InputMap
-- actions, so the key counts after the map publishes the press and the scene runs one frame.
local ToolKeys = {}

function ToolKeys.press(scene, key)
    scene:keypressed(key)
    scene:keyreleased(key)
    scene.input.map:update()
    scene:update(1 / 60, 1 / 60)
end

return ToolKeys
