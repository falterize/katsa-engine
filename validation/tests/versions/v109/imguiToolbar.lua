-- The ImGui main bar keeps its buttons on one row in every frame, not only in the frame where
-- the first one is clicked (a sameLine inside the click branch wrapped them under it and cut them
-- off). The buttons come from the host's toolbar item list, ordered by `order`.
local Module = {}

function Module.run(self)
    local Toolbar = require('source.plugins.tools.imgui.toolbar')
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
        local clicks = 0
        local host = setmetatable({
            hidden = false,
            isOpen = function()
                return false
            end,
            toggle = function() end,
            defer = function() end,
        }, { __index = require('source.plugins.tools.imgui.host') })
        host:addToolbarItem({ id = 'b', label = 'Debug', order = 50, tool = 'debug' })
        host:addToolbarItem({
            id = 'a',
            label = 'Menu',
            order = 10,
            onClick = function()
                clicks = clicks + 1
            end,
        })
        host:addToolbarItem({ id = 'c', label = 'Explorer', tool = 'explorer' })
        local scene = {}
        Toolbar.draw(ig, scene, host)
        return table.concat(log, ' '), clicks
    end
    local quiet = frame(nil)
    self:check(
        quiet == 'Menu | Debug | Explorer',
        'The main bar buttons share one row while nothing is clicked'
    )
    local layout, clicks = frame('Menu')
    self:check(
        layout == quiet and clicks == 1,
        'A click on the first button runs its action and does not change the layout'
    )
end

return Module
