-- katsa runtime details: paste clips to both images, clear() with no colour uses the background
-- colour, and captureScreenshot names the targets it takes.
local Module = {}

function Module.run(self)
    local source = katsa.image.newImageData(4, 4)
    source:mapPixel(function()
        return 1, 0, 0, 1
    end)
    local target = katsa.image.newImageData(4, 4)
    -- The rectangle runs past the source's right and bottom edges and off the target's left.
    local ok = pcall(target.paste, target, source, -1, 0, 2, 2, 8, 8)
    local r1 = target:getPixel(0, 0)
    local r2 = target:getPixel(1, 0)
    self:check(
        ok and r1 == 1 and r2 == 0,
        'paste copies only the part inside both images (no read past the source)'
    )

    local canvas = katsa.graphics.newCanvas(4, 4, { dpiscale = 1 })
    local br, bg, bb, ba = katsa.graphics.getBackgroundColor()
    katsa.graphics.push('all')
    katsa.graphics.setBackgroundColor(0, 0, 1, 1)
    katsa.graphics.setCanvas(canvas)
    katsa.graphics.clear()
    katsa.graphics.pop()
    katsa.graphics.setBackgroundColor(br, bg, bb, ba)
    local pixels = canvas:newImageData()
    local r, g, b, a = pixels:getPixel(1, 1)
    pixels:release()
    canvas:release()
    self:check(
        r == 0 and g == 0 and b == 1 and a == 1,
        'clear() with no colour uses the background colour'
    )
    self:check(
        not pcall(katsa.graphics.captureScreenshot, {}),
        'captureScreenshot refuses a target that is not a file name or a function'
    )
end

return Module
