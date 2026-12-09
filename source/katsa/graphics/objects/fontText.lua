-- Font text objects: styled strings that keep their layout and draw as quads.
local plain = require('./fontPlain')

local Text = {}

local TextMethods = {}
TextMethods.__index = TextMethods

function Text.new(font, text)
    local self = setmetatable({ _font = font, _entries = {}, _width = 0, _height = 0 }, TextMethods)
    if text ~= nil then
        self:set(text)
    end
    return self
end

local function recompute(self)
    local width, height = 0, 0
    for _, e in ipairs(self._entries) do
        width = math.max(width, e.x + e.width)
        height = math.max(height, e.y + e.height)
    end
    self._width, self._height = width, height
end

local function measure(font, text, limit)
    if limit then
        local width, lines = font:getWrap(text, limit)
        return math.max(width, 0), #lines * font:getHeight() * font:getLineHeight()
    end
    local lines = 1
    for _ in plain(text):gmatch('\n') do
        lines = lines + 1
    end
    return font:getWidth(text), lines * font:getHeight() * font:getLineHeight()
end

function TextMethods:set(text)
    self._entries = {}
    if text ~= nil and text ~= '' then
        self:add(text, 0, 0)
    else
        recompute(self)
    end
end

function TextMethods:setf(text, limit, align)
    self._entries = {}
    if text ~= nil then
        self:addf(text, limit, align, 0, 0)
    end
end

function TextMethods:add(text, x, y, angle, sx, sy, ox, oy, kx, ky)
    local width, height = measure(self._font, text)
    self._entries[#self._entries + 1] = {
        text = text,
        x = x or 0,
        y = y or 0,
        args = { x or 0, y or 0, angle, sx, sy, ox, oy, kx, ky },
        width = width,
        height = height,
    }
    recompute(self)
    return #self._entries
end

function TextMethods:addf(text, limit, align, x, y, angle, sx, sy, ox, oy, kx, ky)
    local width, height = measure(self._font, text, limit)
    self._entries[#self._entries + 1] = {
        text = text,
        x = x or 0,
        y = y or 0,
        limit = limit,
        align = align or 'left',
        args = { x or 0, y or 0, angle, sx, sy, ox, oy, kx, ky },
        width = limit,
        height = height,
    }
    recompute(self)
    return #self._entries
end

function TextMethods:clear()
    self._entries = {}
    recompute(self)
end

function TextMethods:setFont(font)
    self._font = font
end

function TextMethods:getFont()
    return self._font
end

function TextMethods:getWidth()
    return self._width
end

function TextMethods:getHeight()
    return self._height
end

function TextMethods:getDimensions()
    return self._width, self._height
end

function TextMethods:release()
    return true
end

function TextMethods:type()
    return 'Text'
end

function TextMethods:typeOf(name)
    return name == 'Text' or name == 'Drawable' or name == 'Object'
end

function TextMethods:_draw2D(graphics, matrix)
    local state = graphics._state
    -- Saved in locals: `{ unpack(t) }` here was the single most expensive call of a UI draw
    -- (it allocated a table and ran the slow unpack for every Text object, every frame).
    local transform = state.transform
    local s1, s2, s3, s4, s5, s6 =
        transform[1], transform[2], transform[3], transform[4], transform[5], transform[6]
    for i = 1, 6 do
        transform[i] = matrix[i]
    end
    local savedFont = state.font
    state.font = self._font
    for _, e in ipairs(self._entries) do
        local a = e.args
        if e.limit then
            graphics.printf(
                e.text,
                a[1],
                a[2],
                e.limit,
                e.align,
                a[3],
                a[4],
                a[5],
                a[6],
                a[7],
                a[8],
                a[9]
            )
        else
            graphics.print(e.text, a[1], a[2], a[3], a[4], a[5], a[6], a[7], a[8], a[9])
        end
    end
    state.font = savedFont
    transform[1], transform[2], transform[3], transform[4], transform[5], transform[6] =
        s1, s2, s3, s4, s5, s6
end

return Text
