-- clipMode = 'ignore': a node escapes the clips of its ancestors (a popup), but not a ScrollFrame
-- window, and still clips its own descendants.
local Node = require('source.engine.nodes')
local Resources = require('source.engine.core.resources')
local UI = require('source.engine.ui')

local Module = {}

local function build(mode, scrolled)
    local ui = UI.new(300, 200, Resources.new(require('validation.tests.fixtures.manifest')))
    ui.parent = Node.new('World3D', {})
    local panel = ui:container(
        { position = { 0, 20, 0, 20 }, size = { 0, 100, 0, 100 }, clip = true },
        ui.content
    )
    local host = panel
    if scrolled then
        host = ui:scroll({ size = { 0, 100, 0, 100 }, canvasSize = { 0, 100, 0, 100 } }, panel)
    end
    local popup = ui:container({
        position = { 0, 10, 0, 10 },
        size = { 0, 200, 0, 30 },
        backgroundColor = { 1, 0, 0 },
        backgroundTransparency = 0,
        clipMode = mode,
        interactive = true,
    }, host)
    return ui, popup
end

local function red(ui, x, y)
    local canvas = katsa.graphics.newCanvas(300, 200)
    katsa.graphics.push('all')
    katsa.graphics.setCanvas({ canvas, stencil = true })
    katsa.graphics.clear(0, 0, 0, 1, 0)
    ui:draw()
    katsa.graphics.pop()
    local image = canvas:newImageData()
    local value = image:getPixel(x, y)
    image:release()
    return value
end

function Module.run(self)
    local ui, popup = build('ignore')
    ui:layout()
    self:check(popup._clip == nil, 'An ignoring node has no inherited clip')
    self:check(red(ui, 200, 45) > 0.9, 'An ignoring node is drawn outside its clipping parent')
    self:check(ui:hit(200, 45) == popup, 'An ignoring node receives input outside its clipping parent')

    ui, popup = build('inherit')
    ui:layout()
    self:check(popup._clip ~= nil and red(ui, 200, 45) < 0.1, 'The default mode keeps the ancestor clip')

    -- A ScrollFrame window stays a hard limit.
    ui, popup = build('ignore', true)
    ui:layout()
    self:check(popup._clip ~= nil and red(ui, 200, 45) < 0.1, 'An ignoring node cannot leave a ScrollFrame')
    self:check(red(ui, 60, 45) > 0.9, 'An ignoring node is still drawn inside the ScrollFrame')
end

return Module
