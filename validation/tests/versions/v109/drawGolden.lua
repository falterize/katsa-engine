-- 2D primitives and text render the same pixels as before the allocation work: every case is
-- checksummed and compared with a value recorded from the implementation that allocated per call.
local Module = {}

local SIZE = 64

local function checksum(image)
    local sum = 0
    for y = 0, SIZE - 1 do
        for x = 0, SIZE - 1 do
            local r, g, b, a = image:getPixel(x, y)
            local v = math.floor(r * 255 + 0.5) * 3
                + math.floor(g * 255 + 0.5) * 5
                + math.floor(b * 255 + 0.5) * 7
                + math.floor(a * 255 + 0.5) * 11
            sum = (sum + v * ((y * SIZE + x) % 97 + 1)) % 2147483647
        end
    end
    return sum
end

-- Each case draws into a cleared canvas. Cases that reuse scratch buffers run in an order that
-- grows and shrinks the geometry, so stale data from a larger shape would show up.
local cases = {
    {
        'rectangle fill',
        function(g)
            g.rectangle('fill', 4, 4, 40, 30)
        end,
    },
    {
        'rectangle line',
        function(g)
            g.setLineWidth(3)
            g.rectangle('line', 4, 4, 40, 30)
        end,
    },
    {
        'rounded rectangle fill',
        function(g)
            g.rectangle('fill', 4, 4, 50, 40, 10, 6, 8)
        end,
    },
    {
        'rounded rectangle line',
        function(g)
            g.setLineWidth(2)
            g.rectangle('line', 4, 4, 50, 40, 12, 12, 12)
        end,
    },
    {
        'small rounded rectangle',
        function(g)
            g.rectangle('fill', 8, 8, 20, 20, 4, 4, 3)
        end,
    },
    {
        'large rounded rectangle',
        function(g)
            g.rectangle('fill', 2, 2, 60, 60, 20, 20, 24)
        end,
    },
    {
        'circle fill',
        function(g)
            g.circle('fill', 32, 32, 20, 24)
        end,
    },
    {
        'circle line',
        function(g)
            g.setLineWidth(3)
            g.circle('line', 32, 32, 22, 32)
        end,
    },
    {
        'small circle',
        function(g)
            g.circle('fill', 20, 20, 6, 6)
        end,
    },
    {
        'large circle',
        function(g)
            g.circle('fill', 32, 32, 30, 64)
        end,
    },
    {
        'polyline miter',
        function(g)
            g.setLineJoin('miter')
            g.setLineWidth(4)
            g.line(6, 6, 30, 50, 56, 10, 40, 40)
        end,
    },
    {
        'polyline bevel',
        function(g)
            g.setLineJoin('bevel')
            g.setLineWidth(5)
            g.line(6, 56, 30, 10, 56, 50)
        end,
    },
    {
        'polyline none',
        function(g)
            g.setLineJoin('none')
            g.setLineWidth(3)
            g.line(6, 6, 30, 50, 56, 10)
        end,
    },
    {
        'closed polygon line',
        function(g)
            g.setLineWidth(3)
            g.polygon('line', 8, 8, 56, 12, 48, 56, 12, 48)
        end,
    },
    {
        'polygon fill',
        function(g)
            g.polygon('fill', 8, 8, 56, 12, 48, 56, 12, 48)
        end,
    },
    {
        'text',
        function(g)
            g.print('Katsa 42', 4, 4)
        end,
    },
    {
        'text transform',
        function(g)
            g.print('Move', 30, 30, 0.4, 1.5, 1.2, 4, 4, 0.1, 0)
        end,
    },
    {
        'text lines',
        function(g)
            g.print('one\ntwo\nthree', 4, 4)
        end,
    },
    {
        'text lines then single',
        function(g)
            g.print('a\nb', 4, 4)
            g.print('c', 30, 30)
        end,
    },
    {
        'text colored',
        function(g)
            g.print({ { 1, 0, 0 }, 'red ', { 0, 1, 0 }, 'green' }, 4, 20)
        end,
    },
    {
        'text number',
        function(g)
            g.print(1234, 4, 4)
        end,
    },
    {
        'text empty',
        function(g)
            g.print('', 4, 4)
            g.print('x', 10, 10)
        end,
    },
    {
        'printf',
        function(g)
            g.printf('wrapped text goes here', 2, 4, 56, 'center')
        end,
    },
    {
        'transformed rectangle',
        function(g)
            g.translate(32, 32)
            g.rotate(0.5)
            g.scale(1.3, 0.8)
            g.rectangle('fill', -10, -10, 20, 20, 4, 4, 6)
        end,
    },
}

