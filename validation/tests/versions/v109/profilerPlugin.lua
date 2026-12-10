-- The profiler is a plugin: the manager starts with a null profiler, the plugin installs the real
-- one, a plugin brings the plugins it requires, and the plugin's scene module samples the renderer.
local Application = require('game.runtime.application')
local Plugins = require('source.engine.plugins')
local Null = require('source.engine.debug.profile.nullProfiler')
local Module = {}

function Module.run(self)
    local ran = Null:scope('x', function(a)
        return a + 1
    end, 1)
    self:check(
        ran == 2 and Null:begin() == nil and Null.isNull,
        'The null profiler runs task bodies and measures nothing'
    )
    local names = table.concat(Plugins.forScene({ devTools = true }), ',')
    self:check(
        names:find('imgui') and names:find('profiler') and names:find('devTools'),
        'Enabling a plugin enables the plugins it requires'
    )
    self:check(
        not self.manager.profiler.isNull,
        'The project plugins install the real profiler on the manager'
    )
    local profiler = self.manager.profiler
    profiler.enabled = true
    local scene = Application.new(self.manager, 'models')
    scene:load()
    scene:update(1 / 60, 1 / 60)
    scene:draw()
    self:check(
        profiler.samples['Main submission'] ~= nil and profiler.samples['Scene update'] ~= nil,
        'A scene frame fills the stage and renderer samples of the profiler'
    )
    profiler.enabled = false
    scene:release()
end

return Module
