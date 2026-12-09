-- Content scaling of a window: the layout size, the mapping between window and content points.
local ContentScale = require('source.katsa.platform.contentScale')

local Platform = {}

local function contentEntry(self, create)
    local entries = self.contents
    if not entries then
        if not create then
            return nil
        end
        entries = {}
        self.contents = entries
    elseif not create and next(entries) == nil then
        return nil -- no window has scaled content: no cdata is made for the lookup
    end
    local key = self:getWindowKey()
    local entry = entries[key]
    if not entry and create then
        entry = { key = key }
        entries[key] = entry
    end
    return entry
end

function Platform:setContentScale(options)
    local entry = contentEntry(self, true)
    entry.config = ContentScale.normalize(options, entry.config)
    entry.stamp, entry.layout = nil, nil
    entry.revision = (entry.revision or 0) + 1
    return entry.config
end

function Platform:getContentScale()
    local entry = contentEntry(self, false)
    return ContentScale.normalize(nil, entry and entry.config)
end

function Platform:forgetContentScale()
    local entry = contentEntry(self, false)
    if entry then
        self.contents[entry.key] = nil
    end
end

-- The layout of the aimed window, nil when its content is not scaled. `revision` changes with the
-- settings, so the graphics layer knows when to rebuild its canvas.
function Platform:getContentLayout()
    local entry = contentEntry(self, false)
    if not entry or not entry.config or not ContentScale.isActive(entry.config) then
        return nil
    end
    local mw, mh = self:getMode()
    local stamp = self.rawSize
    if entry.layout and stamp and entry.stamp == stamp then
        return entry.layout
    end
    local dw, dh = self:getDrawableSize()
    local layout = ContentScale.layout(entry.config, mw, mh, dw, dh)
    layout.k = dw / math.max(1, mw)
    layout.revision = entry.revision
    entry.layout, entry.stamp = layout, self.rawSize
    return layout
end

-- The size the game sees: the content size when the content is scaled, else the window size.
function Platform:getContentSize()
    local layout = self:getContentLayout()
    if layout then
        return layout.lw, layout.lh
    end
    local w, h = self:getMode()
    return w, h
end

-- A pointer position in window units to game units (unchanged when the content is not scaled).
function Platform:toContent(x, y)
    local layout = self:getContentLayout()
    if layout then
        return ContentScale.toContent(layout, layout.k, x, y)
    end
    return x, y
end

function Platform:deltaToContent(dx, dy)
    local layout = self:getContentLayout()
    if layout then
        return ContentScale.deltaToContent(layout, layout.k, dx, dy)
    end
    return dx, dy
end

-- A position in game units back to window units (warping the pointer).
function Platform:fromContent(x, y)
    local layout = self:getContentLayout()
    if layout then
        return (x * layout.sx + layout.rx) / layout.k, (y * layout.sy + layout.ry) / layout.k
    end
    return x, y
end

return Platform
