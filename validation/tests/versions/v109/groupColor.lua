-- CanvasGroup: `groupColor` tints the whole group, a white group costs nothing extra, and without
-- `clip` the descendants may draw beyond the group's rectangle.
local Node = require('source.engine.nodes')
local Resources = require('source.engine.core.resources')
local UI = require('source.engine.ui')

local Module = {}

-- Draws a 24 px group at (20, 20) holding a white square that overflows it by 14 px on every side.
local function render(settings)
    local ui = UI.new(64, 64, Resources.new(require('validation.tests.fixtures.manifest')))
    ui.parent = Node.new('World3D', {})
    settings.position, settings.size = { 0, 20, 0, 20 }, { 0, 24, 0, 24 }
    local group = ui:create('CanvasGroup', settings, ui.content)
    ui:create('ImageRect', {
        position = { 0, -14, 0, -14 },
        size = { 0, 52, 0, 52 },
        image = 'white',
        imageColor = { 1, 1, 1 },
    }, group)
    local canvas = katsa.graphics.newCanvas(64, 64)
    katsa.graphics.push('all')
    katsa.graphics.setCanvas({ canvas, stencil = true })
    katsa.graphics.clear(0, 0, 0, 1)
    ui:draw()
    katsa.graphics.setCanvas()
    katsa.graphics.pop()
    local pixels = canvas:newImageData()
    local result = {
        inside = { pixels:getPixel(32, 32) },
        outside = { pixels:getPixel(10, 10) },
        offscreen = group._groupCanvas ~= nil,
        color = group.groupColor,
    }
    pixels:release()
    canvas:release()
    ui:release()
    return result
end

function Module.run(self)
    local plain = render({ clip = true })
    self:check(
        plain.color[1] == 1 and plain.color[2] == 1 and plain.color[3] == 1,
        'A CanvasGroup is white by default'
    )
    self:check(not plain.offscreen, 'An opaque white CanvasGroup draws without an offscreen canvas')
    self:check(
        plain.inside[1] > 0.9 and plain.outside[1] < 0.1,
        'A clipping group stops its descendants at its rectangle'
    )

    local tinted = render({ clip = true, groupColor = { 1, 0, 0 } })
    self:check(tinted.offscreen, 'A tinted CanvasGroup renders into its canvas')
    self:check(
        tinted.inside[1] > 0.9 and tinted.inside[2] < 0.1 and tinted.inside[3] < 0.1,
        'groupColor multiplies the colour of the whole group'
    )

    -- Without `clip` the group is an ordinary element: its descendants may leave it.
    local open = render({ groupColor = { 1, 0, 0 } })
    self:check(
        open.outside[1] > 0.9 and open.outside[2] < 0.1,
        'Without clip descendants draw beyond the group rectangle'
    )
    local faded = render({ transparency = 0.5 })
    self:check(
        faded.offscreen and faded.outside[1] > 0.4 and faded.outside[1] < 0.6,
        'A translucent group without clip keeps its overflow translucent'
    )
end

return Module
