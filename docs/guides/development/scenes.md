# Scene authoring

Each scene is a self-contained folder. Its code, UI, custom nodes and systems
live together; a scene does not delegate its implementation to another scene
or a shared full-scene factory. Shared engine services remain in `source/engine`.

```text
game/scenes/exampleScene/
    conf.lua          engine configuration
    menu-settings.lua     id, title, category, tags (read by menus and launchers)
    main.lua
    assets/
        models/
        textures/
        audio/
        shaders/
        fonts/
    nodes/
    systems/
    scripts/
        content.lua
        builders/
        behaviors/
        lighting/
        animation/
        data/
        catalog/
        ui/
            interface.lua
            panels/
            previews/
            examples/
            world/
```

The assets, nodes, systems and scripts categories, scripts/ui, and the listed
asset subdirectories are required,
including unused ones. Other helper subcategories are created only when needed.
Project and scene packers write directory entries explicitly, so empty categories
survive ZIP/.katsa, TAR and supported 7z packaging without marker files. Category and module
names are case-sensitive and follow the existing lower camel case convention.
`init.lua` is not a scene entry point.

The required categories above are mandatory. Other internal script/UI subcategories
are created only when used; do not add empty categories for every possible feature.
`content.lua` is the scene composition entry, not a container for unrelated helpers.
Keep the rest of `scripts/` organized by responsibility:

| Category | Content |
| --- | --- |
| `scripts/builders/` | Level, object and rig construction |
| `scripts/behaviors/` | Scene behavior and abilities used by systems/content |
| `scripts/lighting/` | Directional lighting setup and day/night behavior |
| `scripts/animation/` | Scene-specific clips and animation helpers |
| `scripts/data/` | Declarative scene layouts and other authored data |
| `scripts/catalog/` | Example catalog routing and sample helpers |

`scripts/ui/interface.lua` builds a gameplay interface; camera-free interfaces use
`scripts/ui/controller.lua` as their state/controller entry. Additional UI modules go beneath scripts/ui,
under `panels`, `previews`, `examples` or `world` according to their purpose.
`systems/` retains direct executable modules because the visible `main.lua` loop
loads them. Helpers used by those modules belong under categorized `scripts/`.

## The scene host and its modules

