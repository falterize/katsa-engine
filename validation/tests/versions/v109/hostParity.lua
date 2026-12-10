-- One scene class: the host runs the project's module list, calls the
-- frame hooks of its modules in order, hands wheel and pointer events to the scene state, and
-- announces the presentation once.
local Application = require('game.runtime.application')
local Module = {}

function Module.run(self)
    local scene = Application.new(self.manager, 'physics2D')
    scene:load()
    self:check(
        scene._ui.adaptReference == nil,
        'UI offsets stay real pixels: there is no reference-layout conversion'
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
    -- Tool hotkeys are InputMap actions that outrank (and consume) a game action on the same key.
    local map = scene.input.map
    local fired = 0
    map:addAction('f1Game', { 'key:f1' })
    map:onPressed('f1Game', function()
        fired = fired + 1
    end)
    local hits = 0
    require('source.engine.debug.toolKey').bind(scene, 'console', 'f1', function()
        hits = hits + 1
    end)
    scene:keypressed('f1')
    scene:keyreleased('f1')
    map:update()
    scene:update(1 / 60, 1 / 60)
    self:check(
        map:getPriority('tool.console') > 0 and hits == 1 and fired == 0,
        'F1 is the tool.console action and a game action on F1 does not fire with it'
    )
    scene:release()
end

return Module
