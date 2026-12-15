# Scenes: host, lifecycle, systems, modules, time

Sources: `source/engine/scenes/runtime/*.lua`, `scenes/package/*.lua`, `core/loop/sceneTime.lua`.

## What a scene is

A scene is a folder (or archive) with `main.lua`; `conf.lua` (settings table) and `menu-settings.lua`
(launcher metadata: `id`, `category`, `tags`, `description`) are optional. The id is
`menu-settings.id` or the folder name (letters, digits, `_`, `-`). Everything under `assets/` is the
scene's own assets (`scene://`); `assets/` of the project is `shared://`.

`main.lua` returns a table with `create(scene, context)` (must return the state table), and the
optional hooks `update(state, dt)`, `destroy(state)`, `focus(state, focused)`, `draw(state)`.
`context` is the scene package: `context:require('scripts.x')`, `context.root` (folder),
`context.settings` (conf.lua), `context.id`. Modules are required by dotted names from the scene root
(`context:require('scripts.content')`, or `require('scene.scripts.content')` anywhere inside the
scene); `./part` and `../part` are relative to the calling file. A folder module is `name/init.lua`.
Slashes in require names are accepted and mean the same as dots (`require('scene/scripts/x')` is `require('scene.scripts.x')`; both load one module); the manual writes dots.

The server entry of a scene is the module named by `conf.lua` `server` (used by `--server`).
Legacy: `Loader.create` still accepts a `main` with `new(scene, context)` + `buildUI` (marked in the
code as "earlier scene archives"): breaks the no-shims rule, see findings F-3.

## conf.lua keys the engine reads

`version` (engine version the scene was made for; a mismatch is reported, not fatal), `plugins`
(`{ name = true }`), `nodes` (names of `nodes/<name>.lua` custom node classes), `input` (InputMap
action definitions added when the scene starts and removed when it ends), `modules` (list of scene
module paths replacing the default `{ '@plugins', 'source.engine.debug.console.overlay' }`),
`server`, `frameRateLimit`, `console`, `gravity`/`gravityDirection` (removed: error), plus the
removed keys listed in `scenes/package/layout.lua` (REMOVED_KEYS) which raise an error naming the
replacement. `id/category/tags/description` in conf.lua raise an error (they belong in
menu-settings.lua).

## The scene object (`scene` in `create`)

Fields: `manager`, `data`, `package`, `settings`, `time`, `focused`, `world` (internal runtime world:
do not use from scenes, use `scene.root:find({ className = 'World3D' })`), `root` (the `Root` node,
parent of the main World3D and the two storage containers), `resources`, `audio`, `input`,
`systems`, `renderer`, `physics3D` (after `createPhysics3D`), `camera` (read-only: the current
Camera3D of the world; set `World3D.currentCamera`), `clearColor` (background when no 3D camera:
`{r,g,b,a}`), `showStats`, `moduleList`/`moduleMap`.

Methods: `createPhysics3D(options)` (once per scene; options merged with the runtime's
`options.physics`; `backend` jolt|oimo|auto), `createPhysics2D(options, ui)`,
`preparePresentation()` (modules attach their UI; the host calls it after `create`, a scene whose
own UI must come first calls it itself), `module(name)`, `onResize(callback)` (returns an
unsubscribe function), `emit(hook, ...)`, `consume(hook, ...)`.

## Frame order (Host:update)

`ToolKey.poll` → `beginFrame` (records `time`; unfocused frames run only `lifecycle.update` and
stop) → wall-time stepping (`UI:update`, billboard UIs) → `emit('update')` → input update →
`emit('beforeUpdate')` → `lifecycle.update(state, dt)` → UI/world cameras → `emit('afterUpdate')` →
audio. Draw: renderer (3D) or clear → `lifecycle.draw` → `emit('beforeUI')` → input draw → UI →
orientation overlay → `emit('afterUI')`.

Hook names modules can implement: `created`, `ready`, `presentation`, `update`, `beforeUpdate`,
`afterUpdate`, `afterRender`, `beforeUI`, `afterUI`, `resize`, `keypressed` (consume), `keyreleased`,
`keyUnhandled`, `textinput`, `mousebutton`, `pointerpressed`/`pointermoved` (consume),
`pointerreleased`, `pointercancelled`, `wheelmoved` (consume), `wheelUnhandled`, `gamepadpressed`
(consume), `pause`, `exit`, `release`.

State hooks (methods of what `create` returns): `pointerpressed`, `pointermoved`,
`pointerreleased`, `wheelmoved` run before the input system sees the event; `canReuseWindowFrame()`
lets a static menu skip repainting.

## Time (`scene.time`)

`delta`/`elapsed` = application time (already scaled by `manager.time.scale` and pause): the `dt` of
the `update` hook. `unscaledDelta`/`unscaledElapsed` = wall clock (network, UI motion). Each world
has its own `timeScale` (0..100): `scene.time:scaled(worldNode)` returns `delta * world.timeScale`.
Never multiply parent and child clocks.

## Systems

`systems/<name>.lua` exports `create(state, scene, context, settings)` returning a table with any
of `start(scene)`, `update(dt)`, `update3D(dt)`, `update2D(dt)`, `release()`. Discovered with
`Systems.discover(scene, context, state, settings)` (settings = `{ name = { order = n, enabled = b } }`,
default order 100, alphabetical on ties). Methods: `add(name, system, enabled)`,
`setEnabled(name, bool)`, `isEnabled(name)`, `update(dt)` / `update3D` / `update2D` (all systems, or
`update('name', dt)` for one), `release()` (reverse order). Registration inside an update callback is
an error. The scene's `main.lua` decides which phases run when unfocused.
`scenes/runtime/stateSystem.lua` is a ready simulation system for scenes without physics: world3D
nodes in `update3D`, `state:update(dt)` and world2D nodes in `update2D`.

Note: `physicsMixed/main.lua` copies the discovery loop by hand instead of calling
`Systems.discover` (duplicate code): finding F-4.

## Prefab scenes

See `docs/manual/core-concepts/09-prefabs.md`; `build(scene, package)` runs once at pack time on a
private Host (`options.prefab`), `create/update/destroy` + `systems/` run per copy with `scene.node`,
`scene.prefabs`, `scene.resources`; `scene.world` is hidden for copies.

## `scene.` prefix versus relative requires

`require('scene.scripts.x')` resolves against the scene package that is *running the file*, so it only
works for files loaded by the scene itself (`context:require`, other scene modules). A scene module
that something outside the scene loads with a plain dotted name (`require('game.scenes.x.scripts.y')`
from a test or a tool) has no package: such a module, and everything it requires, must use relative
requires (`./part`, `../part`). Relative requires work in both places.
