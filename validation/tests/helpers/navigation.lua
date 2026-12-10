-- Test helper: whether the scene shows its engine navigation (the ImGui tool bar of devTools).
local Navigation = {}

function Navigation.visible(scene)
    local editor = scene:module('editor')
    return editor ~= nil and editor.imgui ~= nil and not editor.imgui.hidden
end

return Navigation
