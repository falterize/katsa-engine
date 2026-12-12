-- Content scaling of a window, after Godot's stretch settings (Window.content_scale_*): the game
-- is laid out and drawn in its own size (the base size, say 256x320) and shown in a window of any
-- size. This module is the geometry only (no GL, no SDL), so it can be tested alone.
--
--   mode       'Disabled'    no stretching; `factor` makes one unit factor x factor pixels
--              'CanvasItems' the base size is stretched over the window and drawn at the window's
--                            own resolution (sharp text and 2D; pixels are not 1:1 with the art)
--              'Viewport'    the game is drawn in the base size and that picture is scaled to the
--                            window (pixel art keeps its pixels)
--   aspect     'Ignore'      fill the window, the picture may be distorted
--              'Keep'        keep the base size, black bars where the shapes differ
--              'KeepWidth'   keep the width; a taller window shows more below, a wider one has bars
--              'KeepHeight'  keep the height; a wider window shows more at the sides
--              'Expand'      keep neither: the area grows where the window is larger
--   scaleMode  'Fractional'  any scale   |   'Integer' the scale is rounded down (never below 1
--                            unless the window is smaller than the base size)
--   factor     zooms the content: the game sees a size divided by it (default 1)
--   filter     'Nearest' | 'Linear' for the picture scaled into the window ('Viewport' mode)
--   displayScale  true: the display's UI scale (Windows DPI scaling) still applies to the game's
--              layout, as in a window without content scaling; false (default): the game's units
--              are its own and the display scale is ignored (a 256x320 pixel game)
--   layoutScale    multiplies the scale of the game's UI layout (default 1): the UI is laid out in
--              size / layoutScale units, so a pixelated picture of a full-size layout uses
--              1 / pixelation
local ContentScale = {}

local MODES = { Disabled = true, CanvasItems = true, Viewport = true }
local ASPECTS = { Ignore = true, Keep = true, KeepWidth = true, KeepHeight = true, Expand = true }
local SCALE_MODES = { Fractional = true, Integer = true }
local FILTERS = { Nearest = true, Linear = true }

ContentScale.MODES = { 'Disabled', 'CanvasItems', 'Viewport' }
ContentScale.ASPECTS = { 'Ignore', 'Keep', 'KeepWidth', 'KeepHeight', 'Expand' }
ContentScale.SCALE_MODES = { 'Fractional', 'Integer' }
ContentScale.FILTERS = { 'Nearest', 'Linear' }

-- A complete, validated copy of `options` over `previous` (or the defaults).
function ContentScale.normalize(options, previous)
    local out = {
        width = 0,
        height = 0,
        mode = 'Disabled',
        aspect = 'Keep',
        scaleMode = 'Fractional',
        factor = 1,
        filter = 'Nearest',
        displayScale = false,
        layoutScale = 1,
    }
    for key, value in pairs(previous or {}) do
        out[key] = value
    end
    for key, value in pairs(options or {}) do
        if out[key] == nil then
            error('Unknown content scale option: ' .. tostring(key), 3)
        end
        out[key] = value
    end
    assert(MODES[out.mode], 'Content scale mode must be Disabled, CanvasItems or Viewport')
    assert(
        ASPECTS[out.aspect],
        'Content scale aspect must be Ignore, Keep, KeepWidth, KeepHeight or Expand'
    )
    assert(SCALE_MODES[out.scaleMode], 'Content scale scaleMode must be Fractional or Integer')
    assert(FILTERS[out.filter], 'Content scale filter must be Nearest or Linear')
    out.width, out.height =
        math.max(0, math.floor(out.width + 0.5)), math.max(0, math.floor(out.height + 0.5))
    out.factor = math.max(0.1, tonumber(out.factor) or 1)
    out.layoutScale = math.max(0.01, tonumber(out.layoutScale) or 1)
    return out
end

-- Whether the settings need a content canvas at all.
function ContentScale.isActive(config)
    if config.mode == 'Disabled' then
        return config.factor ~= 1
    end
    return config.width > 0 and config.height > 0
end

local function floorScale(scale, config)
    if config.scaleMode == 'Integer' and scale >= 1 then
        return math.floor(scale + 1e-9)
    end
    return scale
end

