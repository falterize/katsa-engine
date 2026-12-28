-- Fonts (stb_truetype through katsa_native), glyph atlases, measuring, wrapping and Text objects.
local ffi = require('ffi')
local Core = require('source.katsa.graphics.gl.core')
local Texture = require('source.katsa.graphics.objects.texture')
local ImageModule = require('source.katsa.image')
local nativeLib = require('source.katsa.core.native.nativeLib')
local RuntimeAsset = require('source.katsa.core.files.runtimeAsset')

local Font = {}
local Methods = {}
Methods.__index = Methods

local ATLAS = 512
local defaultData

local function defaultFontData()
    if not defaultData then
        local FS = require('source.katsa.core.files.filesystem')
        local relative = 'assets/fonts/engine/DejaVuSans.ttf'
        defaultData = RuntimeAsset.read(relative)
        defaultData = defaultData or (FS.getInfo(relative, 'file') and FS.read(relative))
        assert(defaultData, 'The default font is missing from the katsa runtime')
    end
    return defaultData
end

-- UTF-8 decoding ------------------------------------------------------------------------------

local function decode(text)
    local list, n, i, length = {}, 0, 1, #text
    while i <= length do
        local c = text:byte(i)
        local cp, size
        if c < 0x80 then
            cp, size = c, 1
        elseif c >= 0xF0 then
            local b1 = text:byte(i + 1) or 128
            local b2 = text:byte(i + 2) or 128
            local b3 = text:byte(i + 3) or 128
            cp = (c % 8) * 262144 + (b1 % 64) * 4096 + (b2 % 64) * 64 + (b3 % 64)
            size = 4
        elseif c >= 0xE0 then
            local b1, b2 = text:byte(i + 1) or 128, text:byte(i + 2) or 128
            cp = (c % 16) * 4096 + (b1 % 64) * 64 + (b2 % 64)
            size = 3
        elseif c >= 0xC0 then
            cp, size = ((c % 32) * 64) + ((text:byte(i + 1) or 128) % 64), 2
        else
            cp, size = 0xFFFD, 1
        end
        n = n + 1
        list[n] = cp
        i = i + size
    end
    return list
end
Font.decode = decode

local function encode(cp)
    return utf8 and utf8.char(cp) or (cp < 128 and string.char(cp) or '?')
end

-- Construction --------------------------------------------------------------------------------

local function build(data, size, hinting, dpiscale)
    local face, message = nativeLib.fontLoad(data)
    if not face then
        error(message, 3)
    end
    size = size or 12
    assert(size > 0, 'Invalid font size: ' .. tostring(size))
    dpiscale = dpiscale or Texture.windowDPIScale()
    local pixelSize = size * dpiscale
    local scale = nativeLib.fontScale(face, pixelSize)
    local ascent, descent, gap = nativeLib.fontVMetrics(face)
    local self = setmetatable({
        _face = face,
        _data = data,
        _size = size,
        _dpi = dpiscale,
        _pixelSize = pixelSize,
        _scale = scale,
        _ascent = math.ceil(ascent * scale - 0.001),
        _descent = math.floor(descent * scale + 0.001),
        _height = math.floor((ascent - descent + gap) * scale + 0.5),
        _lineHeight = 1,
        _glyphs = {},
        _atlases = {},
        _filter = { 'linear', 'linear', 1 },
        _kernCache = {},
    }, Methods)
    local res = { fontLifetime = true, counter = 'fonts', bytes = 0 }
    Core.track(self, res)
    Texture.counters.fonts = Texture.counters.fonts + 1
    return self
end

function Font.new(a, b, c, d)
    if type(a) == 'number' or a == nil then
        return build(defaultFontData(), a, b, c)
    end
    local data
    if type(a) == 'string' and not a:find('\0', 1, true) and #a < 1024 then
        data = assert(require('source.katsa.core.files.filesystem').read(a))
    else
        data = a:getString()
    end
    return build(data, b, c, d)
end

-- Atlas ---------------------------------------------------------------------------------------

