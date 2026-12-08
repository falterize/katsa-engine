-- Render allocation budget: a request above maxRenderPixels is reduced and the log says so once.
local Resources = require('source.engine.core.resources')
local Renderer = require('source.engine.graphics.pipeline.renderer')

local Module = {}

function Module.run(self)
    local resources = Resources.new(require('validation.tests.fixtures.manifest'))
    local renderer = Renderer.new(resources)
    local reports = {}
    local warn = katsa.log.warn
    katsa.log.warn = function(text, ...)
        if tostring(text):find('Render quality reduced', 1, true) then
            reports[#reports + 1] = tostring(text)
        end
        return warn(text, ...)
    end
    renderer.msaa, renderer.renderDensity = 0, 1
    renderer:resize(160, 90)
    self:check(#reports == 0, 'A render inside the budget logs nothing')
    renderer.renderDensity, renderer.maxRenderPixels = 2, 160 * 90
    renderer:resize(160, 90)
    self:check(
        #reports == 1 and reports[1]:find('renderDensity 2.00 -> 1.00', 1, true),
        'A density above maxRenderPixels is reduced and logged with both values'
    )
    self:check(renderer.density < 1.01, 'The canvas really uses the reduced density')
    renderer:resize(160, 90)
    self:check(#reports == 1, 'The same request does not log again')
    katsa.log.warn = warn
end

return Module
