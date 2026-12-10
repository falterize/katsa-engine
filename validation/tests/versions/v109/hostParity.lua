-- One scene class: the host runs the project's module list and the reference UI layout, calls the
-- frame hooks of its modules in order, hands wheel and pointer events to the scene state, and
-- announces the presentation once.
local Application = require('game.runtime.application')
local Module = {}

function Module.run(self)
    local scene = Application.new(self.manager, 'physics2D')
    scene:load()
    self:check(
        scene:uiReference()[1] == 1280 and scene._ui.layoutMode == 'Viewport' and scene._ui.width > 0,
        'The project gives a scene the 1280x720 reference layout, converted to the viewport'
    )
    local order = {}
    scene.moduleList[#scene.moduleList + 1] = {
        update = function()
            order[#order + 1] = 'update'
        end,
        beforeUpdate = function()
            order[#order + 1] = 'before'
        end,
        afterUpdate = function()
            order[#order + 1] = 'after'
        end,
    }
    scene:update(1 / 60, 1 / 60)
    self:check(
        table.concat(order, ',') == 'update,before,after',
        'A module sees update, then the frame before and after the scene update'
    )
    local wheel
    scene.state.wheelmoved = function(_, _, y)
        wheel = y
        return true
    end
    scene:wheelmoved(0, 2)
    self:check(wheel == 2, 'The scene state takes the wheel before the UI')
    local presented = 0
    scene.moduleList[#scene.moduleList + 1] = {
        presentation = function()
            presented = presented + 1
        end,
    }
    scene:preparePresentation()
    self:check(presented == 0, 'The presentation is announced only once')
    scene:release()
end

return Module
