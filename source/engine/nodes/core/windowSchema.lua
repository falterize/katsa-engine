-- The properties of the Window node: defaults, hints and which rows show for which window.
local pairs = require('../../math.array').pairs
local ContentScale = require('../../components.media.contentScale')

-- Views of existing windows hide what only a window made by this node can do.
local function owned(node)
    return not rawget(node, '_view')
end

local function notMain(node)
    return not rawget(node, '_main')
end

local schema = {
    open = {
        default = true,
        hint = 'The window exists while this is on; turn it off to close it. Closing the window '
            .. 'with its title bar turns it off.',
        visibleWhen = notMain,
    },
    enabled = {
        default = true,
        hint = 'Off freezes the window: its scene is not updated or drawn and gets no input, the '
            .. 'window keeps its last frame. Use visible to hide it.',
        visibleWhen = notMain,
    },
    title = { default = 'Window', hint = 'Text in the title bar and the taskbar.' },
    width = {
        default = 640,
        min = 1,
        hint = 'Client width in window units. Follows the window when the player resizes it.',
    },
    height = { default = 480, min = 1, hint = 'Client height in window units.' },
    centered = {
        default = true,
        hint = 'Place the window in the middle of its display; off uses x and y.',
    },
    x = {
        default = 0,
        hint = 'Left edge in desktop pixels.',
        visibleWhen = { key = 'centered', equals = false },
    },
    y = {
        default = 0,
        hint = 'Top edge in desktop pixels.',
        visibleWhen = { key = 'centered', equals = false },
    },
    display = { default = 1, min = 1, hint = 'Display the window opens on (1 = first).' },
    resizable = { default = true, hint = 'The player can drag the edges.' },
    borderless = { default = false, hint = 'Hide the title bar and the frame.' },
    alwaysOnTop = { default = false, hint = 'Keep the window above the others.' },
    fullscreen = { default = false, hint = 'Desktop fullscreen for this window.' },
    opacity = { default = 1, min = 0, max = 1, hint = 'Whole-window opacity.' },
    minWidth = {
        default = 0,
        min = 0,
        hint = 'Smallest width the player can resize to (0 = none).',
    },
    minHeight = {
        default = 0,
        min = 0,
        hint = 'Smallest height the player can resize to (0 = none).',
    },
    parentWindow = {
        default = nil,
        kind = 'node',
        nodeClass = 'Window',
        visibleWhen = notMain,
        hint = 'Window that owns this one: it stays above it and closes with it. Empty = the main window.',
    },
    modal = {
        default = false,
        hint = 'While open, blocks the input of the parent window.',
        visibleWhen = notMain,
    },
    quitOnClose = {
        default = false,
        hint = 'Closing this window ends the program (on by default for the main window; with it off, closing the main window only hides it).',
    },
    windowId = {
        default = '',
        hint = 'Id for katsa.window.get(id) and messages. Empty = the node name.',
    },
    scene = {
        default = '',
        hint = 'Scene id, folder or package to run in the window. Empty = the node draws it (draw signal).',
        visibleWhen = owned,
    },
    uiScale = {
        default = 1,
        min = 0.25,
        max = 8,
        hint = 'Extra scale of the UI inside this window, on top of the display scale '
            .. '(which each window takes from the display it is on).',
        visibleWhen = owned,
    },
    contentWidth = {
        default = 0,
        min = 0,
        hint = 'Base width of the game in its own units (0 = none): the game is laid out and drawn at '
            .. 'this size and scaled into the window, like Godot content_scale_size.',
    },
    contentHeight = { default = 0, min = 0, hint = 'Base height of the game (see contentWidth).' },
    contentMode = {
        default = 'disabled',
        options = { 'disabled', 'canvasItems', 'viewport' },
        hint = 'disabled: no stretching; canvasItems: the base size is stretched and drawn at the '
            .. 'window resolution (sharp); viewport: the game is drawn at the base size and that '
            .. 'picture is scaled (pixel art).',
    },
    contentFilter = {
        default = 'nearest',
        options = { 'nearest', 'linear' },
        hint = 'How the picture is scaled into the window (viewport mode).',
        visibleWhen = { key = 'contentMode', equals = 'viewport' },
    },
    contentLayoutScale = {
        default = 1,
        min = 0.01,
        max = 16,
        hint = 'Multiplies the scale of the UI layout inside the content: the UI is laid out in '
            .. 'size / this units. Use 1 / pixelation to keep a full-size layout in a coarse '
            .. 'picture. Not the same as uiScale, which makes the window UI larger on screen.',
        visibleWhen = { key = 'contentMode', oneOf = { 'canvasItems', 'viewport' } },
    },
    contentDisplayScale = {
        default = false,
        hint = 'Keep the display scale (Windows display scaling) for the layout of the content, as '
            .. 'an ordinary window does; off makes the units of the content its own.',
        visibleWhen = { key = 'contentMode', oneOf = { 'canvasItems', 'viewport' } },
    },
    fps = {
        default = 60,
        min = 1,
        max = 1000,
        hint = 'Most frames per second this window draws (it has no vertical sync of its own).',
        visibleWhen = owned,
    },
    console = {
        default = false,
        hint = 'Open a system console for this window (see console = true in conf.lua).',
        visibleWhen = owned,
    },
    clearColor = {
        default = { 0.03, 0.04, 0.06, 1 },
        hint = 'Background of a scene-less window, r g b a in 0..1.',
        visibleWhen = owned,
    },
}

local STRETCHED = { key = 'contentMode', oneOf = { 'canvasItems', 'viewport' } }
for key, descriptor in
    pairs(ContentScale.descriptors({
        contentAspect = { visibleWhen = STRETCHED },
        contentScaleMode = { visibleWhen = STRETCHED },
        contentFactor = {
            hint = 'Zooms the content: the game sees a size divided by it (disabled mode: one unit is '
                .. 'this many pixels).',
        },
    }))
do
    schema[key] = descriptor
end

local computed = {
    focused = {
        get = function(self)
            local window = rawget(self, '_window')
            return window ~= nil and window:isOpen() and window:isFocused()
        end,
    },
}
schema.focused = { readOnly = true, get = computed.focused.get }

return { propertySchema = schema, computed = computed }
