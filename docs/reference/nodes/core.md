# Core nodes

Tree, container, worker and window nodes, plus the two world roots.


Node index: [Actor](#actor), [Folder](#folder), [Node](#node), [Root](#root), [StorageFolder](#storagefolder), [Window](#window), [World2D](#world2d)

### Actor

Runs a Lua script on worker threads in parallel with the game and exchanges messages with it.

Example from the source:

```lua
-- fragment
local actor = world:create('Actor', { script = 'scene://scripts/pathing.lua', workers = 2 })
actor:on('progress', function(data) ... end)            -- messages the worker sends
actor:request('solve', { from = a, to = b }, function(ok, path) ... end)
actor:send('config', settings)                           -- fire and forget
```

Base class and inherited properties: [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `script` | string | `''` | — | Lua file the worker threads run. It registers handlers with Actor.on(topic, fn). |
| `workers` | number | `1` | 1…64 | Worker threads running the script. Requests go to the least busy one. |
| `autoStart` | boolean | `true` | — | Start the workers when the node is created. |
| `messagesPerFrame` | number | `64` | 1…4096 | Largest number of results delivered per worker per frame. |
| `args` | table | — | — | Plain table every worker gets as Actor.args. |
| `modules` | table | — | — | Modules the worker script may require: module name = file path. They are read when the actor starts, so archives work. |

Methods:

- `Actor:broadcast(topic, data)` — Sends a message to every worker: broadcast(topic, data).
- `Actor:getFallbackReason()` — Why the workers run on the main thread (nil when they are real threads).
- `Actor:getStats()` — Per worker state and queue depths, for profiling.
- `Actor:isRunning()` — Returns true while the workers are running.
- `Actor:isThreaded()` — False when the platform has no worker threads and the script runs on the main thread.
- `Actor:on(topic, handler)` — Handler for messages the workers send with Actor.send(topic, data): fn(data, workerIndex).
- `Actor:request(topic, data, callback, worker)` — callback(ok, result) runs on the main thread; `ok` is false when the handler failed or is missing.
- `Actor:send(topic, data, worker)` — Sends a message to a worker: send(topic, data, worker). Without a worker number the pool picks one.
- `Actor:start(source)` — Starts the worker threads. `source` (Lua text) replaces the file named by `script`. Extra options: `args` (plain table every worker gets as Actor.args), `modules` ({ moduleName = filePath }): modules the script may require, read here so archives work. The node tree also calls start() once on the first update (the common node lifecycle hook). Without `source` that call must not restart workers that autoStart already launched: a restart would drop every request issued before the first frame.
- `Actor:stop(joinMs)` — Stops the workers and waits up to joinMs milliseconds for them to finish.
- `Actor:update()` — Delivers the messages workers sent back, at most messagesPerFrame per frame, as emitted signals.

### Folder

Organisational container. It has no transform and draws nothing; use it to group nodes.

Base class and inherited properties: [Node](core.md#node).

### Node

Base class of everything in the tree: a name, a parent, ordered children, signals, tags, attributes and the enabled/visible flags.

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `name` | string | `Node` | — | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| `visible` | boolean | — | — | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| `enabled` | boolean | — | — | Off: the node is skipped by the per-frame update (update, update3D, update2D). Its children are not disabled by it. |
| `replicated` | boolean | `false` | — | Whether the node is sent to clients by `katsa.net` replication. |
| `replicatedProperties` | table | — | — | Names of the properties that follow the server on a replicated node. |

Methods:

- `Node:addTag(tag)` — Gives the node a tag (a non-empty string). Tags select nodes in find and findAll, and shader tags (#shader-...) and the uiStyler read them. Returns the node.
- `Node:attachment(properties)` — Creates an Attachment3D child of this node: a named point that follows it. Returns the attachment.
- `Node:attributeView()` — A table whose fields read and write the attributes (for editors that expect a container).
- `Node:clone(properties, parent)` — Deep copy of this node and its descendants; `properties` overrides the copy's fields (for example { Name = 'Copy' }) and `parent` defaults to this node's parent.
- `Node:create(className, properties)` — Creates a node as a child of this one and returns the child, so calls chain: `world:create('Mesh3D', {...}):create('Decal', {...})`. The nearest World3D/World2D above (the node itself for a world) builds it, so 2D and 3D classes get the right owner and defaults.
- `Node:destroy()` — Destroys the node and all its descendants: runs the onDestroy callbacks, removes it from its parent and releases what it owns. Destroying twice does nothing.
- `Node:find(nameOrFilter, recursive)` — `find(name)` / `find(path)`: direct children only. With `recursive` the first step is searched in the whole subtree (depth first) and the rest follows child by child. `find({ className = 'World3D' })` takes the same filter table as findAll and returns the first match (direct children, or the whole subtree with `recursive`).
- `Node:findAll(filter, recursive)` — Returns every child matching a filter table { name = ..., className = ..., tag = ... } (all given keys must match). With recursive true it searches all descendants.
- `Node:findAncestor(filter)` — The nearest ancestor with this name, or matching a filter table like findAll's (`{ className = 'World3D' }`, `{ tag = 'Level' }`, `{ name = 'Map' }`).
- `Node:getAttribute(name, default)` — Returns the value of a custom attribute, or default when it is not set (or a node reference that was destroyed).
- `Node:getAttributeNames()` — Names in a stable order (empty node slots included), for editors.
- `Node:getAttributeSignal(name)` — The signal of one attribute: `node:getAttributeSignal('health'):connect(function(value) end)` runs when the attribute changes and receives the new value.
- `Node:getAttributes()` — A fresh { name = value } table of the live attributes.
- `Node:getChildren()` — Returns a new list with the direct children, in order.
- `Node:getDescendants()` — Returns a new list with every descendant, children before their own children.
- `Node:getFullName(relativeTo)` — The path from the top node (or from `relativeTo`, which must be an ancestor) to this node: `node:getFullName(root)` can be given back to `root:find`.
- `Node:getPropertySignal(key)` — The signal of one property: `node:getPropertySignal('size'):connect(function(value, component) end)` runs when the editor writes that property, like `propertyChanged` for that one property.
- `Node:getTags()` — Returns the tags of the node as a sorted list.
- `Node:hasTag(tag)` — Returns true when the node carries the tag.
- `Node:isA(className)` — Returns true when the node is of the class or of a class derived from it: part:isA('Node3D').
- `Node:isAttributeReference(name)` — True when the attribute holds (or is reserved for) a node reference.
- `Node:isDescendantOf(other)` — Returns true when other is an ancestor of this node (its parent, the parent's parent, and so on).
- `Node:isStored()` — True inside ReplicatedStorage/ServerStorage: stored nodes are templates; they are hidden (the containers are invisible) and own no active physics body.
- `Node:onDestroy(callback)` — Registers a callback that runs once when the node is destroyed.
- `Node:own(resource)` — Hands a resource with a release method (a canvas, a sound, a buffer) to the node: it is released when the node is destroyed.
- `Node:removeTag(tag)` — Removes a tag. Returns the node.
- `Node:setAttribute(name, value)` — Sets a custom attribute: a named value of any kind kept on the node (nil removes it). Fires attributeChanged and attributeChanged:<name>.
- `Node:setAttributeReference(name, node)` — Sets an attribute that holds a reference to another node; nil clears it. A reference to a destroyed node reads back as nil.
- `Node:setParent(parent)` — Moves the node under another node (nil detaches it). Returns the node. The parent must be alive and allowed for this class.
- `Node:setProcess(enabled)` — Turns the per-frame update of the node on or off (its update, update2D or update3D callbacks run only while it is on). Needs the node to be part of a world. Returns the node.
- `Node:trackConnection(connection)` — Disconnects a connection when the node is destroyed. Returns the connection.
- `Node:waitFor(path, callback)` — Calls `callback(node)` when `find(path)` has an answer: at once when the node exists, otherwise as soon as a descendant is added that completes the path. Returns a handle: `handle.done`, `handle:cancel()`. The wait ends with this node.

### Root

Invisible top of a world tree. Created by the world; scenes parent their nodes under it.

Base class and inherited properties: [Node](core.md#node).

### StorageFolder

A Folder whose children are templates: they are stored but neither updated nor drawn until cloned into the world.

Base class and inherited properties: [Folder](core.md#folder) → [Node](core.md#node).

### Window

A separate operating-system window that hosts its own UI content.

Example from the source:

```lua
local tools = world:create('Window', { title = 'Tools', width = 320, height = 480, scene = 'toolsPanel' })
tools.closed:connect(function() print('tools closed') end)
tools.title = 'Tools (2)'                -- applied on the next update
```

Base class and inherited properties: [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `alwaysOnTop` | boolean | `false` | — | Keep the window above the others. |
| `borderless` | boolean | `false` | — | Hide the title bar and the frame. |
| `centered` | boolean | `true` | — | Place the window in the middle of its display; off uses x and y. |
| `clearColor` | table | `{0.03, 0.04, 0.06, 1}` | — | Background of a scene-less window, r g b a in 0..1. *Shown when the node state allows it.* |
| `console` | boolean | `false` | — | Open a system console for this window (see console = true in conf.lua). *Shown when the node state allows it.* |
| `contentAspect` | string | `Keep` | `Ignore`, `Keep`, `KeepWidth`, `KeepHeight`, `Expand` | What happens when the shape of the area differs from the base size: Ignore distorts, Keep adds bars, KeepWidth/KeepHeight keep one side and show more of the other, Expand grows both. *Shown when `contentMode` is one of `CanvasItems`, `Viewport`.* |
| `contentDisplayScale` | boolean | `false` | — | Keep the display scale (Windows display scaling) for the layout of the content, as an ordinary window does; off makes the units of the content its own. *Shown when `contentMode` is one of `CanvasItems`, `Viewport`.* |
| `contentFactor` | number | `1` | 0.1…16 | Zooms the content: the game sees a size divided by it (Disabled mode: one unit is this many pixels). |
| `contentFilter` | string | `Nearest` | `Nearest`, `Linear` | How the picture is scaled into the window (viewport mode). *Shown when `contentMode` = `Viewport`.* |
| `contentHeight` | number | `0` | 0… | Base height of the game (see contentWidth). |
| `contentLayoutScale` | number | `1` | 0.01…16 | Multiplies the scale of the UI layout inside the content: the UI is laid out in size / this units. Use 1 / pixelation to keep a full-size layout in a coarse picture. Not the same as uiScale, which makes the window UI larger on screen. *Shown when `contentMode` is one of `CanvasItems`, `Viewport`.* |
| `contentMode` | string | `Disabled` | `Disabled`, `CanvasItems`, `Viewport` | Disabled: no stretching; CanvasItems: the base size is stretched and drawn at the window resolution (sharp); Viewport: the game is drawn at the base size and that picture is scaled (pixel art). |
| `contentScaleMode` | string | `Fractional` | `Fractional`, `Integer` | Integer rounds the scale down so every pixel is the same size. *Shown when `contentMode` is one of `CanvasItems`, `Viewport`.* |
| `contentWidth` | number | `0` | 0… | Base width of the game in its own units (0 = none): the game is laid out and drawn at this size and scaled into the window, like Godot content_scale_size. |
| `display` | number | `1` | 1… | Display the window opens on (1 = first). |
| `focused` | boolean | `false` | — | Whether the window has keyboard focus. |
| `fps` | number | `60` | 1…1000 | Most frames per second this window draws (it has no vertical sync of its own). *Shown when the node state allows it.* |
| `fullscreen` | boolean | `false` | — | Desktop fullscreen for this window. |
| `height` | number | `480` | 1… | Client height in window units. |
| `minHeight` | number | `0` | 0… | Smallest height the player can resize to (0 = none). |
| `minWidth` | number | `0` | 0… | Smallest width the player can resize to (0 = none). |
| `modal` | boolean | `false` | — | While open, blocks the input of the parent window. *Shown when the node state allows it.* |
| `opacity` | number | `1` | 0…1 | Whole-window opacity. |
| `open` | boolean | `true` | — | The window exists while this is on; turn it off to close it. Closing the window with its title bar turns it off. *Shown when the node state allows it.* |
| `parentWindow` | node | — | — | Window that owns this one: it stays above it and closes with it. Empty = the main window. *Shown when the node state allows it.* |
| `quitOnClose` | boolean | `false` | — | Closing this window ends the program (on by default for the main window; with it off, closing the main window only hides it). |
| `resizable` | boolean | `true` | — | The player can drag the edges. |
| `scene` | string | `''` | — | Scene id, folder or package to run in the window. Empty = the node draws it (draw signal). *Shown when the node state allows it.* |
| `title` | string | `Window` | — | Text in the title bar and the taskbar. |
| `uiScale` | number | `1` | 0.25…8 | Extra scale of the UI inside this window, on top of the display scale (which each window takes from the display it is on). *Shown when the node state allows it.* |
| `width` | number | `640` | 1… | Client width in window units. Follows the window when the player resizes it. |
| `windowId` | string | `''` | — | Id for katsa.window.get(id) and messages. Empty = the node name. |
| `x` | number | `0` | — | Left edge in desktop pixels. *Shown when `centered` = `false`.* |
| `y` | number | `0` | — | Top edge in desktop pixels. *Shown when `centered` = `false`.* |

Methods:

- `Window:getHost()` — The host of the scene running in the window, nil without a scene.
- `Window:getWindow()` — The window as katsa.window object, nil while closed.
- `Window:syncView()` — Pushes the view's edits to its window and refreshes it. False once the window is gone.
- `Window:update(dt)` — Watches the OS window: when the user closes it, the node forgets the window and its scene.
- `Window.view(window)` — A node for a window that already exists (the main window, one made from code): shows and edits it, never creates or closes it. Not part of any world; the editor's Explorer keeps these.

### World2D

A 2D world: owns the UI/Node2D tree, an optional Physics2D, a Camera2D and one Environment.

Base class and inherited properties: [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `currentCamera` | node | — | — | The camera that renders this world. |
| `gravity` | number | `9.81` | 0… | Acceleration magnitude in world units per second squared. |
| `gravityDirection` | vector2 | `{0, -1}` | — | World-space direction; normalized by the solver. Zero disables gravity. |
| `layerGroup` | string | `Default` | `Default`, `Player`, `SceneCamera` | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| `timeScale` | number | `1` | 0…100 | Speed of this world clock, 1 is real time, 0 pauses (range 0..100). |
| `transparency` | number | `0` | 0…1 | 0 is opaque, 1 is invisible. |
| `width` | number | `640` | 1… | Creation only: width of the 2D plane in units until its window or view sizes it. |
| `height` | number | `360` | 1… | Creation only: height of the 2D plane in units until its window or view sizes it. |

Methods:

- `World2D:add(node, parent)` — Adds an already created UI node under a parent. Scenes create nodes with create instead.
- `World2D:advance(dt)` — A World2D with no scene to step it (billboards, windows, interface scenes): wall-time update, then its own physics, nodes and cameras by its own TimeScale, like the World3D node's `update` does for a nested World3D. Scenes call the three steps themselves instead.
- `World2D:bindBillboard(owner)` — Makes a BillboardUI or SurfaceUI the content root of this UI. Used by those nodes; scripts do not call it.
- `World2D:bindWorld(world)` — Registers this UI with the world it belongs to, so the world can draw and pick it. A UI cannot move to another world.
- `World2D:blocksWorldClick(x, y, onlyInteractable)` — Conservative visual UI rectangles block 3D taps even when disabled/decorative. With `onlyInteractable`, branches whose Interactable is off are ignored (they take no input).
- `World2D:buttonOf(node)` — The Button2D that makes `node` clickable: its own, or an ancestor's that includes its descendants (a Node2D, a physics body or a whole UI branch).
- `World2D:canInteract(node)` — Returns true when a pointer may reach the node: it and its ancestors are alive and visible and its layer is shown.
- `World2D:changed()` — Returns true when something in the UI changed since the last draw and needs a repaint.
- `World2D:contains(node, x, y)` — Returns true when the point x, y lies inside the laid-out rectangle of the node.
- `World2D:create(className, properties, parent)` — Creates a node of a class in this world: ui:create('Frame', { size = { 0, 100, 0, 40 } }, parent). Without a parent the node goes to the root of this world. This is the one way to create UI and 2D nodes.
- `World2D:createPhysics(options)` — Gives this World2D a Box2D physics world (options: gravity, meter and solver settings). A screen World2D can have one.
- `World2D:draw()` — Draws the whole UI of this world: lays it out when needed and paints every visible node.
- `World2D:drawCanvasGroup(n)` — Draws a CanvasGroup: its children are rendered together into one picture that is then faded and tinted as a whole.
- `World2D:drawNode(n, x, y)` — Draws one node and its children at x, y: background, own content, then descendants, with clipping and effects.
- `World2D:drawRaw(layoutReady)` — Draws the UI tree without the compositor passes (shader layers); layoutReady skips the layout step.
- `World2D:drawText(n)` — Draws the text of a label or button, resolving a localisation key first when the node has one.
- `World2D:fit(width, height)` — Fits the UI to a window of width x height: applies the safe area and the layout mode (Viewport or Canvas), then marks the layout dirty.
- `World2D:fontData(path)` — Resolves a font property such as 'shared://fonts/name' (extension optional) to file data.
- `World2D:groupBounds(n)` — Returns the bounding rectangle of a node group (a CanvasGroup and its descendants) in screen pixels.
- `World2D:hasAnimatedMaterial()` — Returns true when a visible node uses an animated material, so the UI must repaint every frame.
- `World2D:hit(x, y)` — Returns the topmost interactive node at the screen point x, y, or nil.
- `World2D:invalidate()` — Marks the layout dirty: it is recomputed before the next draw. Property setters call it; call it after changing nodes behind the engine's back.
- `World2D:invalidatePaint()` — Marks the picture dirty without a new layout, for changes that only affect painting (colour, transparency).
- `World2D:isWorking(node)` — Returns true when the node and its ancestors are enabled and their layer is shown, so the node takes part in input and materials.
- `World2D:labelButton(settings, parent)` — A clickable text: a Label with the default dark-blue button color and a Button2D inside. Connect `press`/`click` on the returned Label, or on its Button2D child (`node._button2D`).
- `World2D:layerVisible(node)` — Returns true when the layer group of the node is visible to the viewer of this UI. While a capture draws the UI (scene:capture, scene:record), `captureMask` keeps only its layers.
- `World2D:layout()` — Computes the position and size of every node when the layout is dirty. Drawing and picking call it; scripts rarely need to.
- `World2D:layoutOnce()` — Lays out at most once per frame unless something known changed (a vector write, a structural change: `epoch` and `revision`). The absolute getters use it, so reading the layout of many nodes costs one scan instead of one per call. A plain scalar write (`node.text = ...`) is seen by the next frame's scan, or at once with `ui:layout()`.
- `World2D:pointer(node, phase, x, y, id)` — Delivers a pointer phase ('press', 'release', 'move', 'cancel') for a node at x, y with a pointer id, up through its ancestors.
- `World2D:position(node)` — Returns the laid-out x, y of a node in screen pixels.
- `World2D:rasterFont(size, path)` — Returns the raster font for a size (pixels at the current density) and an optional font path, creating and caching it.
- `World2D:raycast(from, to, filter, out)` — Nearest hit of a segment against this world's bodies: `hit.node`, `hit.collider`, `hit.position`, `hit.normal`, `hit.fraction`; nil when nothing was hit.
- `World2D:release()` — Releases the physics world, the canvases and the caches this UI owns. Called when the world is destroyed.
- `World2D:remove(node)` — Destroys a node and refreshes the layout.
- `World2D:screenToWorld2D(x, y)` — Converts a screen point to a world point of this 2D world (Y up), through the current camera when there is one.
- `World2D:scrollBy(node, deltaY, deltaX)` — Scrolls a ScrollFrame by deltaY (and deltaX) pixels, clamped to its canvas. Stops a running glide.
- `World2D:set(node, values)` — Assigns several properties of a node at once, then refreshes the layout: ui:set(node, { visible = false, zIndex = 3 }).
- `World2D:setCurrentCamera(camera)` — Chooses the Camera2D that views this world; nil removes it. The camera must belong to this world.
- `World2D:setDensity(density)` — Sets the render density, the scale of the render resolution (0.25 to 4).
- `World2D:udim2(scaleX, offsetX, scaleY, offsetY)` — Creates a UDim2 value: scaleX, offsetX, scaleY, offsetY.
- `World2D:update(realDt, simulationDt)` — What runs in wall time (scrolling, video, nested viewports). The engine calls it every focused frame for the scene's own World2D, before the scene's `update`. `simulationDt` is the application delta that crosses into nested viewport worlds, which own their own World3D clock.
- `World2D:updateCameras()` — Camera follow, after the scene stepped the world: the 2D counterpart of World3D:updateCameras. Camera2D has no smoothing, so it needs no delta.
- `World2D:updateNodes(dt)` — The scene's per-frame step of this world, like World3D:updateNodes: the world's processed nodes and particles. `dt` is ALREADY scaled by the world's TimeScale (`scene.time:scaled(world2D)`). Call `physics:update(dt)` first so emitter poses are sampled after the bodies have advanced. The engine never steps a scene's physics, nodes or particles by itself.
- `World2D:updateScrolling(dt)` — Advances the kinetic scrolling of every moving ScrollFrame by dt seconds. Called by the world update.
- `World2D:validateParent(node, parent)` — Checks that a node may be placed under a parent (the parent must be alive and accept that class); an error names both.
- `World2D:wake(node)` — Scroll frames that still glide or spring back are stepped here until they settle.
- `World2D:wheel(x, y, deltaY, deltaX)` — Delivers a mouse wheel turn at x, y to the scrollable node under the pointer.
- `World2D:worldToScreen2D(x, y)` — Converts a world point of this 2D world (Y up) to a screen point, through the current camera when there is one.
