local bit = require('bit')

-- The scene's main bar: a fixed strip along the top with the buttons that modules registered with
-- `host:addToolbarItem` (devTools: Console, Debug, Explorer, Properties; a project may add its own,
-- like Menu or Pause). It is shown while the host's `hidden` flag is not set
-- (presentation.navigation = false hides it).
local Toolbar = {}

local HEIGHT = 40

local function flags(ig)
    local C = ig.C
    return bit.bor(
        C.ImGuiWindowFlags_NoTitleBar,
        C.ImGuiWindowFlags_NoResize,
        C.ImGuiWindowFlags_NoMove,
        C.ImGuiWindowFlags_NoScrollbar,
        C.ImGuiWindowFlags_NoSavedSettings,
        C.ImGuiWindowFlags_NoCollapse
    )
end

-- A button that stays highlighted while its window is open.
local function toggle(ig, label, active)
    if active then
        ig.pushColor('Button', 0.16, 0.42, 0.62, 1)
    end
    local pressed = ig.button(label)
    if active then
        ig.popColor()
    end
    return pressed
end

function Toolbar.height()
    return HEIGHT
end

function Toolbar.draw(ig, scene, host)
    if host.hidden then
        return
    end
    local width = ig.displaySize()
    ig.setNextWindowPos(0, 0, ig.C.ImGuiCond_Always)
    ig.setNextWindowSize(width, HEIGHT, ig.C.ImGuiCond_Always)
    ig.setNextWindowBgAlpha(0.92)
    local visible = ig.begin('##katsaToolbar', nil, flags(ig))
    if visible then
        for index, item in ipairs(host:toolbarItems()) do
            if index > 1 then
                ig.sameLine()
            end
            local active = item.tool ~= nil and host:isOpen(item.tool)
            if item.active then
                active = item.active(host)
            end
            if toggle(ig, item.label, active) then
                if item.onClick then
                    item.onClick(host, scene)
                elseif item.tool then
                    host:toggle(item.tool)
                end
            end
        end
    end
    ig.finish()
end

return Toolbar