-- The layout for a window drawable area of `drawW` x `drawH` pixels whose size in window units is
-- `rawW` x `rawH` (their ratio is the display scale). Returns nil when nothing is scaled, else:
--   lw, lh        the size the game sees (what katsa.graphics.getDimensions reports)
--   pw, ph, d     the content canvas: pixels and pixels per game unit
--   rx, ry, rw, rh  where the picture goes in the drawable area, in pixels
--   sx, sy        drawable pixels per game unit (the pointer is mapped with them)
function ContentScale.layout(config, rawW, rawH, drawW, drawH)
    if not ContentScale.isActive(config) then
        return nil
    end
    local factor = config.factor
    local lw, lh, d, sx, sy
    if config.mode == 'Disabled' then
        -- One unit is `factor` window units.
        local k = drawW / math.max(1, rawW)
        d = factor * k
        lw, lh = rawW / factor, rawH / factor
        local pw, ph = math.max(1, math.floor(lw * d + 0.5)), math.max(1, math.floor(lh * d + 0.5))
        return {
            lw = pw / d,
            lh = ph / d,
            pw = pw,
            ph = ph,
            d = d,
            rx = 0,
            ry = 0,
            rw = drawW,
            rh = drawH,
            sx = d,
            sy = d,
            filter = config.filter:lower(), -- the GL sampler name

            displayScale = config.displayScale,
            layoutScale = config.layoutScale,
        }
    end
    local bw, bh = config.width, config.height
    local ax, ay = drawW / bw, drawH / bh
    local aspect = config.aspect
    local viewport = config.mode == 'Viewport'
    if aspect == 'Ignore' then
        sx, sy = floorScale(ax, config), floorScale(ay, config)
        lw, lh = bw, bh
    else
        local s
        if aspect == 'KeepWidth' then
            s = ax
        elseif aspect == 'KeepHeight' then
            s = ay
        else
            s = math.min(ax, ay)
        end
        s = floorScale(s, config)
        sx, sy = s, s
        if aspect == 'Keep' then
            lw, lh = bw, bh
        elseif aspect == 'KeepWidth' then
            lw, lh = bw, math.max(1, math.floor(drawH / s + 1e-9))
        elseif aspect == 'KeepHeight' then
            lw, lh = math.max(1, math.floor(drawW / s + 1e-9)), bh
        else
            lw, lh =
                math.max(1, math.floor(drawW / s + 1e-9)), math.max(1, math.floor(drawH / s + 1e-9))
        end
    end
    -- The picture's size on screen; it never exceeds the window unless the window is smaller than
    -- the content and the scale was clamped by a 'Keep' aspect (then it is already fitted).
    local rw, rh = lw * sx, lh * sy
    local pw, ph
    if viewport then
        d = 1
        pw, ph = lw, lh
    else
        -- Drawn at the window's resolution: one canvas pixel is one screen pixel.
        d = math.max(sx, sy)
        pw, ph = math.max(1, math.floor(lw * d + 0.5)), math.max(1, math.floor(lh * d + 0.5))
        if sx == sy then
            rw, rh = pw, ph
            lw, lh = pw / d, ph / d
        end
    end
    -- The factor zooms: the game sees less, the picture stays where it is.
    if factor ~= 1 then
        if viewport then
            lw, lh =
                math.max(1, math.floor(lw / factor + 0.5)),
                math.max(1, math.floor(lh / factor + 0.5))
            pw, ph = lw, lh
            sx, sy = rw / lw, rh / lh
        else
            lw, lh = lw / factor, lh / factor
            d = d * factor
            pw, ph = math.max(1, math.floor(lw * d + 0.5)), math.max(1, math.floor(lh * d + 0.5))
            sx, sy = rw / lw, rh / lh
        end
    end
    local rx, ry = math.floor((drawW - rw) / 2 + 0.5), math.floor((drawH - rh) / 2 + 0.5)
    return {
        lw = lw,
        lh = lh,
        pw = pw,
        ph = ph,
        d = d,
        rx = rx,
        ry = ry,
        rw = rw,
        rh = rh,
        sx = rw / lw,
        sy = rh / lh,
        filter = config.filter:lower(), -- the GL sampler name

        displayScale = config.displayScale,
        layoutScale = config.layoutScale,
    }
end

-- A window point (in window units, the pointer's own) to game units; the inverse of drawing.
function ContentScale.toContent(layout, k, x, y)
    return (x * k - layout.rx) / layout.sx, (y * k - layout.ry) / layout.sy
end

-- A window distance to game units (pointer motion).
function ContentScale.deltaToContent(layout, k, dx, dy)
    return dx * k / layout.sx, dy * k / layout.sy
end

return ContentScale
