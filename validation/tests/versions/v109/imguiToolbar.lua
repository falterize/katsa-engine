-- The ImGui main bar keeps its buttons on one row in every frame, not only in the frame where
-- Menu is clicked (a sameLine inside the click branch wrapped them under Menu and cut them off).
local Module = {}

function Module.run(self)
    local Toolbar = require('source.plugins.imgui.toolbar')
    local function frame(clicked)
        local log = {}
        local ig = setmetatable({
            C = setmetatable({}, {
                __index = function()
                    return 0
                end,
            }),
            displaySize = function()
                return 800, 600
            end,
            button = function(label)
                log[#log + 1] = label
                return clicked == label
            end,
            sameLine = function()
                log[#log + 1] = '|'
            end,
        }, {
            __index = function()
                return function()
                    return true
                end
            end,
        })
        local host = {
            hidden = false,
            isOpen = function()
                return false
            end,
            toggle = function() end,
            defer = function() end,
        }
        local scene = {
            manager = { homeScene = 'menu' },
            pauseMenu = { toggle = function() end },
            audio = { play = function() end },
        }
        Toolbar.draw(ig, scene, host)
        return table.concat(log, ' ')
    end
    local quiet = frame(nil)
    self:check(
        quiet == 'Menu | Pause | Stats | Debug | Explorer | Properties',
        'The main bar buttons share one row while nothing is clicked'
    )
    self:check(frame('Menu') == quiet, 'A click on Menu does not change the layout')
end

return Module