local function newAtlas(self)
    local blank = ImageModule.newImageData(ATLAS, ATLAS, 'rgba8')
    local texture = Texture.newImage(blank)
    texture:setFilter(self._filter[1], self._filter[2])
    local atlas = { texture = texture, x = 1, y = 1, rowHeight = 0 }
    self._atlases[#self._atlases + 1] = atlas
    return atlas
end

local function allocate(self, w, h)
    local atlas = self._atlases[#self._atlases] or newAtlas(self)
    if atlas.x + w + 1 > ATLAS then
        atlas.x, atlas.y, atlas.rowHeight = 1, atlas.y + atlas.rowHeight + 1, 0
    end
    if atlas.y + h + 1 > ATLAS then
        atlas = newAtlas(self)
    end
    local x, y = atlas.x, atlas.y
    atlas.x = atlas.x + w + 1
    atlas.rowHeight = math.max(atlas.rowHeight, h)
    return atlas, x, y
end

local rgbaScratch
local function glyph(self, cp)
    local cached = self._glyphs[cp]
    if cached then
        return cached
    end
    local pixels, w, h, xoff, yoff = nativeLib.fontBitmap(self._face, cp, self._scale)
    local advance = nativeLib.fontHMetrics(self._face, cp)
    local record = {
        advance = math.floor(advance * self._scale + 0.5),
        w = 0,
        h = 0,
        xoff = 0,
        yoff = 0,
    }
    if not nativeLib.fontHasGlyph(self._face, cp) and cp ~= 32 then
        if cp ~= 0xFFFD and nativeLib.fontHasGlyph(self._face, 0xFFFD) then
            local fallback = glyph(self, 0xFFFD)
            self._glyphs[cp] = fallback
            return fallback
        end
    end
    if pixels then
        local atlas, x, y = allocate(self, w, h)
        local rgba = ffi.new('uint8_t[?]', w * h * 4)
        for i = 0, w * h - 1 do
            rgba[i * 4] = 255
            rgba[i * 4 + 1] = 255
            rgba[i * 4 + 2] = 255
            rgba[i * 4 + 3] = pixels[i]
        end
        local gl, E = Core.gl, Core.enum
        Core.bindForEdit(atlas.texture._res.texture)
        gl.glPixelStorei(E.UNPACK_ALIGNMENT, 1)
        gl.glTexSubImage2D(E.TEXTURE_2D, 0, x, y, w, h, E.RGBA, E.UNSIGNED_BYTE, rgba)
        record.atlas = atlas.texture
        record.w, record.h, record.xoff, record.yoff = w, h, xoff, yoff
        record.u0, record.v0 = x / ATLAS, y / ATLAS
        record.u1, record.v1 = (x + w) / ATLAS, (y + h) / ATLAS
    end
    self._glyphs[cp] = record
    return record
end

local function kerning(self, a, b)
    local key = a * 1114112 + b
    local value = self._kernCache[key]
    if value == nil then
        value = math.floor(nativeLib.fontKern(self._face, a, b) * self._scale + 0.5)
        self._kernCache[key] = value
    end
    return value
end

-- Measuring -----------------------------------------------------------------------------------

local function lineWidth(self, cps)
    local width, previous = 0, nil
    for i = 1, #cps do
        local cp = cps[i]
        if previous then
            width = width + kerning(self, previous, cp)
        end
        width = width + glyph(self, cp).advance
        previous = cp
    end
    return width
end

local plain = require('./fontPlain')
Font.plain = plain

-- Text measuring and layout repeat every frame for the same strings (labels, panels, lists), and a
-- phone spends 80 us per line on it in Lua. The results depend only on the font and the string, so
-- they are memoized per font; a cache that grows past CACHE_LIMIT entries is dropped and refilled
-- by the next frames (cheaper than tracking use).
local CACHE_LIMIT = 4096

local function remember(self, name, key, value)
    -- The entry count lives beside the cache: a string key such as 'count' must stay a plain entry.
    local counter = name .. 'Count'
    local cache = self[name]
    if not cache or self[counter] >= CACHE_LIMIT then
        cache = {}
        self[name], self[counter] = cache, 0
    end
    cache[key] = value
    self[counter] = self[counter] + 1
    return value
end

function Methods:getWidth(text)
    local key = plain(text)
    local cache = self._widthCache
    local cached = cache and cache[key]
    if cached then
        return cached
    end
    local widest = 0
    for line in (key .. '\n'):gmatch('(.-)\n') do
        widest = math.max(widest, lineWidth(self, decode(line)))
    end
    return remember(self, '_widthCache', key, widest / self._dpi)
end

function Methods:getHeight()
    return self._height / self._dpi
end

function Methods:getAscent()
    return self._ascent / self._dpi
end

function Methods:getDescent()
    return self._descent / self._dpi
end

function Methods:getBaseline()
    return self._ascent / self._dpi
end

function Methods:getLineHeight()
    return self._lineHeight
end

function Methods:setLineHeight(value)
    self._lineHeight = value
end

function Methods:getDPIScale()
    return self._dpi
end

function Methods:getFilter()
    return self._filter[1], self._filter[2], self._filter[3]
end

function Methods:setFilter(min, mag, anisotropy)
    self._filter = { min, mag or min, anisotropy or 1 }
    for _, atlas in ipairs(self._atlases) do
        atlas.texture:setFilter(min, mag or min, anisotropy)
    end
end

function Methods:hasGlyphs(...)
    for _, item in ipairs({ ... }) do
        for _, cp in ipairs(type(item) == 'number' and { item } or decode(item)) do
            if cp ~= 10 and not nativeLib.fontHasGlyph(self._face, cp) then
                return false
            end
        end
    end
    return true
end

function Methods:getKerning(a, b)
    a = type(a) == 'string' and decode(a)[1] or a
    b = type(b) == 'string' and decode(b)[1] or b
    return kerning(self, a, b) / self._dpi
end

-- Fallback fonts are not supported.
-- Setting one is reported once instead of being ignored silently.
local warnedFallbacks = false

function Methods:setFallbacks(...)
    if select('#', ...) > 0 and not warnedFallbacks then
        warnedFallbacks = true
        katsa.log.warn('Font fallbacks are not supported and are ignored', 'Graphics', false)
    end
end

-- Splits `text` into lines no wider than `limit` (logical units).
function Methods:getWrap(text, limit)
    local key = plain(text)
    local cache = self._wrapCache
    local byLimit = cache and cache[key]
    local hit = byLimit and byLimit[limit]
    if hit then
        return hit[1], hit[2]
    end
    local width, lines = self:_wrap(key, limit)
    byLimit = cache and cache[key]
    if not byLimit then
        byLimit = {}
        remember(self, '_wrapCache', key, byLimit)
    end
    byLimit[limit] = { width, lines }
    return width, lines
end

function Methods:_wrap(text, limit)
    local pixelLimit = limit * self._dpi
    local lines, widest = {}, 0
    local function push(cps)
        local width = lineWidth(self, cps)
        widest = math.max(widest, width)
        local parts = {}
        for i = 1, #cps do
            parts[i] = encode(cps[i])
        end
        lines[#lines + 1] = table.concat(parts)
    end
    for paragraph in (plain(text) .. '\n'):gmatch('(.-)\n') do
        local cps = decode(paragraph)
        local current, count = {}, 0
        local i, n = 1, #cps
        while i <= n do
            -- gather spaces then a word
            local spaces, word = {}, {}
            while i <= n and cps[i] == 32 do
                spaces[#spaces + 1] = cps[i]
                i = i + 1
            end
            while i <= n and cps[i] ~= 32 do
                word[#word + 1] = cps[i]
                i = i + 1
            end
            local candidate = {}
            for _, cp in ipairs(current) do
                candidate[#candidate + 1] = cp
            end
            for _, cp in ipairs(spaces) do
                candidate[#candidate + 1] = cp
            end
            for _, cp in ipairs(word) do
                candidate[#candidate + 1] = cp
            end
            if lineWidth(self, candidate) <= pixelLimit or (#current == 0 and #word == 0) then
                current = candidate
            elseif #current > 0 then
                push(current)
                current = {}
                -- retry the word alone on a fresh line
                if lineWidth(self, word) <= pixelLimit then
                    current = word
                else
                    for _, cp in ipairs(word) do
                        local try = { unpack(current) }
                        try[#try + 1] = cp
                        if lineWidth(self, try) > pixelLimit and #current > 0 then
                            push(current)
                            current = { cp }
                        else
                            current = try
                        end
                    end
                end
            else
                -- a single word wider than the limit: break between characters
                for _, cp in ipairs(candidate) do
                    local try = { unpack(current) }
                    try[#try + 1] = cp
                    if lineWidth(self, try) > pixelLimit and #current > 0 then
                        push(current)
                        current = { cp }
                    else
                        current = try
                    end
                end
            end
        end
        push(current)
    end
    return widest / self._dpi, lines
end

-- Emits glyph quads. `emit(texture, x, y, w, h, u0, v0, u1, v1)` receives pixel-space offsets.
function Methods:_layout(cps, emit)
    local x, previous = 0, nil
    local baseline = self._ascent
    for i = 1, #cps do
        local cp = cps[i]
        if previous then
            x = x + kerning(self, previous, cp)
        end
        local g = glyph(self, cp)
        if g.atlas then
            emit(g.atlas, x + g.xoff, baseline + g.yoff, g.w, g.h, g.u0, g.v0, g.u1, g.v1)
        end
        x = x + g.advance
        previous = cp
    end
    return x
end

-- Lays one line out into its quad list. Kept apart from `_lineQuads`: a function that defines a
-- closure cannot be compiled by LuaJIT on any of its return paths (bytecode UCLO), and the cached
-- lookup runs for every text drawn in every frame.
local function buildLineQuads(font, line)
    local quads, count = { count = 0 }, 0
    font:_layout(decode(line), function(texture, x, y, w, h, u0, v0, u1, v1)
        local at = count * 9
        quads[at + 1], quads[at + 2], quads[at + 3], quads[at + 4], quads[at + 5] =
            texture, x, y, w, h
        quads[at + 6], quads[at + 7], quads[at + 8], quads[at + 9] = u0, v0, u1, v1
        count = count + 1
    end)
    quads.count = count
    return remember(font, '_lineCache', line, quads), count
end

-- The glyph quads of one line as a flat array (9 numbers per glyph: texture, x, y, w, h, u0, v0,
-- u1, v1; pixel offsets from the line origin) and the glyph count. Glyph records are final once
-- made (fixed atlas cells), so the list stays valid for the life of the font.
function Methods:_lineQuads(line)
    local cache = self._lineCache
    local cached = cache and cache[line]
    if cached then
        return cached, cached.count
    end
    return buildLineQuads(self, line)
end

function Methods:release()
    return true
end

function Methods:type()
    return 'Font'
end

function Methods:typeOf(name)
    return name == 'Font' or name == 'Object'
end

Font.newText = require('./fontText').new

return Font
