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

-- A rounded, clipping ancestor masks its subtree with the stencil; an ignoring child leaves it.
local function roundedPixels(mode)
    local ui = UI.new(64, 64, Resources.new(require('validation.tests.fixtures.manifest')))
    ui.parent = Node.new('World3D', {})
    local frame = ui:create(
        'Frame',
        { x = 20, y = 20, width = 24, height = 24, color = { 1, 0, 0, 1 }, clip = true },
        ui.content
    )
    ui:create('UICorner', { cornerRadius = 10 }, frame)
    local holder = ui:create('Frame', { width = 24, height = 24, color = { 0, 0, 0, 0 } }, frame)
    ui:create('ImageRect', {
        x = -14, y = -14, width = 52, height = 52, image = 'white', tint = { 0, 1, 0, 1 },
        clipMode = mode,
    }, holder)
    local canvas = katsa.graphics.newCanvas(64, 64)
    katsa.graphics.push('all')
    katsa.graphics.setCanvas({ canvas, stencil = true })
    katsa.graphics.clear(0, 0, 1, 1)
    ui:draw()
    katsa.graphics.setCanvas()
    katsa.graphics.pop()
    local pixels = canvas:newImageData()
    local function green(x, y)
        local r, g, b = pixels:getPixel(x, y)
        return g > 0.9 and r < 0.1 and b < 0.1
    end
    local result = { outside = green(10, 10), corner = green(21, 21), center = green(32, 32) }
    pixels:release()
    canvas:release()
    ui:release()
    return result
end

function Module.run(self)
    local ui, popup = build('ignore')
    ui:layout()
    local limit = popup._clip
    self:check(limit == nil or limit[1] <= 0 and limit[3] >= 300, 'An ignoring node keeps no clip of its ancestors')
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

    -- A CanvasGroup renders into a canvas of its own size: an ignoring descendant stays in it.
    ui = UI.new(300, 200, Resources.new(require('validation.tests.fixtures.manifest')))
    ui.parent = Node.new('World3D', {})
    local group = ui:create('CanvasGroup', {
        x = 20, y = 20, width = 100, height = 100, transparency = 0.5, clip = true,
    }, ui.content)
    local inner = ui:create('Frame', {
        x = 10, y = 10, width = 200, height = 30, color = { 1, 0, 0, 1 },
        interactive = true, clipMode = 'ignore',
    }, group)
    ui:layout()
    local c = inner._clip
    self:check(c and c[1] == 20 and c[3] == 120, 'An ignoring node is limited to its CanvasGroup')
    self:check(ui:hit(200, 45) ~= inner and ui:hit(60, 45) == inner, 'Input stops at the CanvasGroup edge too')

    local masked, free = roundedPixels('inherit'), roundedPixels('ignore')
    self:check(not masked.outside and not masked.corner and masked.center, 'A rounded clipping ancestor masks a child by default')
    self:check(free.outside and free.corner and free.center, 'An ignoring child leaves the rounded mask and the clip of its ancestor')
end

return Module
