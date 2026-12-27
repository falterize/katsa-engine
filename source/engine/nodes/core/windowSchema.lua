-- The properties of the Window node (nodes/core/properties.lua): types, defaults, limits and which
-- rows show for which window.
local ipairs = require('../../math.array').ipairs
local ContentScale = require('../../components.media.contentScale')

-- Views of existing windows hide what only a window made by this node can do.
local function owned(node)
    return not rawget(node, '_view')
end

local function notMain(node)
    return not rawget(node, '_main')
end

local properties = {
    { 'open', type = 'boolean', default = true, visibleWhen = notMain },
    { 'enabled', type = 'boolean', default = true, visibleWhen = notMain },
    { 'title', type = 'string', default = 'Window' },
    { 'width', type = 'number', default = 640, min = 1 },
    { 'height', type = 'number', default = 480, min = 1 },
    { 'centered', type = 'boolean', default = true },
    { 'x', type = 'number', default = 0, visibleWhen = { key = 'centered', equals = false } },
    { 'y', type = 'number', default = 0, visibleWhen = { key = 'centered', equals = false } },
    { 'display', type = 'number', default = 1, min = 1 },
    { 'resizable', type = 'boolean', default = true },
    { 'borderless', type = 'boolean', default = false },
    { 'alwaysOnTop', type = 'boolean', default = false },
    { 'fullscreen', type = 'boolean', default = false },
    { 'opacity', type = 'number', default = 1, min = 0, max = 1 },
    { 'minWidth', type = 'number', default = 0, min = 0 },
    { 'minHeight', type = 'number', default = 0, min = 0 },
    { 'parentWindow', type = 'node', kind = 'node', nodeClass = 'Window', visibleWhen = notMain },
    { 'modal', type = 'boolean', default = false, visibleWhen = notMain },
    { 'quitOnClose', type = 'boolean', default = false },
    { 'windowId', type = 'string', default = '' },
    { 'scene', type = 'string', default = '', visibleWhen = owned },
    { 'uiScale', type = 'number', default = 1, min = 0.25, max = 8, visibleWhen = owned },
    { 'contentWidth', type = 'number', default = 0, min = 0 },
    { 'contentHeight', type = 'number', default = 0, min = 0 },
    {
        'contentMode',
        type = 'string',
        default = 'Disabled',
        options = { 'Disabled', 'CanvasItems', 'Viewport' },
    },
    {
        'contentFilter',
        type = 'string',
        default = 'Nearest',
        options = { 'Nearest', 'Linear' },
        visibleWhen = { key = 'contentMode', equals = 'Viewport' },
    },
    {
        'contentLayoutScale',
        type = 'number',
        default = 1,
        min = 0.01,
        max = 16,
        visibleWhen = { key = 'contentMode', oneOf = { 'CanvasItems', 'Viewport' } },
    },
    {
        'contentDisplayScale',
        type = 'boolean',
        default = false,
        visibleWhen = { key = 'contentMode', oneOf = { 'CanvasItems', 'Viewport' } },
    },
    { 'fps', type = 'number', default = 60, min = 1, max = 1000, visibleWhen = owned },
    { 'console', type = 'boolean', default = false, visibleWhen = owned },
    { 'clearColor', type = 'table', default = { 0.03, 0.04, 0.06, 1 }, visibleWhen = owned },
}

local STRETCHED = { key = 'contentMode', oneOf = { 'CanvasItems', 'Viewport' } }
for _, entry in
    ipairs(ContentScale.properties({
        contentAspect = { visibleWhen = STRETCHED },
        contentScaleMode = { visibleWhen = STRETCHED },
    }))
do
    properties[#properties + 1] = entry
end

local computed = {
    focused = {
        get = function(self)
            local window = rawget(self, '_window')
            return window ~= nil and window:isOpen() and window:isFocused()
        end,
    },
}
properties[#properties + 1] =
    { 'focused', type = 'boolean', readOnly = true, get = computed.focused.get }

return { properties = properties, computed = computed }
