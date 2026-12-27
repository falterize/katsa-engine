-- Inspector descriptions of Node, world and environment properties.
-- Editor text only: the classes carry no hint of their own.
-- Shape: { ClassName = { property = 'text' } }; a subclass inherits its base class entries.
return {
    Camera2D = {
        offset = 'Added to the followed position, in world units {x, y}: the camera looks this '
            .. 'far from its target (or from its own position without a target).',
    },
    Button2D = {
        enabled = 'Off: the button ignores pointer input.',
        includeDescendants = 'Descendants of the parent that overflow its rectangle also count '
            .. 'as part of the button.',
    },
    Button3D = {
        enabled = 'Off: the button ignores pointer input.',
        includeDescendants = 'The whole model below the target is clickable, not only the target '
            .. 'node.',
        radius = "Largest distance, in world units, from the interaction source to the target's "
            .. 'origin for a click to count.',
    },
    Actor = {
        args = 'Plain table every worker gets as Actor.args.',
        modules = 'Modules the worker script may require: module name = file path. They are read when the actor starts, so archives work.',
        autoStart = 'Start the workers when the node is created.',
        messagesPerFrame = 'Largest number of results delivered per worker per frame.',
        script = 'Lua file the worker threads run. It registers handlers with Actor.on(topic, fn).',
        workers = 'Worker threads running the script. Requests go to the least busy one.',
    },
    RemoteTransform3D = {
        enabled = 'Off: the target keeps its own pose.',
        source = 'Node3D whose pose is copied. Empty: this node itself, so the node can sit '
            .. 'under the source or anywhere else.',
        target = 'Node3D that receives the pose. It stays where it is in the hierarchy; it must '
            .. 'not be this node or one of its ancestors.',
        updatePosition = 'Copy the position to the target.',
        updateRotation = 'Copy the rotation to the target.',
        updateScale = 'Copy the scale to the target. Body3D scale cannot change after creation.',
        useGlobal = 'On: the world pose is copied (the target ends up at the same place in the '
            .. 'world). Off: the local pose is copied.',
    },
    Node = {
        name = 'Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be '
            .. 'unique.',
        replicated = 'Whether the node is sent to clients by `katsa.net` replication.',
        replicatedProperties = 'Names of the properties that follow the server on a replicated '
            .. 'node.',
    },
    Window = {
        alwaysOnTop = 'Keep the window above the others.',
        borderless = 'Hide the title bar and the frame.',
        centered = 'Place the window in the middle of its display; off uses x and y.',
        clearColor = 'Background of a scene-less window, r g b a in 0..1.',
        console = 'Open a system console for this window (see console = true in conf.lua).',
        contentAspect = 'What happens when the shape of the area differs from the base size: Ignore '
            .. 'distorts, Keep adds bars, KeepWidth/KeepHeight keep one side and show more of '
            .. 'the other, Expand grows both.',
        contentDisplayScale = 'Keep the display scale (Windows display scaling) for the layout of the content, '
            .. 'as an ordinary window does; off makes the units of the content its own.',
        contentFactor = 'Zooms the content: the game sees a size divided by it (Disabled mode: one unit '
            .. 'is this many pixels).',
        contentFilter = 'How the picture is scaled into the window (viewport mode).',
        contentHeight = 'Base height of the game (see contentWidth).',
        contentLayoutScale = 'Multiplies the scale of the UI layout inside the content: the UI is laid out in '
            .. 'size / this units. Use 1 / pixelation to keep a full-size layout in a coarse '
            .. 'picture. Not the same as uiScale, which makes the window UI larger on screen.',
        contentMode = 'Disabled: no stretching; CanvasItems: the base size is stretched and drawn at '
            .. 'the window resolution (sharp); Viewport: the game is drawn at the base size and '
            .. 'that picture is scaled (pixel art).',
        contentScaleMode = 'Integer rounds the scale down so every pixel is the same size.',
        contentWidth = 'Base width of the game in its own units (0 = none): the game is laid out and '
            .. 'drawn at this size and scaled into the window, like Godot content_scale_size.',
        display = 'Display the window opens on (1 = first).',
        enabled = 'Off freezes the window: its scene is not updated or drawn and gets no input, '
            .. 'the window keeps its last frame. Use visible to hide it.',
        fps = 'Most frames per second this window draws (it has no vertical sync of its own).',
        fullscreen = 'Desktop fullscreen for this window.',
        height = 'Client height in window units.',
        minHeight = 'Smallest height the player can resize to (0 = none).',
        minWidth = 'Smallest width the player can resize to (0 = none).',
        modal = 'While open, blocks the input of the parent window.',
        opacity = 'Whole-window opacity.',
        open = 'The window exists while this is on; turn it off to close it. Closing the window '
            .. 'with its title bar turns it off.',
        parentWindow = 'Window that owns this one: it stays above it and closes with it. Empty = the '
            .. 'main window.',
        quitOnClose = 'Closing this window ends the program (on by default for the main window; with '
            .. 'it off, closing the main window only hides it).',
        resizable = 'The player can drag the edges.',
        scene = 'Scene id, folder or package to run in the window. Empty = the node draws it '
            .. '(draw signal).',
        title = 'Text in the title bar and the taskbar.',
        uiScale = 'Extra scale of the UI inside this window, on top of the display scale (which '
            .. 'each window takes from the display it is on).',
        width = 'Client width in window units. Follows the window when the player resizes it.',
        windowId = 'Id for katsa.window.get(id) and messages. Empty = the node name.',
        x = 'Left edge in desktop pixels.',
        y = 'Top edge in desktop pixels.',
        focused = 'Whether the window has keyboard focus.',
    },
    World2D = {
        width = 'Creation only: width of the 2D plane in units until its window or view sizes it.',
        height = 'Creation only: height of the 2D plane in units until its window or view sizes it.',
        currentCamera = 'The camera that renders this world.',
        timeScale = 'Speed of this world clock, 1 is real time, 0 pauses (range 0..100).',
        transparency = '0 is opaque, 1 is invisible.',
    },
}
