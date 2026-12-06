-- Content scaling as a component: the properties (contentAspect, contentScaleMode, contentFactor)
-- and the fitting of a base size into an area, shared by every node that shows content of a size
-- of its own (ViewportFrame; the Window node adds its own base size and mode). The geometry is the
-- one the windows use (katsa/platform/contentScale.lua).
local Geometry = require('source.katsa.platform.contentScale')

local Component = {}

local DESCRIPTORS = {
    contentAspect = {
        default = 'keep',
        options = Geometry.ASPECTS,
        hint = 'What happens when the shape of the area differs from the base size: ignore '
            .. 'distorts, keep adds bars, keepWidth/keepHeight keep one side and show more of the '
            .. 'other, expand grows both.',
    },
    contentScaleMode = {
        default = 'fractional',
        options = Geometry.SCALE_MODES,
        hint = 'integer rounds the scale down so every pixel is the same size.',
    },
    contentFactor = {
        default = 1,
        min = 0.1,
        max = 16,
        hint = 'Zooms the content: it sees a size divided by this value.',
    },
}

-- Fresh descriptors; `overrides[key]` replaces fields (a default, visibleWhen, a hint).
function Component.descriptors(overrides)
    local out = {}
    for key, descriptor in pairs(DESCRIPTORS) do
        local copy = {}
        for field, value in pairs(descriptor) do
            copy[field] = value
        end
        for field, value in pairs(overrides and overrides[key] or {}) do
            copy[field] = value
        end
        out[key] = copy
    end
    return out
end

-- Gives a node the default of each property it does not have yet (nodes of a class without
-- descriptor defaults call this from `initialize`).
function Component.initialize(node, overrides)
    for key, descriptor in pairs(Component.descriptors(overrides)) do
        if node[key] == nil then
            node[key] = descriptor.default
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
        mode = 'viewport',
        aspect = node.contentAspect,
        scaleMode = node.contentScaleMode,
        factor = node.contentFactor,
    })
    return Geometry.layout(config, areaWidth, areaHeight, areaWidth, areaHeight)
end

return Component
