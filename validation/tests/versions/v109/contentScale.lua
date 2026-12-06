-- Content scaling: the layout geometry (Godot's stretch settings) and a window drawing into it.
local ContentScale = require('source.katsa.platform.contentScale')

local Module = {}

local function layout(options, w, h)
    return ContentScale.layout(ContentScale.normalize(options), w, h, w, h)
end

function Module.run(self)
    local keep = layout({ width = 256, height = 320, mode = 'viewport', aspect = 'keep', scaleMode = 'integer' }, 1920, 1080)
    self:check(keep.lw == 256 and keep.lh == 320 and keep.sx == 3 and keep.rw == 768 and keep.rx == 576, 'Keep with integer scale centres a 3x picture with bars')
    local fractional = layout({ width = 640, height = 360, mode = 'viewport', aspect = 'expand' }, 1366, 768)
    self:check(fractional.lw == 640 and fractional.lh == 360 and math.abs(fractional.sx - 2.1333) < 0.001, 'Fractional scale fills the window')
    local width = layout({ width = 100, height = 100, mode = 'viewport', aspect = 'keepWidth' }, 200, 400)
    self:check(width.lw == 100 and width.lh == 200, 'Keep width shows more below in a taller window')
    local height = layout({ width = 100, height = 100, mode = 'viewport', aspect = 'keepHeight' }, 400, 200)
    self:check(height.lh == 100 and height.lw == 200, 'Keep height shows more at the sides in a wider window')
    local ignore = layout({ width = 100, height = 50, mode = 'viewport', aspect = 'ignore' }, 300, 300)
    self:check(ignore.sx == 3 and ignore.sy == 6 and ignore.rw == 300 and ignore.rh == 300, 'Ignore stretches to the window')
    local items = layout({ width = 256, height = 320, mode = 'canvasItems', aspect = 'keep' }, 1920, 1080)
    self:check(items.d == 3.375 and items.pw == 864 and items.lw == 256, 'Canvas items draws at the window resolution')
    local disabled = layout({ mode = 'disabled', factor = 2 }, 800, 600)
    self:check(disabled.lw == 400 and disabled.lh == 300 and disabled.d == 2, 'Disabled with a factor makes units bigger')
    self:check(ContentScale.layout(ContentScale.normalize({}), 800, 600, 800, 600) == nil, 'Without a base size nothing is scaled')
    local x, y = ContentScale.toContent(keep, 1, 576 + 3 * 10, 60 + 3 * 20)
    self:check(x == 10 and y == 20, 'The pointer is mapped back into game units')

    -- A real window: the game sees the content size, the picture is scaled into the window.
    local window = assert(katsa.window.create(400, 300, { title = 'Content', id = 'ContentProbe' }))
    window:setContentScale({ width = 64, height = 48, mode = 'viewport', aspect = 'keep', scaleMode = 'integer' })
    local w, h = window:getSize()
    local cw, ch = window:getContentSize()
    self:check(w == 400 and h == 300 and cw == 64 and ch == 48, 'The window keeps its size and reports the content size')
    local seen
    window:draw(function()
        seen = { katsa.graphics.getDimensions() }
        katsa.graphics.clear(0, 0, 0, 1)
        katsa.graphics.setColor(1, 0, 0, 1)
        katsa.graphics.rectangle('fill', 0, 0, 32, 48)
        katsa.graphics.setColor(0, 1, 0, 1)
        katsa.graphics.rectangle('fill', 32, 0, 32, 48)
        katsa.graphics.setColor(1, 1, 1, 1)
        katsa.graphics.flushBatch()
        seen.shot = katsa.graphics.getRootCanvas():newImageData()
    end)
    self:check(seen[1] == 64 and seen[2] == 48, 'Scenes draw in the content size')
    self:check(seen.shot and seen.shot:getWidth() == 64 and seen.shot:getHeight() == 48, 'The window draws into a canvas of the content size')
    local r, g = seen.shot:getPixel(5, 5)
    local _, g2 = seen.shot:getPixel(60, 5)
    self:check(r > 0.9 and g < 0.1 and g2 > 0.9, 'The content holds what was drawn')
    window:setContentScale({ mode = 'disabled' })
    self:check(window:getContentLayout() == nil and select(1, window:getContentSize()) == 400, 'Switching it off restores the window size')
    window:close()
end

return Module
