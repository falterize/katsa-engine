-- Inspector descriptions of screen UI nodes.
-- Editor text only: the classes carry no hint of their own.
-- Shape: { ClassName = { property = 'text' } }; a subclass inherits its base class entries.
local Common = require('./common')

return {
    UINode = {
        anchorPoint = 'Point of the node, in 0..1 of its own size, that `position` refers to.',
        backgroundColor = 'Background colour.',
        backgroundTransparency = 'Background transparency, 0 opaque to 1 invisible.',
        layoutStatus = 'Read-only layout diagnostics.',
        position = 'Position in the parent space (Y up). For UI nodes see the UDim2 position of '
            .. 'the layout.',
        positionRelativeTo = 'Overrides the layout space of `position`.',
        relativeTo = 'Layout space the position and size are measured in.',
        size = 'Size of the node. UI nodes use a UDim2 (scale and pixels).',
        sizeRelativeTo = 'Overrides the layout space of `size`.',
        zIndex = 'Draw order among siblings; larger draws on top.',
        enabled = 'Suspend input and material time in this UI branch; modifiers stop applying. '
            .. 'BillboardUI retains its last canvas. Visible content remains displayed.',
    },
    UICorner = {
        radius = "Corner radius as {scale, offset}: scale is a share of the parent's shorter "
            .. 'side, offset is in pixels; clamped to half the shorter side.',
    },
    ImageRect = {
        fitMode = 'How the image is fitted to the node (for example stretch or tile).',
        imageColor = 'Tint multiplied with the image.',
        imageMode = 'How the image is interpreted: single image, atlas cell or XML sprite.',
        imageTransparency = 'Transparency of the image.',
        pixelate = 'Draw with nearest-neighbour sampling instead of smoothing.',
        image = Common.shared.optionalImage,
    },
    VideoFrame = {
        imageColor = 'Tint multiplied with the image.',
        imageTransparency = 'Transparency of the image.',
        pixelate = 'Draw with nearest-neighbour sampling instead of smoothing.',
        playbackSpeed = 'Playback speed multiplier, 1 is normal.',
        sound = 'Sound node played with the video.',
        source = 'Video file: Ogg Theora .ogv plays everywhere; MP4, MOV, MKV, WebM, AVI and '
            .. 'other formats need a video decoder plugin. Paths like image paths: '
            .. 'scene://clip.webm or shared://.',
        playing = 'Plays when true; turns false by itself when a non-looping video ends. '
            .. 'Playback also holds still while the node is not drawn.',
        looped = 'Start again from the first frame at the end.',
        volume = 'Sound volume, 0 to 1.',
        speed = 'Playback speed. Sound is muted off normal speed (1).',
        time = 'Playback position in seconds. Writing it seeks.',
        duration = 'Length of the video in seconds (0 until it is opened).',
        status = 'Loading, ready, playing, paused, finished, or the error message.',
        fitMode = 'Fit keeps the whole picture inside the node, Crop fills it and cuts the '
            .. 'overflow, Stretch ignores the aspect ratio.',
        maxResolution = 'Decode at most this many pixels of height (0 = native). Lowers the cost '
            .. 'of 4K files on weak devices.',
    },
    Label = {
        textParams = 'Values for the {name} placeholders of the translated textKey text.',
        align = 'Horizontal text alignment.',
        font = 'Font file (.ttf or .otf; the extension may be left out). Empty uses the engine '
            .. 'font, and so does a file that is missing.',
        fontSize = 'Font size in pixels.',
        maxTextSize = 'Largest size when `textScaled` is on.',
        minTextSize = 'Smallest size when `textScaled` is on.',
        padding = 'Space between the node edge and its content.',
        richText = 'Interpret markup in `text`.',
        text = 'Text shown.',
        textColor = 'Text colour.',
        textScaled = 'Scale the text to fit the node.',
        textTransparency = 'Text transparency, 0 opaque to 1 invisible.',
        verticalAlign = 'Vertical text alignment.',
        textKey = 'Localization key. When set, the text follows the current language '
            .. '(Localization.get():setLocale) and `text` is filled from the key.',
    },
    ScrollFrame = {
        bottomImage = 'Image drawn at the bottom end of the scroll bar.',
        contentPadding = 'Padding around the scroll content.',
        midImage = 'Image drawn along the middle of the scroll bar.',
        scrollBarImageColor3 = 'Colour of the scroll bars.',
        scrollBarImageTransparency = 'Transparency of the scroll bars.',
        scrollBarThickness = 'Thickness of the scroll bars in pixels.',
        scrollX = 'Horizontal scroll offset in pixels.',
        scrollY = 'Vertical scroll offset in pixels.',
        topImage = 'Image drawn at the top end of the scroll bar.',
        verticalScrollBarPosition = 'Side of the vertical scroll bar: Left or Right.',
        bounceSpeed = 'How quickly the stretch springs back after release (per second).',
        canvasSize = 'UDim2 canvas dimensions relative to the frame plus logical pixels. '
            .. 'AutomaticCanvasSize can extend the authored minimum.',
        dragWithMouse = 'Swipe-scroll with the mouse (hold and drag the content). Touch always '
            .. 'swipes; the mouse only does when this is on. The scrollbar thumb and wheel work '
            .. 'either way.',
        inertia = 'How far the content keeps gliding after a swipe. 0 stops dead, 1 glides for a '
            .. 'long time.',
        overscroll = 'Rubber-band stretch past the ends as a fraction of the window size. 0 hard '
            .. 'stops, 0.25 feels like a phone list.',
    },
    TileMap = {
        imageColor = 'Tint multiplied with the image.',
        imageTransparency = 'Transparency of the image.',
        cellSize = 'Size of one cell on screen, in UI pixels.',
        mapFile = 'Lua file with saved cells (TileMap:toData). Loaded when it changes.',
        pixelate = 'Sharp pixels instead of smoothing; right for pixel art.',
        tileSet = 'Lua file that returns the tileset: image, tile grid, solid tiles and terrains.',
    },
    CanvasGroup = {
        transparency = '0 is opaque, 1 is invisible.',
    },
    Shader2D = {
        viewLayers = 'Layer groups of the 3D scene this shader sees through hint_layer_texture and '
            .. 'hint_layer_depth_texture, separated by commas (empty: it sees no layer pass).',
        transparency = 'How much of what the shader is given shows through its result '
            .. '(0 = only the shader, 1 = as if it were not there: it does not run).',
        shaderLayer = 'Shader layer: priority and interactions (and whether the 3D render is '
            .. 'processed too).',
        zIndex = 'Order among the effects on the same parent; larger runs later.',
        layerGroup = 'Layer group of the effect: interface nodes and (for an effect on the World2D '
            .. 'that reaches the 3D render) 3D objects whose group does not interact with it keep '
            .. 'their unprocessed pixels.',
        shaderPath = 'Path of the shader file.',
        uniforms = 'Values passed to the shader uniforms by name.',
        enabled = 'Off: the effect is not applied.',
    },
    Slider = {
        min = 'Smallest value.',
        max = 'Largest value; must exceed min.',
        value = 'Current value.',
    },
    TextBox = {
        maxLength = 'Largest allowed length in world units.',
        multiline = 'Allow several lines.',
        placeholderText = 'Text shown while the box is empty.',
        readOnly = 'Text can be selected and copied but not edited.',
    },
    UIStroke = {
        color = 'Colour of the node.',
        target = 'Border strokes the outline of the node; Text strokes its letters.',
        transparency = '0 is opaque, 1 is invisible.',
    },
    ViewportFrame = {
        contentAspect = 'What happens when the shape of the area differs from the base size: Ignore '
            .. 'distorts, Keep adds bars, KeepWidth/KeepHeight keep one side and show more of '
            .. 'the other, Expand grows both.',
        contentFactor = 'Zooms the content: it sees a size divided by this value.',
        contentScaleMode = 'Integer rounds the scale down so every pixel is the same size.',
        autoUpdate = 'Re-render the viewport every frame.',
        pixelate = 'Draw with nearest-neighbour sampling instead of smoothing.',
    },
    Frame = {
        capture = 'Take pointer input over this rectangle even without click handlers, so nothing under it receives it.',
    },
}
