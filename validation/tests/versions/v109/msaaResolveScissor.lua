-- A multisampled canvas is resolved when it is first sampled. That often happens while a clipped UI
-- is drawn, and the resolve must still cover the whole canvas: a blit is clipped by the scissor
-- test, so a nested 3D view showed only the part of its picture under its own screen rectangle.
local Module = {}

function Module.run(self)
    local g = katsa.graphics
    local source = g.newCanvas(64, 32, { msaa = 4 })
    local target = g.newCanvas(64, 32)
    g.push('all')
    g.setCanvas(source)
    g.clear(0, 1, 0, 1)
    g.setCanvas(target)
    g.clear(0, 0, 0, 1)
    -- Sampled for the first time under a scissor on its left part.
    g.setScissor(0, 0, 16, 32)
    g.draw(source)
    g.setScissor()
    g.draw(source)
    g.setCanvas()
    g.pop()
    local data = target:newImageData()
    local _, green = data:getPixel(48, 16)
    self:check(
        green > 0.9,
        ('A multisampled canvas first sampled under a scissor resolves whole (green %.2f at the right)'):format(
            green
        )
    )
    source:release()
    target:release()
end

return Module
