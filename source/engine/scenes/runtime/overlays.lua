-- The scene's overlay layer: a canvas group above the HUD that pause menus, debug panels and tool
-- windows draw into. A runtime lists it first so later modules find `ui.overlays`; a module that
-- needs the layer without being sure it was listed asks `Overlays.layer(scene)`.
local Overlays = {}

-- The layer of the scene's UI, created on first use.
function Overlays.layer(scene)
    local ui = scene._ui
    if not ui.overlays then
        ui.overlays = ui:create('CanvasGroup', {
            position = { 0, 0, 0, 0 },
            size = { 0, 1280, 0, 720 },
            name = 'Overlays',
            zIndex = 50,
        })
    end
    return ui.overlays
end

function Overlays.install(scene)
    Overlays.layer(scene)
end

return Overlays
