# Core nodes

Tree, container, worker and window nodes, plus the two world roots.


Node index: [Actor](#actor), [Folder](#folder), [Node](#node), [Root](#root), [StorageFolder](#storagefolder), [Window](#window), [World2D](#world2d)

### Actor

Runs a Lua script on worker threads in parallel with the game and exchanges messages with it.

Example from the source:

```lua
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

Methods:

- `Actor:broadcast(topic, data)`
- `Actor:getFallbackReason()` — Why the workers run on the main thread (nil when they are real threads).
- `Actor:getStats()` — Per worker state and queue depths, for profiling.
- `Actor:isRunning()`
- `Actor:isThreaded()` — False when the platform has no worker threads and the script runs on the main thread.
- `Actor:on(topic, handler)` — Handler for messages the workers send with Actor.send(topic, data): fn(data, workerIndex).
- `Actor:request(topic, data, callback, worker)` — callback(ok, result) runs on the main thread; `ok` is false when the handler failed or is missing.
- `Actor:send(topic, data, worker)`
- `Actor:start(source)` — Starts the worker threads. `source` (Lua text) replaces the file named by `script`. Extra options: `args` (plain table every worker gets as Actor.args), `modules` ({ moduleName = filePath }): modules the script may require, read here so archives work.  The node tree also calls start() once on the first update (the common node lifecycle hook). Without `source` that call must not restart workers that autoStart already launched: a restart would drop every request issued before the first frame.
- `Actor:stop(joinMs)`
- `Actor:update()`

### Folder

Organisational container. It has no transform and draws nothing; use it to group nodes.

Base class and inherited properties: [Node](core.md#node).

### Node

Base class of everything in the tree: a name, a parent, ordered children, signals, tags, attributes and the enabled/visible flags.

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `name` | string | `Node` | — | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| `visible` | boolean | — | — | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| `enabled` | boolean | — | — | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| `replicated` | boolean | `false` | — | Whether the node is sent to clients by `katsa.net` replication. |

Methods:

- `Node:addTag(tag)`
- `Node:attachment(properties)`
- `Node:attributeView()` — A table whose fields read and write the attributes (for editors that expect a container).
- `Node:clone(properties, parent)` — Deep copy of this node and its descendants; `properties` overrides the copy's fields (for example { Name = 'Copy' }) and `parent` defaults to this node's parent.
- `Node:connect(event, callback)`
- `Node:create(className, properties)` — Creates a node as a child of this one and returns the child, so calls chain: `mesh:create('Decal', {...})`. The nearest World3D/World2D above builds it.
- `Node:destroy()`
- `Node:emit(event)`
- `Node:find(nameOrFilter, recursive)` — `find(name)` / `find(path)`, or `find({ name, className, tag })` with the same filter as findAll (first match): direct children only. With `recursive` the first step is searched in the whole subtree (depth first) and the rest follows child by child.
- `Node:findAll(filter, recursive)`
- `Node:findAncestor(filter)` — The nearest ancestor with this name, or matching a filter table like findAll's (`{ className = 'World3D' }`, `{ tag = 'Level' }`, `{ name = 'Map' }`).
- `Node:getAttribute(name, default)`
- `Node:getAttributeNames()` — Names in a stable order (empty node slots included), for editors.
- `Node:getAttributes()` — A fresh { name = value } table of the live attributes.
- `Node:getChildren()`
- `Node:getDescendants()`
- `Node:getFullName(relativeTo)` — The path from the top node (or from `relativeTo`, which must be an ancestor) to this node: `node:getFullName(root)` can be given back to `root:find`.
- `Node:getTags()`
- `Node:hasConnections(event)` — Whether the event has at least one live connection (UI hit-testing treats such nodes as input targets).
- `Node:hasTag(tag)`
- `Node:isA(className)`
- `Node:isAttributeReference(name)` — True when the attribute holds (or is reserved for) a node reference.
- `Node:isDescendantOf(other)`
- `Node:isStored()` — True inside ReplicatedStorage/ServerStorage: stored nodes are templates; they are hidden (the containers are invisible) and own no active physics body.
- `Node:onAttributeChanged(name, callback)`
- `Node:onDestroy(callback)`
- `Node:own(resource)`
- `Node:removeTag(tag)`
- `Node:setAttribute(name, value)`
- `Node:setAttributeReference(name, node)`
- `Node:setParent(parent)`
- `Node:setProcess(enabled)`
- `Node:trackConnection(connection)`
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
tools:connect('closed', function() print('tools closed') end)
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
| `contentAspect` | string | `keep` | `ignore`, `keep`, `keepWidth`, `keepHeight`, `expand` | What happens when the shape of the area differs from the base size: ignore distorts, keep adds bars, keepWidth/keepHeight keep one side and show more of the other, expand grows both. *Shown when `contentMode` is one of `canvasItems`, `viewport`.* |
| `contentDisplayScale` | boolean | `false` | — | Keep the display scale (Windows display scaling) for the layout of the content, as an ordinary window does; off makes the units of the content its own. *Shown when `contentMode` is one of `canvasItems`, `viewport`.* |
| `contentFactor` | number | `1` | 0.1…16 | Zooms the content: the game sees a size divided by it (disabled mode: one unit is this many pixels). |
| `contentFilter` | string | `nearest` | `nearest`, `linear` | How the picture is scaled into the window (viewport mode). *Shown when `contentMode` = `viewport`.* |
| `contentHeight` | number | `0` | 0… | Base height of the game (see contentWidth). |
| `contentLayoutScale` | number | `1` | 0.01…16 | Multiplies the scale of the UI layout inside the content: the UI is laid out in size / this units. Use 1 / pixelation to keep a full-size layout in a coarse picture. Not the same as uiScale, which makes the window UI larger on screen. *Shown when `contentMode` is one of `canvasItems`, `viewport`.* |
| `contentMode` | string | `disabled` | `disabled`, `canvasItems`, `viewport` | disabled: no stretching; canvasItems: the base size is stretched and drawn at the window resolution (sharp); viewport: the game is drawn at the base size and that picture is scaled (pixel art). |
| `contentScaleMode` | string | `fractional` | `fractional`, `integer` | integer rounds the scale down so every pixel is the same size. *Shown when `contentMode` is one of `canvasItems`, `viewport`.* |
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
- `Window:update(dt)`
- `Window.view(window)` — A node for a window that already exists (the main window, one made from code): shows and edits it, never creates or closes it. Not part of any world; the editor's Explorer keeps these.

### World2D

A 2D world: owns the UI/Node2D tree, an optional Physics2D, a Camera2D and one Environment.

Base class and inherited properties: [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `currentCamera` | node | — | — | The camera that renders this world. |
| `gravity` | number | `627.84` | 0… | Acceleration magnitude in world units per second squared. |
| `gravityDirection` | vector2 | `{0, -1}` | — | World-space direction; normalized by the solver. Zero disables gravity. |
| `layerGroup` | string | `Default` | `Default`, `Player`, `SceneCamera` | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| `timeScale` | number | `1` | 0…100 | Speed of this world clock, 1 is real time, 0 pauses (range 0..100). |
| `transparency` | number | `0` | 0…1 | 0 is opaque, 1 is invisible. |

Methods:

- `World2D:add(node, parent)`
- `World2D:advance(dt)` — For a World2D with no scene to step it (billboards, windows, interface scenes): the wall-time update, then its own physics, nodes and cameras by its own TimeScale.
- `World2D:bindBillboard(owner)`
- `World2D:bindWorld(world)`
- `World2D:blocksWorldClick(x, y, onlyInteractable)`
- `World2D.buttonOf(node)`
- `World2D.canInteract(node)`
- `World2D:canvasGroup(settings, parent)`
- `World2D:changed()`
- `World2D:container(settings, parent)`
- `World2D.contains(node, x, y)`
- `World2D:create(className, properties, parent)`
- `World2D:createPhysics(options)`
- `World2D:draw()`
- `World2D:drawCanvasGroup(n)`
- `World2D:drawNode(n, x, y)`
- `World2D:drawRaw(layoutReady)`
- `World2D:drawText(n)`
- `World2D:fit(width, height)`
- `World2D:fontData(path)` — Resolves a font property such as 'shared://fonts/name' (extension optional) to file data.
- `World2D:groupBounds(n)`
- `World2D:hasAnimatedMaterial()`
- `World2D:hit(x, y)`
- `World2D:image(settings, parent)`
- `World2D:invalidate()`
- `World2D:invalidatePaint()`
- `World2D.isWorking(node)`
- `World2D:labelButton(settings, parent)` — A clickable text: a Label with the theme's button look and a Button2D inside. Connect `press`/`click` on the returned Label, or on its Button2D child (`node._button2D`).
- `World2D:layerVisible(node)`
- `World2D:layout()`
- `World2D:layoutOnce()`
- `World2D.newBillboard(world, settings)`
- `World2D:pointer(node, phase, x, y, id)`
- `World2D:position(node)`
- `World2D:rasterFont(size, path)`
- `World2D:raycast(from, to, filter, out)` — Nearest hit of a segment against this world's bodies: `hit.node`, `hit.collider`, `hit.position`, `hit.normal`, `hit.fraction`; nil when nothing was hit.
- `World2D:release()`
- `World2D:remove(node)`
- `World2D:screenToWorld2D(x, y)`
- `World2D:scroll(settings, parent)`
- `World2D:scrollBy(node, deltaY, deltaX)`
- `World2D:set(node, values)`
- `World2D:setCamera2D(camera)`
- `World2D:setCurrentCamera(camera)`
- `World2D:setDensity(density)`
- `World2D:slider(settings, parent)`
- `World2D:text(settings, parent)`
- `World2D.udim2(scaleX, offsetX, scaleY, offsetY)`
- `World2D:update(realDt, simulationDt)` — The wall-time part of a frame (scrolling, video, nested viewports); the engine calls it for the scene's own World2D.
- `World2D:updateCameras()` — Camera follow after the scene stepped the world; the engine calls it after the scene's `update`, like `World3D:updateCameras`.
- `World2D:updateNodes(dt)` — The scene's per-frame step of the world's processed nodes and particles; `dt` is scaled by the world TimeScale (`scene.time:scaled(world2D)`); step `world2D.physics:update(dt)` first.
- `World2D:updateScrolling(dt)`
- `World2D:validateParent(node, parent)`
- `World2D:video(settings, parent)`
- `World2D:wake(node)` — Scroll frames that still glide or spring back are stepped here until they settle.
- `World2D:wheel(x, y, deltaY, deltaX)`
- `World2D:worldToScreen2D(x, y)`

<!-- book:nav -->
---
**Katsa book** · chapter 11, Node reference · page 2 of 13

[← Node reference](README.md) · [Contents](../../book/README.md) · [Spatial nodes and cameras →](spatial.md)
<!-- /book:nav -->
