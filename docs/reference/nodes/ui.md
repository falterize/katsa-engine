# UI nodes

Screen UI nodes. They are created with `ui:create` or `world:create` and need `source.engine.ui` loaded.


Node index: [CanvasGroup](#canvasgroup), [Frame](#frame), [ImageRect](#imagerect), [Label](#label), [ScrollFrame](#scrollframe), [Shader2D](#shader2d), [Slider](#slider), [TextBox](#textbox), [TileMap](#tilemap), [UICorner](#uicorner), [UINode](#uinode), [UIStroke](#uistroke), [VideoFrame](#videoframe), [ViewportFrame](#viewportframe)

### CanvasGroup

A Frame that renders its subtree into one canvas so transparency and effects apply to the whole group.

Base class and inherited properties: [Frame](ui.md#frame) → [UINode](ui.md#uinode) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `transparency` | number | `0` | 0…1 | 0 is opaque, 1 is invisible. |
| `groupColor` | table | `{1, 1, 1}` | — | Colour multiplied into the whole group picture (white keeps it unchanged). A tinted group renders into its own canvas like a translucent one. |

Methods:

- `CanvasGroup:isTinted()` — True when the group's picture must be tinted (any channel below white).

### Frame

The basic drawn UI rectangle: background colour, clipping and pointer input.

Base class and inherited properties: [UINode](ui.md#uinode) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `interactable` | boolean | — | — | Allow mouse/touch input in this branch. False cancels captures without stopping visual material updates or modifier work. |
| `backgroundColor` | color | — | 0…1 | Background colour. |
| `backgroundTransparency` | number | — | 0…1 | Background transparency, 0 opaque to 1 invisible. |
| `clip` | boolean | — | — | Clip descendant UI to this container rectangle. False allows descendants outside its bounds; ancestor clips still apply. |
| `clipMode` | string | — | `Inherit`, `Ignore` | Inherit keeps the clips of the ancestors; Ignore drops them (a popup that may leave its containers) but never leaves a ScrollFrame window. The node can still clip its own descendants with clip. |
| `capture` | boolean | `false` | — | Take pointer input over this rectangle even without click handlers, so nothing under it receives it. |

Methods:

- `Frame:drawSelf(ui)` — Draws the background rectangle (colour, transparency, corners and stroke).

### ImageRect

A Frame that draws an image: plain, atlas or XML sprite.

Base class and inherited properties: [Frame](ui.md#frame) → [UINode](ui.md#uinode) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `image` | string | — | — | Optional image override. An empty path uses the XML manifest image in XML mode. |
| `imageColor` | color | — | 0…1 | Tint multiplied with the image. |
| `imageTransparency` | number | — | 0…1 | Transparency of the image. |
| `fitMode` | string | `Stretch` | `Fit`, `Crop`, `Stretch` | How the image is fitted to the node (for example stretch or tile). *Shown when `imageMode` is one of `Decal`, `Atlas`, `XML`.* |
| `pixelate` | boolean | `false` | — | Draw with nearest-neighbour sampling instead of smoothing. |
| `tileSize` | udim2 | `{0, 32, 0, 32}` | — | Tiles mode: size of one tile as a UDim2 (a share of the area plus logical pixels). World-space nodes convert their area with canvasPixelsPerUnit. *Shown when `imageMode` = `Tiles`.* |
| `tileOffset` | vector2 | `{0, 0}` | — | Shifts the tiling. *Shown when `imageMode` = `Tiles`.* |
| `atlasFrame` | number | `0` | — | Index of the atlas cell shown. *Shown when `imageMode` is one of `Atlas`, `XML`.* |
| `atlasGrid` | vector2 | `{1, 1}` | — | Columns and rows of the atlas image. *Shown when `imageMode` = `Atlas`.* |
| `imageMode` | string | `Decal` | `Decal`, `Texture`, `Tiles`, `Atlas`, `XML` | How the image is interpreted: single image, atlas cell or XML sprite. |
| `textureOffset` | vector2 | `{0, 0}` | — | Shifts the texture coordinates. *Shown when `imageMode` = `Texture`.* |
| `textureSize` | vector2 | `{32, 32}` | — | Texture repetition size along surface U/V, in world units. Object resize changes repeat count. *Shown when `imageMode` = `Texture`.* |
| `xml` | string | `''` | — | Path of the XML manifest that describes the atlas and its animations. *Shown when `imageMode` = `XML`.* |

Methods:

- `ImageRect:drawSelf(ui)` — Draws the background, then the image fitted by imageMode and fitMode, then the text when there is one.

### Label

Text display with font size, colour, alignment, rich text and auto-scaling.

Base class and inherited properties: [Frame](ui.md#frame) → [UINode](ui.md#uinode) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `text` | string | — | — | Text shown. |
| `textKey` | string | — | — | Localization key. When set, the text follows the current language (Localization.get():setLocale) and `text` is filled from the key. |
| `font` | string | — | — | Font file (.ttf or .otf; the extension may be left out). Empty uses the engine font, and so does a file that is missing. |
| `fontSize` | number | — | 1…120 | Font size in pixels. |
| `textColor` | color | — | 0…1 | Text colour. |
| `textTransparency` | number | — | 0…1 | Text transparency, 0 opaque to 1 invisible. |
| `textScaled` | boolean | — | — | Scale the text to fit the node. |
| `richText` | boolean | — | — | Interpret markup in `text`. |
| `minTextSize` | number | — | 1…200 | Smallest size when `textScaled` is on. |
| `maxTextSize` | number | — | 1…200 | Largest size when `textScaled` is on. |
| `align` | string | — | `Left`, `Center`, `Right`, `Justify` | Horizontal text alignment. |
| `verticalAlign` | string | — | `Top`, `Center`, `Bottom` | Vertical text alignment. |
| `padding` | number | `6` | — | Space between the node edge and its content. |
| `textParams` | table | — | — | Values for the {name} placeholders of the translated textKey text. |

Methods:

- `Label:drawSelf(ui)` — Draws the background, then the text.

### ScrollFrame

Scrollable container with a canvas, scroll bars, inertia and overscroll.

```lua
-- fragment
local list = ui:create('ScrollFrame', {
    size = { 0, 300, 0, 200 },
    canvasSize = { 0, 300, 0, 1000 },   -- taller than the frame: it scrolls vertically
    dragWithMouse = true,               -- touch always swipes; the mouse only with this on
})
ui:create('TextLabel', { text = 'Item', size = { 1, 0, 0, 40 } }, list)
```

Base class and inherited properties: [Frame](ui.md#frame) → [UINode](ui.md#uinode) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `scrollingDirection` | string | `Y` | `X`, `Y`, `XY` | Allowed scroll axes: X, Y or XY. Changing direction resets the disabled axis. |
| `scrollingEnabled` | boolean | `true` | — | Allow wheel and pointer scrolling and show scrollbars. Programmatic canvasPosition remains available. |
| `canvasSize` | udim2 | `{0, 0, 0, 0}` | — | UDim2 canvas dimensions relative to the frame plus logical pixels. AutomaticCanvasSize can extend the authored minimum. |
| `canvasPosition` | vector2 | `{0, 0}` | — | Logical-pixel scroll offset, clamped to the resolved canvas and viewport. |
| `automaticCanvasSize` | string | `None` | `None`, `X`, `Y`, `XY` | Extend the authored canvas minimum to visible descendant bounds on None, X, Y or XY axes. |
| `absoluteCanvasSize` | vector2 | `{0, 0}` | — | Resolved canvas extent in logical pixels, including automatic content bounds. |
| `absoluteWindowSize` | vector2 | `{0, 0}` | — | Resolved viewport dimensions after scrollbar insets, in logical pixels. |
| `contentPadding` | number | `0` | 0… | Padding around the scroll content. |
| `scrollX` | number | `0` | — | Horizontal scroll offset in pixels. |
| `scrollY` | number | `0` | 0… | Vertical scroll offset in pixels. |
| `dragWithMouse` | boolean | `false` | — | Swipe-scroll with the mouse (hold and drag the content). Touch always swipes; the mouse only does when this is on. The scrollbar thumb and wheel work either way. |
| `inertia` | number | `0.6` | 0…1 | How far the content keeps gliding after a swipe. 0 stops dead, 1 glides for a long time. |
| `overscroll` | number | `0.25` | 0…1 | Rubber-band stretch past the ends as a fraction of the window size. 0 hard stops, 0.25 feels like a phone list. |
| `bounceSpeed` | number | `14` | 1…40 | How quickly the stretch springs back after release (per second). *Shown when the node state allows it.* |
| `bottomImage` | string | `''` | — | Image drawn at the bottom end of the scroll bar. |
| `horizontalScrollBarInset` | string | `None` | `None`, `Always`, `ScrollBar` | Reserve vertical viewport space for the horizontal scrollbar: None, Always or ScrollBar (only when visible). |
| `midImage` | string | `''` | — | Image drawn along the middle of the scroll bar. |
| `scrollBarImageColor3` | table | `{0.45, 0.7, 0.9}` | — | Colour of the scroll bars. |
| `scrollBarImageTransparency` | number | `0.35` | 0…1 | Transparency of the scroll bars. |
| `scrollBarThickness` | number | `3` | 0…64 | Thickness of the scroll bars in pixels. |
| `topImage` | string | `''` | — | Image drawn at the top end of the scroll bar. |
| `verticalScrollBarInset` | string | `None` | `None`, `Always`, `ScrollBar` | Reserve horizontal viewport space for the vertical scrollbar: None, Always or ScrollBar (only when visible). |
| `verticalScrollBarPosition` | string | `Right` | `Left`, `Right` | Side of the vertical scroll bar: Left or Right. |

Methods:

- `ScrollFrame:dragBy(ui, deltaY, deltaX)` — Applies a swipe delta (content follows the finger) with elastic ends.
- `ScrollFrame:drawScrollBar(ui)` — Draws the scrollbars (track and thumb) when they are visible.
- `ScrollFrame:drawSelf(ui)` — Draws the background of the scroll frame; its children are drawn clipped to the window.
- `ScrollFrame:getChildOffset()` — Returns the vertical offset of the children: minus the scroll position and the overscroll stretch.
- `ScrollFrame:getChildOffsetX()` — Returns the horizontal offset of the children: the window inset minus the scroll position and the overscroll stretch.
- `ScrollFrame:hasMotion()` — Returns true while the frame still glides or springs back, so it must keep updating.
- `ScrollFrame:pointer(ui, phase, x, y, id)` — Handles a pointer phase: drags the scrollbar thumb, and swipes the content for touch (and for the mouse when dragWithMouse is on).
- `ScrollFrame:scrollBarAt(x, y)` — Returns which scrollbar part is at the screen point x, y, or nil.
- `ScrollFrame:stepMotion(ui, dt)` — Inertia glide and spring-back, advanced by UI:update while hasMotion() is true.
- `ScrollFrame:stopMotion()` — Stops a glide in progress by setting the scroll speed to zero.

### Shader2D

A `canvas_item` effect on its parent: processes the picture of the parent and its descendants (under the World2D, the whole screen). A modifier: no position, size or layer group of its own.

Base class and inherited properties: [UINode](ui.md#uinode) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `layerGroup` | string | `Default` | `Default`, `Player`, `SceneCamera` | Layer group of the effect: interface nodes and (for an effect on the World2D that reaches the 3D render) 3D objects whose group does not interact with it keep their unprocessed pixels. |
| `shaderLayer` | string | `Default2D` | `Default2D`, `Default3D` | Shader layer: priority and interactions (and whether the 3D render is processed too). |
| `shaderPath` | string | `''` | — | Path of the shader file. |
| `transparency` | number | `0` | 0…1 | How much of what the shader is given shows through its result (0 = only the shader, 1 = as if it were not there: it does not run). |
| `uniforms` | table | `{}` | — | Values passed to the shader uniforms by name. |
| `viewLayers` | string | `''` | — | Layer groups of the 3D scene this shader sees through hint_layer_texture and hint_layer_depth_texture, separated by commas (empty: it sees no layer pass). |

### Slider

Draggable value control on a Frame.

Base class and inherited properties: [Frame](ui.md#frame) → [UINode](ui.md#uinode) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `value` | number | `0` | — | Current value. |
| `min` | number | `0` | — | Smallest value. |
| `max` | number | `1` | — | Largest value; must exceed min. |

Methods:

- `Slider:drawSelf(ui)` — Draws the background, the filled part up to value and the handle.
- `Slider:pointer(ui, phase, x, y, id)` — Handles a pointer phase: pressing or dragging sets value between min and max, rounded to step, and fires changed.

### TextBox

Editable text field (single or multi line) built on Label.

```lua
-- fragment
local name = ui:create('TextBox', { placeholderText = 'Your name', size = { 0, 240, 0, 36 } })
```

Base class and inherited properties: [Label](ui.md#label) → [Frame](ui.md#frame) → [UINode](ui.md#uinode) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `maxLength` | number | `0` | 0… | Largest allowed length in world units. |
| `multiline` | boolean | `false` | — | Allow several lines. |
| `placeholderText` | string | `''` | — | Text shown while the box is empty. |
| `readOnly` | boolean | `false` | — | Text can be selected and copied but not edited. |

Methods:

- `TextBox:blur()` — Takes the keyboard focus away from the box when it has it.
- `TextBox:changedText()` — Copies the editor text into the text property and fires textChanged when it differs.
- `TextBox:drawSelf(ui)` — Draws the background, the text or placeholder, the selection and the caret.
- `TextBox:focus(selectAll)` — Gives the box the keyboard focus (the previous box loses it); selectAll selects the whole text.
- `TextBox:insertText(text)` — Replaces the selection with text (inserts at the caret) and fires textChanged.
- `TextBox:lines()` — Returns the lines of the text after wrapping, rebuilt only when the text or the width changed.
- `TextBox:pointer(ui, phase, x, y, id)` — Handles a pointer phase: places the caret and extends the selection while dragging.
- `TextBox:sendKey(key)` — Sends a key to the editor (arrows, backspace, copy, paste, undo ...) with the modifier keys that are held.
- `TextBox:syncText()` — Makes the editor text equal to the text property and returns the editor.

### TileMap

Grid of tiles drawn from an atlas.

Example from the source:

```lua
local map = ui:create('TileMap', {
    tileSet = 'shared://tilesets/platformer.lua', cellSize = { 32, 32 },
    size = { 0, 640, 0, 360 },
})
map:setTerrain(3, 10, 'ground')                -- picks the edge tile from the neighbours
map:setCell(5, 9, 18)                          -- a plain tile id (a crate)
local x, y = map:cellAt(pointerX, pointerY)    -- cell under a screen point
map:buildColliders(ui, body, { origin = { 0, 0 } })   -- static boxes for the solid cells
```

Base class and inherited properties: [Frame](ui.md#frame) → [UINode](ui.md#uinode) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `tileSet` | string | `''` | — | Lua file that returns the tileset: image, tile grid, solid tiles and terrains. |
| `mapFile` | string | `''` | — | Lua file with saved cells (TileMap:toData). Loaded when it changes. |
| `cellSize` | table | `{16, 16}` | — | Size of one cell on screen, in UI pixels. |
| `pixelate` | boolean | `true` | — | Sharp pixels instead of smoothing; right for pixel art. |
| `imageColor` | color | — | 0…1 | Tint multiplied with the image. |
| `imageTransparency` | number | — | 0…1 | Transparency of the image. |

Methods:

- `TileMap:buildColliders(ui, body, options)` — Creates a Collider2D box per merged rectangle under a static Body2D. `origin` is where the top-left corner of the map is, relative to the body (physics units, Y up); a previous build of this map is removed first. Returns the colliders.
- `TileMap:cellAt(px, py)` — Cell under a point given in the same pixel space as the node's position.
- `TileMap:cellOrigin(x, y)` — Top-left corner of a cell, in the pixel space of the node's position.
- `TileMap:clear(name)` — Removes every tile of a layer, or of all layers when no name is given.
- `TileMap:drawSelf(ui)` — Draws the visible tiles of every visible layer.
- `TileMap:eraseCell(x, y, layer)` — Removes the tile at cell x, y of a layer.
- `TileMap:fill(x0, y0, x1, y1, id, layer)` — Fills the rectangle of cells x0, y0 to x1, y1 with a tile id on a layer.
- `TileMap:fillTerrain(x0, y0, x1, y1, terrain, layer, ui)` — Fills a rectangle with a terrain, then fixes the edges once.
- `TileMap:getCell(x, y, layer)` — Returns the tile id at cell x, y of a layer, or nil when the cell is empty.
- `TileMap:getLayer(name, create)` — A layer by name, created (drawn after the existing ones) when missing and `create` is not false.
- `TileMap:getTileSet(resources)` — The loaded tileset (nil until `tileSet` names a readable file). Loaded again when the property changes, which keeps the cells.
- `TileMap:isSolid(x, y, layer)` — Returns true when the tile at cell x, y is marked solid in the tile set.
- `TileMap:layerNames()` — Returns the names of the layers, bottom first.
- `TileMap:loadData(data)` — Loads layers and cells from a data table (the format saveData writes), replacing what the layers held.
- `TileMap:pointer(ui, phase, px, py, id)` — With `interactable` on, the map reports pointer events as the signal `cellPointer(phase, x, y, pointerId)`: phase is press, move or release and (x, y) the cell under the pointer (it can lie outside the node while a drag goes on).
- `TileMap:setCell(x, y, id, layer)` — Puts the tile id at cell x, y of a layer (the first layer by default).
- `TileMap:setLayerVisible(name, visible)` — Shows or hides a layer.
- `TileMap:setTerrain(x, y, terrain, layer, ui)` — Paints a terrain cell (nil erases) and refreshes the tiles around it. Needs the tileset (loaded on first draw, or pass the scene's `ui` to load it now).
- `TileMap:solidRects(layer)` — Rectangles { x, y, w, h } (in cells) covering the solid cells of a layer.
- `TileMap:tileProperty(x, y, key, layer)` — Returns a property of the tile at cell x, y (for example 'solid') from the tile set, or nil.
- `TileMap:toData()` — Plain data: layers as lists of { x, y, id } (stable order), ready to write as a Lua file.

### UICorner

Rounds the corners of its parent UI node.

Base class and inherited properties: [UINode](ui.md#uinode) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `radius` | vector2 | `{0, 12}` | 0… | Corner radius as {scale, offset}: scale is a share of the parent's shorter side, offset is in pixels; clamped to half the shorter side. |

Methods:

- `UICorner:applyLayout(parent)` — Rounds the corners of the parent: the radius is a share of its shorter side plus pixels.
- `UICorner:drawSelf(ui)` — Draws nothing itself: a UICorner only changes how its parent is drawn.

### UINode

Base class of every UI node: layout (position, size, anchor, z-index) and pointer input.

Base class and inherited properties: [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `position` | udim2 | `{0, 0, 0, 0}` | — | Position in the parent space (Y up). For UI nodes see the UDim2 position of the layout. |
| `size` | udim2 | `{0, 0, 0, 0}` | — | Size of the node. UI nodes use a UDim2 (scale and pixels). |
| `anchorPoint` | vector2 | `{0, 0}` | 0…1 | Point of the node, in 0..1 of its own size, that `position` refers to. |
| `relativeTo` | string | — | `XY`, `XX`, `YY` | Layout space the position and size are measured in. |
| `positionRelativeTo` | string | — | `XY`, `XX`, `YY` | Overrides the layout space of `position`. |
| `sizeRelativeTo` | string | — | `XY`, `XX`, `YY` | Overrides the layout space of `size`. |
| `zIndex` | number | `0` | -100000…100000 | Draw order among siblings; larger draws on top. |
| `layoutStatus` | string | — | — | Read-only layout diagnostics. |
| `layerGroup` | string | `Default` | `Default`, `Player`, `SceneCamera` | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |

Methods:

- `UINode:tap(id)` — Presses and releases the node at once, like a tap: node:tap(). Connected click handlers run.
- `UINode:drawSelf(ui)` — A bare UINode (an effect or a modifier) paints nothing; Frame draws the background.
- `UINode:getAbsolutePosition()` — Top-left corner measured from the top-left of the UI, scroll offsets included.
- `UINode:getAbsoluteSize()` — Resolved layout in interface units (the UI's own logical resolution, before the window scales it). Layout is lazy, so ask the owner to resolve it first. A node that is not laid out yet (no UI) reports zeros.
- `UINode:getChildOffset()` — Returns the vertical offset added to the children; 0 for a normal node (a ScrollFrame returns its scroll position).
- `UINode:getChildOffsetX()` — Returns the horizontal offset added to the children; 0 for a normal node.
- `UINode:getPixelPosition()` — The same corner in window pixels, letterbox offset included.
- `UINode:getPixelSize()` — The same size in window pixels (interface units times the UI scale).
- `UINode:getScreenCenter()` — Centre of the node in window pixels, where a finger would touch (screen UI only).
- `UINode:pointer(ui, phase, x, y, id)` — Handles a pointer phase for the node; the base node does nothing, classes such as Slider and TextBox override it.
- `UINode:pointerDown(id)` — Pointer verbs for code, the same as Button3D: the node gets the events a touch at its centre would give (`press`, `release`, and `click` when released over the node). `id` names the pointer ('code' by default). They go straight to this node, whatever covers it; use `input:tap(x, y)` for a touch that respects what is on top.
- `UINode:pointerUp(id)` — Releases the node as a finger or the mouse would, for a pointer id (default 'code').

### UIStroke

Draws an outline around its parent UI node.

Base class and inherited properties: [UINode](ui.md#uinode) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `target` | string | `Border` | `Border`, `Text` | Border strokes the outline of the node; Text strokes its letters. |
| `color` | color | `{0, 0, 0}` | — | Colour of the node. |
| `transparency` | number | `0` | 0…1 | 0 is opaque, 1 is invisible. |
| `thickness` | vector2 | `{0, 2}` | 0… | Vector2 Scale/Offset: min(parent width,height)*Scale + pixel Offset. Rendering clamps Border to 64 px and Text to 8 px. |

Methods:

- `UIStroke:applyLayout(parent)` — Strokes the border or the text of the parent with colour, thickness and transparency. target must be Border or Text.
- `UIStroke:drawSelf(ui)` — Draws nothing itself: a UIStroke only changes how its parent is drawn.

### VideoFrame

Plays a video file in a Frame.

Base class and inherited properties: [Frame](ui.md#frame) → [UINode](ui.md#uinode) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `source` | string | `''` | — | Video file: Ogg Theora .ogv plays everywhere; MP4, MOV, MKV, WebM, AVI and other formats need a video decoder plugin. Paths like image paths: scene://clip.webm or shared://. |
| `sound` | node | — | — | Sound node played with the video. |
| `playing` | boolean | `false` | — | Plays when true; turns false by itself when a non-looping video ends. Playback also holds still while the node is not drawn. |
| `looped` | boolean | `false` | — | Start again from the first frame at the end. |
| `volume` | number | `1` | 0…1 | Sound volume, 0 to 1. |
| `playbackSpeed` | number | `1` | 0.1…4 | Playback speed multiplier, 1 is normal. |
| `time` | number | `0` | — | Playback position in seconds. Writing it seeks. |
| `duration` | number | `0` | — | Length of the video in seconds (0 until it is opened). |
| `status` | string | `Empty` | — | Loading, ready, playing, paused, finished, or the error message. |
| `fitMode` | string | `Fit` | `Fit`, `Crop`, `Stretch` | Fit keeps the whole picture inside the node, Crop fills it and cuts the overflow, Stretch ignores the aspect ratio. |
| `pixelate` | boolean | `false` | — | Draw with nearest-neighbour sampling instead of smoothing. |
| `imageColor` | color | — | 0…1 | Tint multiplied with the image. |
| `imageTransparency` | number | — | 0…1 | Transparency of the image. |
| `maxResolution` | number | `0` | 0…4320 | Decode at most this many pixels of height (0 = native). Lowers the cost of 4K files on weak devices. |

Methods:

- `VideoFrame:drawSelf(ui)` — Draws the background and the current video frame, and registers the video for decoding.
- `VideoFrame:pause()` — Pauses the video.
- `VideoFrame:play()` — Starts or continues the video.
- `VideoFrame:stop()` — Pauses and rewinds to the first frame.
- `VideoFrame:tickVideo(ui)` — Called every frame from UI:update and from drawSelf: picks up property edits, steps the player. The step is the wall time since the previous call, so the second call of a frame advances nothing but still applies edits made in between.

### ViewportFrame

Shows a World3D rendered into a Frame.

Base class and inherited properties: [Frame](ui.md#frame) → [UINode](ui.md#uinode) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `canvasSize` | udim2 | `{1, 0, 1, 0}` | — | UDim2 relative to resolved Size. Screen base uses logical pixels; World3D base uses world dimensions times canvasPixelsPerUnit. GPU limits may proportionally reduce the canvas. |
| `autoUpdate` | boolean | `true` | — | Re-render the viewport every frame. |
| `contentAspect` | string | `Ignore` | `Ignore`, `Keep`, `KeepWidth`, `KeepHeight`, `Expand` | What happens when the shape of the area differs from the base size: Ignore distorts, Keep adds bars, KeepWidth/KeepHeight keep one side and show more of the other, Expand grows both. |
| `contentFactor` | number | `1` | 0.1…16 | Zooms the content: it sees a size divided by this value. |
| `contentScaleMode` | string | `Fractional` | `Fractional`, `Integer` | Integer rounds the scale down so every pixel is the same size. |
| `pixelate` | boolean | — | — | Draw with nearest-neighbour sampling instead of smoothing. |

Methods:

- `ViewportFrame:drawSelf(ui)` — Draws the background and renders the World3D child into a canvas that is drawn inside the frame.
- `ViewportFrame:getTexture()` — The canvas the 3D world rendered into last frame (nil before the first draw or without a camera); a Shader3D / Shader2D `sampler2D` uniform can take this node as its value.
- `ViewportFrame:getWorld()` — Returns the world of the World3D child, or nil when there is none.
- `ViewportFrame:pointer(ui, phase, x, y, id)` — Forwards a pointer phase to the viewport world, converted to its canvas coordinates.
- `ViewportFrame:updateContents(dt)` — Advances the world inside the frame by dt seconds when autoUpdate is on.
