-- Content scaling as a component: the properties (contentAspect, contentScaleMode, contentFactor)
-- and the fitting of a base size into an area, shared by every node that shows content of a size
-- of its own (ViewportFrame; the Window node adds its own base size and mode). The geometry is the
-- one the windows use (katsa/platform/contentScale.lua).
local Geometry = require('source.katsa.platform.contentScale')
local ipairs = require('source.engine.math.array').ipairs
local pairs = require('source.engine.math.array').pairs

local Component = {}

local PROPERTIES = {
    { 'contentAspect', type = 'string', default = 'Keep', options = Geometry.ASPECTS },
    { 'contentScaleMode', type = 'string', default = 'Fractional', options = Geometry.SCALE_MODES },
    { 'contentFactor', type = 'number', default = 1, min = 0.1, max = 16 },
}

-- Fresh property entries (nodes/core/properties.lua); `overrides[name]` replaces fields (a
-- default, visibleWhen).
function Component.properties(overrides)
    local out = {}
    for index, entry in ipairs(PROPERTIES) do
        local copy = {}
        for field, value in pairs(entry) do
            copy[field] = value
        end
        for field, value in pairs(overrides and overrides[entry[1]] or {}) do
            copy[field] = value
        end
        out[index] = copy
    end
    return out
end

-- Gives a node the default of each property it does not have yet (nodes of a class without
-- descriptor defaults call this from `initialize`).
function Component.initialize(node, overrides)
    for _, entry in ipairs(Component.properties(overrides)) do
        if node[entry[1]] == nil then
            node[entry[1]] = entry.default
        end
    end
end

-- The layout of a `width` x `height` base size in an area of `areaWidth` x `areaHeight`, from the
-- node's contentAspect, contentScaleMode and contentFactor (see Geometry.layout: the size the
-- content is drawn at is lw x lh, the picture goes in rx, ry, rw, rh).
function Component.fit(node, width, height, areaWidth, areaHeight)
    local config = Geometry.normalize({
        width = math.floor(width),
        height = math.floor(height),
        mode = 'Viewport',
        aspect = node.contentAspect,
        scaleMode = node.contentScaleMode,
        factor = node.contentFactor,
    })
    return Geometry.layout(config, areaWidth, areaHeight, areaWidth, areaHeight)
end

return Component