Every scene runs on one class, `source/engine/scenes/runtime/host.lua`. The host owns the world,
renderer, camera, UI, input routing, audio, clock and teardown; the scene's `create` returns its
state and gameplay lives there. Everything optional (tool bar, pause menu, touch controls, the
Console overlay) is a module installed from a list. The list is, in order of priority: the runtime's
`options.modules` (the project's `game/runtime/application.lua` passes `game/runtime/modules.lua`),
the scene's `modules = { ... }` in `conf.lua`, then the engine default
`{ '@plugins', 'source.engine.debug.console.overlay' }`. A module is a table returned by
`install(scene)`; it implements the hooks it cares about, and `'@plugins'` stands for the scene
modules of the enabled plugins (see [plugins](plugins.md)).

| Hook | When |
| --- | --- |
| `created`, `ready`, `presentation` | after `create`; `presentation` once (`scene:preparePresentation()` brings it forward) |
| `update(dt)`, `beforeUpdate(dt)`, `afterUpdate(dt)` | every frame: before input, before the scene update, after the cameras |
| `afterRender`, `beforeUI`, `afterUI`, `resize`, `pause`, `exit`, `release` | draw and lifecycle (`afterRender`: right after the 3D pass, only in frames that render) |
| `keypressed`, `pointerpressed`, `pointermoved`, `textinput`, `wheelmoved`, `gamepadpressed`, `blocksInput` | consumed: the first module that returns `true` stops the event, before the input system |
| `keyUnhandled`, `wheelUnhandled` | the input system or the UI did not take the key or wheel |
| `keyreleased`, `mousebutton`, `pointerreleased`, `pointercancelled` | notifications |

The scene state may implement `pointerpressed`, `pointermoved`, `pointerreleased` and
`wheelmoved` itself. The host lays the UI out over the viewport with Roblox UDim2 semantics: Offset
is always real pixels, Scale is a fraction of the parent, `anchorPoint` is 0..1. Elements that hug a
right/bottom edge or the centre use Scale + Offset + `anchorPoint`; text that must fit its box sets
`textScaled = true` (and `maxTextSize`) on the node.

## Starting a game

Set `startScene` in the project's `conf.lua` to a scene ID, project-relative scene directory or
archive; a game can start directly in its own scene without any selector. Every folder with a
`conf.lua` and `main.lua` inside the project's scenes folder is a scene and is known by its id
(the folder name, or `id` in its `menu-settings.lua`); a direct folder/archive path needs no id.
Menu metadata comes from each scene's `menu-settings.lua`. The scene host is `source/engine/scenes/runtime/host.lua` (see below).
Camera-free menu/catalog scenes run on it with their own short module list: without a
camera the host skips the 3D pass and draws only the UI. A state that has `canReuseWindowFrame()`
lets a static menu present the last image while nothing changed.

```text
katsa <project> --scene exampleScene
katsa <project> --scene game/scenes/exampleScene
katsa <project> --scene-package dist/exampleScene.zip
katsa path/to/exampleScene
```

## Settings

```lua
-- conf.lua: what the engine needs to know before the scene runs (see docs/book/conf.md)
return {
    version = '1.0.9a',
    nodes = { 'bouncePad' },
    plugins = { pathfinding = true },
}
```

Everything else is code in `main.lua` / `scripts/content.lua`, where the scene builds its world:

```lua
-- fragment
function Scene.create(scene, context)
    -- The engine makes no camera: a scene that shows 3D creates one like any node.
    local world3D = scene.root:find('World3D')
    world3D.currentCamera = world3D:create('Camera3D', { position = { 0, 20, -60 } })
    scene.resources:define('portrait', 'scene://textures/portrait.jpg')
    world3D:configure({ ambient = { 120, 120, 135 } })
    scene:createPhysics3D({ backend = 'jolt', unitsPerMeter = 20 })
    ...
end
```

**Cameras are nodes.** A scene gets no camera by itself. It creates a `Camera3D` with `create` like any
other node and makes it the current one with `World3D.currentCamera` (also the inspector field of the
World3D node); creating a camera never activates it. `scene.camera` is only another name for the
current camera: it is `nil` when the scene has none and it is read-only. A scene without a camera
(a menu, a 2D game, a tile editor) skips the whole 3D pass (sky, lights, shadows, culling) and draws
just its UI, so it pays nothing for 3D, and the joystick and UP/DOWN buttons that steer a 3D camera
stay hidden. Code that reads `scene.camera` must check for `nil`.

`menu-settings.lua` (optional) holds the launcher metadata and nothing else; `id` defaults to the folder
name, and naming `id`, `category`, `tags` or `description` in `conf.lua` is an error. Read it
from code as `scene.package.menu` (`scene.package.id` is the resolved id):

```lua
return { id = 'multiplayerCars', title = 'Multiplayer cars', category = 'Multiplayer', tags = { 'game', 'network' } }
```

Scene tags: `tags = { 'physics', '2d', 'game' }` in `menu-settings.lua` lists lowercase tags. The menu shows
them under each scene title and filters by them: the search box matches title, id and tag words, and the
Tags chooser keeps the scenes that have every selected tag. A scene without `tags` shows its old `category`
as its only tag. Filtering lives in `game/sceneTags.lua`.

The category folders are a convention, not a requirement (empty folders are lost by Git and GitHub ZIPs); `main.lua` must export the three lifecycle hooks `create`, `update` and `destroy` (`focus` and `draw` are optional).

`version` (optional) is the engine version the scene was made for, written like `Version.release` in
`source/engine/core/version.lua` (now `1.0.9a`: `MAJOR.MINOR.PATCH` plus `a` alpha, `b` beta or `rc`;
no letter is stable). The loader compares it with the running engine (`Version.check`): any
difference, older or newer, writes a console warning about possible incompatibility, and
`package.compatibility` holds `{ status, message, declared }` (`same`, `older`, `newer`, `unknown`)
for a launcher to show. A scene without `version` is silent. Projects declare the same in
its `conf.lua` (`version`), checked once at startup. A mismatch never blocks loading.
The engine's own number is `Version.release` in `source/engine/core/version.lua`.

`scene:createPhysics3D(options)` merges the options you pass with the explicit launch options.
`physicsBackend` overrides `options.backend`; `auto` uses the engine default with normal
fallback. Stats reports the actual solver.

## main.lua lifecycle

`main.lua` exports a named module containing exactly these hooks:

| Hook | Responsibility |
| --- | --- |
| `create(scene, context)` | Construct and return state; call private builders; discover and register systems |
| `update(state, dt)` | Every frame, also without the window focus: dispatch the phases of `scene.systems` and decide what runs unfocused |
| `destroy(state)` | Release systems and scene-specific state |
| `focus(state, focused)` | Optional: the window gained or lost focus (see [Window focus](focus.md)) |
| `draw(state)` | Optional: own drawing between the 3D scene and the UI |

`update3D` and `update2D` are no longer hooks: they are *phases of the systems* (`systems:update3D(dt)`,
`systems:update2D(dt)`) that `update` dispatches. The full description of one frame, `scene.time` and
the clocks of the 2D and 3D worlds is in [The frame loop and frame times](frameLoop.md).

Use the working `game/scenes/physics/main.lua` as a starting point. It calls
`scripts.content.new(scene)` for construction, `scene:preparePresentation()` for
common presentation setup, then `scripts.ui.interface.create(state)`. You can call any
additional private builders directly from `create`; do not add `buildUI` or other
public helper hooks to `main.lua`. Builders belong in categorized `scripts` modules, including `scripts/ui`.

A gameplay host supplies `world`, `camera`, `resources`, `audio`, `ui`, `systems`,
`settings` and `package`. The instance returned by `create` becomes `scene.demo`.

The gameplay frame order is: the engine updates the World2D (HUD, scrolling, 2D physics unless the scene
steps it) and the billboard UI, then input, then the scene's `update`, then cameras and audio, then
rendering. `main.lua` only dispatches to `systems`; `scene.time` holds the frame times (see
[The frame loop and frame times](frameLoop.md)).

The example `systems/simulation.lua` owns the existing content update and world
update. Physics already has an internal fixed-step accumulator: do not add a
second fixed-step loop or update the same physics/world service again in another
hook. Interface scenes dispatch the same hooks through their own main module.

## Systems controlled by scene code

The file enumeration and registration loop is visible inside each scene's
`main.lua`, not hidden in a shared loader. It scans direct `.lua` files in
`systems/` once during creation, sorts by configured order and then filename,
loads their modules and calls `create(state, scene, context, settings)`.

```lua
local systemSettings = {
    simulation = { order = 10, enabled = true },
    movement = { order = 20, enabled = true },
    ambientAudio = { order = 30, enabled = false },
}
```

Unlisted files default to order 100 and enabled. A missing `order` also defaults
to 100; extra settings fields are passed as the fourth constructor argument. Non-Lua files and
subdirectories are ignored. Put helper modules under `scripts`, not `systems`; every direct Lua file
in `systems` must export `create` and return its own instance. Configure, filter
or replace the loop directly in your scene when its loading policy differs.

```lua
local Movement = {}
Movement.__index = Movement

function Movement.create(state, scene, context, settings)
    return setmetatable({ state = state, scene = scene }, Movement)
end

function Movement:update3D(dt)
    -- Update this system's gameplay here. The simulation system owns world stepping.
end

return Movement
```

Instances may provide `start(owner)`, `update(dt)`, `update3D(dt)`,
`update2D(dt)` and `release()`. Each update phase preserves registration
order. `start` runs once when first enabled. Disabled systems receive neither
`start` nor updates, but their module and constructor are still loaded so they can
be enabled later; keep side effects in `start` when startup must be deferred.
To prevent a module from loading at all, filter it in the local registration loop.

```lua
scene.systems:setEnabled('movement', false)
scene.systems:setEnabled('movement', true)
local active = scene.systems:isEnabled('movement')
```

All registered instances, including disabled ones, release in reverse order
before world teardown. Registration belongs outside update callbacks. Use
SceneManager's deferred transitions from physics contact/query callbacks.

## The scene object, its root and its world

Scene scripts get the running scene as `scene` (`context.scene`, `self` in a system). Start from
`scene.root`, a `Root` node that holds everything as ordinary nodes, like `game` in Roblox:

```
Game                      scene.root
├─ World3D                the main 3D world (a node like any other)
│  ├─ Map, Player ...     what the scene creates
│  └─ World2D             the screen UI (`scene.root:find('World3D/World2D')`)
├─ ReplicatedStorage      always there; its content replicates
└─ ServerStorage          there in single-player and on a server; a client of a remote server has none
```

```lua
local house = scene.root:find('World3D/Map/House')   -- nil when a step is missing
local stored = scene.root:find('ServerStorage/Maps')
scene.root:find('World3D'):create('Mesh3D', { name = 'Box' })
```

### Finding nodes by path

`find` takes a name or a path of child names separated by `/` (every step is a direct child), on any node. The path is matched against the real children, so names that contain `/` need no escaping; when several slashes follow each other, the last one separates the steps:

```lua
node:find('House')                      -- a direct child
node:find('Map/House')                  -- a path
node:find('House', true)                -- anywhere below
node:find('Map/House', true)            -- the first step anywhere below, the rest child by child
node:find('World3D/Map/Test/odd')       -- a node named "Test/odd": a slash in a name is written as it is
node:find('Slashed//after')             -- "Slashed/" then "after": the last slash separates the steps
```

Helpers that go with it:

| Method | What it does |
| --- | --- |
| `node:findAncestor(name)` / `findAncestor({ className = 'World3D' })` | the nearest ancestor by name or by a `name`/`className`/`tag` filter |
| `node:isDescendantOf(other)` | whether `other` is above the node |
| `node:getFullName([ancestor])` | the node's path from the top (or from `ancestor`), the inverse of `find`: `ancestor:find(node:getFullName(ancestor)) == node` |
| `node:waitFor(path, callback)` | calls `callback(node)` at once if the path exists, otherwise as soon as a node that completes it is added; returns a handle (`handle.done`, `handle:cancel()`) |

```lua
-- a client waits for the server's map to arrive, then uses it
scene.root:waitFor('World3D/Map', function(map)
    print('map ready', map:find('House'))
end)
```

`waitFor` has no timeout (the engine has no wait clock for scripts); cancel the handle yourself.

A nested `World3D` (inside a `ViewportFrame`) is the same kind of node: its descendants are its own inner world, and `node:create` / `node:find` on it work as on the main one.

Scripts reach the worlds through the nodes: there is no `scene.ui` and no `world.root`. The world
node is `scene.root:find({ className = 'World3D' })` and the main UI is
`scene.root:find('World3D/World2D')`; a script keeps them in locals
(`local world3D = scene.root:find({ className = 'World3D' })`). The `World3D` node creates children
(`world3D:create`), steps them (`world3D:updateNodes(dt)`), and exposes `environment`, `resources`, `physics`, `registerNodeType`,
`prefabs`, `byName`, `lights`, `particles`, `shaderLayers`, `layerGroups`, `configure`,
`setCurrentCamera` and `setInteractionSource`. Any node can create children too:
`world3D:create('Mesh3D', {...}):create('Decal', {...})`. `scene.world` is the engine's internal
runtime service of the main world (and the prefab-scoped one inside prefab scripts); scene code
does not need it.

<details><summary>Fields and methods of `scene`<br>
</summary>

| Field | What it is |
| --- | --- |
| `root` | the `Root` node described above |
| `world` | internal world service; use the `World3D` node (see above) |
| `camera` | the default 3D camera |
| `physics`, `audio`, `resources`, `renderer` | services owned by the scene |
| `settings`, `package` | the scene's `conf.lua` and archive/folder package |
| `demo` | what the scene's `create` returned |

Lifecycle: `load`, `enter`, `exit`, `pause`, `resume`, `release`; frame: `update(dt, realDt)`,
`draw`; input: `pointerpressed/moved/released`, `keypressed/keyreleased`, `textinput`,
`wheelmoved`, `gamepadpressed/released`.

</details>

## Private module imports

`context:require('scripts.content')` imports from the current scene root.
Inside a private module, `require('scene.scripts.builders.object')` imports another private
module through the same package context. Its cache is local to that package
instance, so archived scenes do not accidentally resolve builtin scene files.
Engine modules use ordinary `require('source.engine...')`. Circular private
imports raise an error. Avoid hardcoded builtin scene paths in portable content.

## Custom nodes

Keep nodes used only by one scene under that scene's `nodes/`. For example,
`nightPlayer/nodes` owns `BouncePad` and `SceneButton`; `nodes/nodes` owns
`OrbitNode`. They are registered per world and do not enter the global engine
registry. Reusable engine node types remain in `source/engine/nodes`.

`settings.nodes = { 'bouncePad' }` loads `nodes/bouncePad.lua` before creation:

```lua
local BouncePad = { base = 'Mesh3D' }

function BouncePad.register(world)
    return world:registerNodeType('BouncePad', BouncePad)
end

return BouncePad
```

A definition can instead return a plain node definition; its filename becomes the
type name. Identical private names remain isolated between worlds. Engine classes
cannot be replaced by scene definitions.

### Folder nodes

A large node can be a folder. `settings.nodes = { 'vehicle' }` loads `nodes/vehicle.lua`, or, when
that file does not exist, `nodes/vehicle/init.lua`. `init.lua` assembles the node from sibling
modules that it loads with `require('scene.nodes.vehicle.model')` (any `scene.` module name works
from every file of the scene, and parts share the package's module cache):

```text
nodes/vehicle/
  init.lua          -- the node definition (base, properties, initialize, register)
  model.lua         -- deterministic driving, suspension, nitro, seats
  collision.lua     -- obstacle and car-versus-car response
  deformation.lua   -- replicable body dents
```

`multiplayerCars/nodes/vehicle` is the reference. Parts that do not touch the engine are plain Lua,
so tests can load them without a window (`validation/tests/katsa/sceneRequire.lua`).

## Assets and Image properties

`scene://` resolves from the current scene's `assets/`; `shared://` resolves from
the engine's `assets` first, then the project's `sharedAssets` folders (see
[conf.lua](../../book/conf.md)). Ordinary project-relative paths and aliases from
`scene.resources:define` remain supported. Images, models,
shaders and audio share these namespaces.

```lua
scene.root:find('World3D/World2D'):create('ImageRect', { image = 'shared://audio/ui/click.jpg', size = { 0, 64, 0, 64 } })
scene.audio:play('shared://audio/ui/click.wav')
scene.resources:image('portrait')
```

The image example requires an actual image at `assets/audio/ui/click.jpg`;
directory names do not determine resource type. Normalization handles separators
and `.`; `..` cannot escape a namespace. Unknown schemes and absolute asset paths
are rejected. GLTF/OBJ/MTL sidecars remain relative to the model: package them
together. Shared resources deduplicate by canonical path and import/sampler
settings; mutable model poses stay instance-owned. Resource scopes retain archive
mounts until the final lease is released.

## Scene and game archives

```text
python tools/build/packageScene.py game/scenes/exampleScene dist/exampleScene.zip
python tools/build/packageProject.py --output dist
```

Supported scene formats: ZIP, `.katsa`, USTAR TAR, TAR.GZ, TGZ
and 7z. Prefer ZIP for distribution. 7z supports stored, LZMA and LZMA2 data; other
formats are not supported. RAR is not portable supported input. TAR permits
regular USTAR files/directories, not links or PAX/GNU extensions.

Keep one scene root at archive root or inside one enclosing folder. Preserve
case and ordinary relative paths without an extra `./` prefix. Shared assets
come from the host project. Runtime accepts VFS-relative archive paths, external
absolute archive paths or FileData; folders are project/save-relative VFS paths.
Dropping a scene archive onto the window loads it. Scene Lua is trusted game code.

Complete game archives contain root `main.lua`, `conf.lua`, `source`, `assets`
and `vendor`. The runtime reads game ZIP/.katsa directly. For other supported formats or
a ZIP with an enclosing project folder, use the launcher:

```text
python tools/run/runProject.py --katsa katsa Game.tar.gz
```

It repacks into a temporary `.katsa` and removes it after exit. 7z packaging and
launching use bsdtar, included with current Windows. Python is only required for
these developer tools, not runtime scene loading.

## Choosing scripts or systems

`scripts` modules are imported/called explicitly; the folder contains content
builders, helpers, data and the UI code category. `systems` modules participate
in automatic scene-owned startup/update/release dispatch. A folder name alone
does not turn helper code into a scheduled system. UI construction/controllers
belong in scripts/ui; an optional dedicated UI behavior system can use them.
See [node authoring](nodeAuthoring.md) for node hooks versus scene/system hooks.

## Switching, stacking and freezing scenes

`manager:switch(factory, ...)` creates a scene, shows it alone and releases every older scene
(stop and play). `push`/`pop` stack a scene on top of another: the lower scene is paused through
its optional `pause()`/`resume()` and still drawn. To leave a scene without losing it, freeze it:

```lua
-- In the hub scene: open a mini-game; the hub is put aside with its world, physics and state.
self.manager:freeze('hub', MiniGame.new, level)

-- In the mini-game: go back. The mini-game is released, the hub continues where it was.
self.manager:thaw('hub')
```

- `manager:freeze(key, factory, ...)` creates the new scene first (when that fails nothing changes),
  shows it alone and keeps the scenes shown until now under `key`. A frozen scene is not updated,
  not drawn and gets no events; its input is reset and its audio scope is paused. It keeps all of its
  memory (world, physics, resources), and no `jit.flush` happens, so a switch back is instant.
- `manager:thaw(key, { freeze = otherKey })` shows the frozen scenes again and releases the scenes
  shown now. With `freeze` they are frozen under `otherKey` instead, so two scenes can take turns
  (hub and mini-game, a game and a map) without ever being reloaded.
- `manager:drop(key)` releases a frozen scene for good; `manager:isFrozen(key)` and
  `manager:getFrozen(key)` ask; releasing the manager releases every frozen scene.
- A scene may define `suspend()` and `resume()` (stop a timer, hide a cursor ...). `scene.suspended`
  is true while it is frozen. A scene may call `freeze` or `thaw` from its own update or events: the
  transition runs right after them.
- Frozen scenes cost memory, not time: keep few of them, and `drop` what will not come back.

## Pause menu

`game/runtime/pauseMenu.lua` is the Esc menu as a module. `Game` attaches it to every scene by
default; a scene's `main.lua` can call `require('game.runtime.pauseMenu').attach(scene, true)`
to override it. Opening sets the time scale to 0 and closing restores the previous value; with
`keepTime = true` the time scale is never touched (hosted multiplayer keeps simulating). The menu is an
overlay inside the scene, not a separate scene, so the scene keeps updating underneath.

## Relative requires

A module can name files next to it instead of spelling the whole path, so folders can move without
editing the requires inside them:

```lua
local Heap = require('./heap')              -- same folder: heap.lua (or heap/init.lua)
local Path = require('../path')             -- one folder up
local Grid = require('../../grid.cells')    -- two folders up, then grid/cells.lua
local Nav = require('./nodes.navMap3D')       -- subfolder: nodes/navMap3D.lua
```

- `./` is the folder of the calling file, each `../` goes one folder up; the remainder is an
  ordinary dotted name. A slash works wherever a dot does (`./scripts/test/script` is `./scripts.test.script`, `require('scene/scripts/x')` is `require('scene.scripts.x')`). Use absolute `source.*` names for modules more than two folders away.
- Inside a scene the base is the scene root (the same tree `require('scene.…')` addresses), so a
  scene stays valid wherever it is packed. Engine modules are still required absolutely.
- Put relative requires at the top of the file. A relative name finds its caller with `debug.getinfo` on every call, so inside functions that run often use the absolute name (`source.…`, or `scene.…` in a scene).
- The caller is found from its file, so never tail-call it: write `return (require('./part'))`.
- Plugin manifests use the same form for their modules (`nodes = { NavMap3D = './nodes.navMap3D' }`),
  relative to the plugin folder.
- Implementation: `source/katsa/core/native/relativeRequire.lua`, installed over `require` by the host
  boot and by the standalone katsa test runner.


## Hearing of a resize

`scene:onResize(function(width, height) ... end)` runs the callback whenever the scene is resized,
after its 2D layer was fitted (so `ui.width` and `ui.height` are already the new size). It lives
as long as the scene; the function it returns takes the callback out earlier. Use it for anything
that depends on the screen size, such as the physics bounds of `appShowcase`, instead of comparing
the size every frame.

<!-- book:nav -->
---
**Katsa book** · chapter 2, Scenes and nodes · page 1 of 8

[← Project architecture](../../architecture.md) · [Contents](../../book/README.md) · [Nodes, hierarchy and lifecycle →](nodeLifecycle.md)
<!-- /book:nav -->