local function render(graphics, canvas, draw)
    graphics.push('all')
    graphics.setCanvas(canvas)
    graphics.clear(0, 0, 0, 0)
    graphics.setColor(1, 0.8, 0.4, 1)
    draw(graphics)
    graphics.setCanvas()
    graphics.pop()
    return checksum(canvas:newImageData())
end

local function instanced(graphics, canvas)
    local mesh = graphics.newMesh({
        { 'VertexPosition', 'float', 2 },
        { 'VertexColor', 'byte', 4 },
    }, {
        { 0, 0, 255, 0, 0, 255 },
        { 12, 0, 0, 255, 0, 255 },
        { 0, 12, 0, 0, 255, 255 },
    }, 'triangles', 'dynamic')
    return render(graphics, canvas, function(g)
        g.drawInstanced(mesh, 2, 10, 6, 0.3, 1.5, 1, 1, 1, 0, 0)
        g.drawInstanced(mesh, 1, 40, 30)
        g.draw(mesh, 20, 40, 0.2)
    end)
end

-- Golden checksums recorded from the previous implementation (see the case names above).
Module.golden = {
    ['rectangle fill'] = 316675320,
    ['rectangle line'] = 110609616,
    ['rounded rectangle fill'] = 514339488,
    ['rounded rectangle line'] = 82424160,
    ['small rounded rectangle'] = 92607840,
    ['large rounded rectangle'] = 845287872,
    ['circle fill'] = 332338032,
    ['circle line'] = 105417000,
    ['small circle'] = 19094400,
    ['large circle'] = 736890024,
    ['polyline miter'] = 112206120,
    ['polyline bevel'] = 133618368,
    ['polyline none'] = 76170744,
    ['closed polygon line'] = 133061448,
    ['polygon fill'] = 460514496,
    ['text'] = 28350863,
    ['text transform'] = 35726665,
    ['text lines'] = 46911333,
    ['text lines then single'] = 14272863,
    ['text colored'] = 26326129,
    ['text number'] = 20637347,
    ['text empty'] = 3378041,
    ['printf'] = 87672068,
    ['transformed rectangle'] = 96034224,
    ['drawInstanced'] = 43764703,
}

function Module.compute(graphics)
    local canvas = graphics.newCanvas(SIZE, SIZE)
    local out = {}
    for _, case in ipairs(cases) do
        out[case[1]] = render(graphics, canvas, case[2])
    end
    out['drawInstanced'] = instanced(graphics, canvas)
    return out
end

function Module.run(self)
    local out = Module.compute(katsa.graphics)
    if os.getenv('KATSA_GOLDEN') then
        for _, case in ipairs(cases) do
            print(string.format("    ['%s'] = %d,", case[1], out[case[1]]))
        end
        print(string.format("    ['drawInstanced'] = %d,", out.drawInstanced))
        return
    end
    -- Run twice: the second pass reuses every scratch buffer the first one filled.
    local again = Module.compute(katsa.graphics)
    for name, value in pairs(Module.golden) do
        self:check(out[name] == value, 'Drawing ' .. name .. ' keeps its recorded pixels')
        self:check(again[name] == value, 'Drawing ' .. name .. ' again keeps its recorded pixels')
    end
end

return Module
