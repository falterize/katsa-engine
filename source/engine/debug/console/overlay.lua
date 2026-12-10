-- The Stats and Console overlays (F3 / F6 / F1, three fingers on a phone). Scene-independent: it
-- is installed by a runtime's module list and adds only its own layer to the scene UI.
local ToolKey = require('../toolKey')

local Overlay = { name = 'overlay' }
Overlay.__index = Overlay

function Overlay.install(scene)
    return setmetatable({
        scene = scene,
        -- Three fingers at once open the console: a phone has no F1.
        gesture = require('source.engine.debug.console.touchGesture').new(3),
    }, Overlay)
end

-- Hooks ---------------------------------------------------------------------------------------

function Overlay:created()
    local scene = self.scene
    local ui = scene._ui
    local Statistics = require('source.engine.debug.profile.statistics.definitions')
    local Console = require('source.engine.debug.console.consolePanel')
    local layer = ui:container({ size = { 1, 0, 1, 0 }, zIndex = 1000 }, ui.content)
    scene.statistics = Statistics.new(scene, layer)
    scene.statistics.replaced = self.replaced
    scene.console = Console.new(ui, layer)
end

function Overlay:resize()
    self.scene.statistics.panel:resize()
end

function Overlay:update()
    self.scene.console:update()
end

function Overlay:beforeUI()
    self.scene.statistics:sample()
end

function Overlay:pointerpressed(id)
    if self.gesture:press(id) then
        self.scene.console:toggle()
    end
    return false
end

function Overlay:pointerreleased(id)
    self.gesture:release(id)
end

Overlay.pointercancelled = Overlay.pointerreleased

-- Runs in the consume stage, before game actions see the key (the InputMap has no priorities).
function Overlay:keypressed(key)
    local scene = self.scene
    if not ToolKey.allowed(scene, key) then
        return false
    end
    if key == 'f3' then
        scene.showStats = not scene.showStats
    elseif key == 'f6' then
        scene.statistics:export(30)
    elseif key == 'f1' then
        scene.console:toggle()
    else
        return false
    end
    return true
end

-- The ImGui Stats window replaces the legacy panel.
function Overlay:imguiAttached()
    self.replaced = true
    local statistics = self.scene.statistics
    if statistics then
        statistics.replaced = true
    end
end

-- A first-person view hides the Stats panel.
function Overlay:immersion(captured)
    if captured then
        self.scene.showStats = false
    end
end

function Overlay:release()
    local scene = self.scene
    if scene.console then
        scene.console:release()
        scene.console = nil
    end
end

return Overlay
