# Create an independent game

From the engine source directory, run:

```text
python tools/project/createProject.py ../MyGame --name my-game
luajit tools/dev/katsa.lua ../MyGame
```

The destination must not exist and must be outside the engine source directory.
The name accepts lowercase ASCII letters, digits and hyphens, starting with a
letter. Creation stages a complete project before publishing the directory.
It never overwrites an existing project.

The result is only the project: `conf.lua`, the starter scene in `game/scenes/start` and the empty
asset folders. The engine is not copied; the engine checkout opens the project. Add
`--bundle-engine` for a self-contained folder that also holds the engine, pinned
dependencies/licenses, required shared rendering assets and build/run tools (it then has a
`main.lua` and runs with `katsa .`). It does not copy the example
browser, other gameplay scenes, their models/audio, or the historical test suites.
The following tree shows the bundled form (`--bundle-engine`); without it `main.lua`, `source`, `vendor`, `tools` and the engine's shared assets are absent.
The existing project remains the canonical source for engine and example edits.

```text
MyGame/
  main.lua                        installs the reusable engine bootstrap
  conf.lua                        title, unique identity, window, start scene, shared assets
  source/
    engine/                       reusable engine, including saves and Stats
  game/
      scenes/start/
        conf.lua                  engine settings: node types, plugins
        menu-settings.lua         id, title, tags for menus and launchers
        main.lua                  create/update/destroy only
        assets/                   models/textures/audio/shaders/fonts
        nodes/                    scene-specific custom node modules
        systems/simulation.lua    optional simulation and cube behavior
        scripts/content.lua       content composition and saved data
        scripts/ui/interface.lua  scene interface
  assets/                         shared rendering assets and empty content categories
  vendor/                         pinned dependencies and license notices
  tools/                          run and build helpers
```

All ten required scene categories exist, even when empty. ZIP packers preserve
them as directory entries; no `.keep` files are needed. Every project starts with
a distinct save identity (`katsa-<name>`), or the explicit `--identity` value.
Keep it stable across updates so saves survive folder/archive replacement.
Changing the title does not move saves. Two projects with the same identity share
the same save directory.

## Change the scene

The starter scene lives in the examples project at `game/scenes/starterGame`. Run the examples
(`katsa ../katsa-engine-examples`) and choose Starter Game in the menu. The generator copies this
canonical scene to `game/scenes/start` when you create an independent game
(`python tools/project/createProject.py <folder> --name my-game`).

A scene is always updated; its `main.lua` reads `scene.focused` to skip the work that should wait while the window is unfocused or minimised, and keeps a hosted server running (see [Window focus](focus.md)).

Scene `conf.lua.frameRateLimit` is optional: `0` is uncapped, and a positive
integer requests a frame ceiling. The scene file controls the chosen value. The loop waits until
the frame deadline, using a high-resolution blocking timer on supported Windows
versions and a checked portable fallback elsewhere. It does not busy-spin or
change VSync. A project default is supported by the standalone bootstrap; an
explicit scene setting overrides it. Short waits are not assumed to be exact.

Compose nodes in `scripts/content.lua` and UI in `scripts/ui/interface.lua`.
The example displays a rotating cube, a button that saves a score, and a saved
rotation preference. Press F3 for the shared clickable Stats/history/export UI.
It has no example selector, demonstration toolbar, Workspace or forced pause menu.
Add the engine tools explicitly if your own game needs them.

`main.lua` contains the system-directory enumeration and order/enabled settings.
It calls UI construction explicitly in `create`, then dispatches the existing
general, 3D and 2D update hooks. Disable `simulation` there to stop that system;
the host does not secretly step physics or nodes a second time.

The scene host owns world, renderer, camera, UI, input routing, audio and
resource teardown. Scene state owns gameplay. Every scene, in a generated game and in the
example collection, runs on it; a scene's conf can give it its own `modules` list:

```text
katsa . --scene starterGame
```

The generated game's bootstrap loads its configured scene directly. Add another
scene with the command below, then change `startScene` in `conf.lua`, or
use `katsa . --scene another-scene`. Scene ZIP packages use the
same layout. Call `scene:createPhysics3D({ backend = 'jolt' })` (or `oimo`, `auto`) in scene creation
when physics is actually needed.
The example cube does not create a physics world unnecessarily.

Image/audio/model references can use `scene://...` and `shared://...`; the latter
resolves from `conf.lua sharedAssets`. See [scene packages](scenes.md),
[node authoring](nodeAuthoring.md) and [persistence](persistence.md).

## Add a scene with a command

From the engine source directory, point the command at your game:

```text
python tools/project/createScene.py ../MyGame --name myLevel
katsa ../MyGame --scene myLevel
```

The new scene is a copy of the Starter scene (`game/scenes/starterGame` of the examples project,
`--examples <folder>` if it is not a sibling checkout). It goes to the scenes folder named by
`scenes` in the game's `conf.lua` (`game/scenes` by default; `--scenes <folder>` overrides it).

- It has the layout of [scene authoring](scenes.md): `conf.lua`, `menu-settings.lua`, `main.lua`,
  `scripts/content.lua`, `scripts/ui/interface.lua`, and all ten required categories
  (`assets/models`, `textures`, `audio`, `shaders`, `fonts`, `nodes`, `systems`, `scripts`,
  `scripts/ui`), including the empty ones.
- `systems/simulation.lua` already has `update3D(dt)` and `update2D(dt)`: the 3D one steps
  the physics (when the scene created it) and `world:updateNodes(dt)`, the 2D one steps
  `world2D:updateNodes(dt)`. Add `world2D.physics:update(dt)` before it when the scene uses 2D
  physics. See [the frame loop](frameLoop.md).
- Its menu `id` and `title` come from the name (`myLevel` becomes "My Level").
- **Nothing is overwritten.** If `myLevel` already exists, the command creates `myLevel2` (then
  `myLevel3`, ...) and prints the name it used. Your own scene is left untouched.
- The name is lower camel case: letters and digits, starting with a lowercase letter.

`createProject.py` uses the same code for the first scene, so a new game and a scene added later
are identical. Check the result with `katsa ../MyGame --scene myLevel --smoke-test`.

## Verify and package

```text
katsa ../MyGame --smoke-test
cd ../MyGame
python tools/build/packageProject.py --output dist
```

The smoke test renders ten real frames, checks the runtime journal, releases
resources and exits. It is a startup check, not a replacement for game-specific
tests. `packageProject.py` produces a `.katsa` archive runnable with `katsa`;
the filename identifies the engine version and can be renamed for your game.
The generator does not create a Windows executable or change physics binaries.

Every scene can use `scene.data` for shared progress, preferences and text/binary
files. Named scopes share committed disk data across scenes and application runs.
See [persistence](persistence.md) for streaming, recovery and stable save identities.

## Shared startup and generator resources

Both the collection and generated games install `source.engine.scenes.startup.bootstrap`.
The root `main.lua` only supplies project configuration and optional adapters.
Input, touch, focus, visibility, resize, draw/update, file drops, errors, shutdown,
frame pacing and smoke tests share the same implementation. The collection adds
its demo scene factory, legacy migration and test registry through
`game/runtime/startup.lua`. Those adapters are not copied into a new game.

The engine turns `conf.lua` into the window with `source.katsa.host.windowConfig`; window
configuration has one implementation. Logical window dimensions and optional overrides go in
`window` of `conf.lua` (see [conf.lua](../../book/conf.md)).

Generator-only resources live in `tools/project/templates/game`, not a root
`templates` folder. They contain only a tiny entry wrapper, initial project
metadata and the generated game's README. Scene code comes from the canonical
Starter folder; no second engine loop or copy of the scene is stored there.

## Scene modules

All scenes run on the engine's scene host (`source/engine/scenes/runtime/host.lua`). What a scene
gets beyond world, camera, renderer, UI, input, audio and lifecycle is a module list: the example
project passes its own (`game/runtime/modules.lua`: touch controls, free camera, pause menu, the
`devTools` plugin and the Console overlay), a scene's `modules = { ... }` replaces it (the menu,
the node catalog and the starter scene use a short one), and a project that names none gets the
engine default. There is no `runtime` setting any more. Generated games use the default.

<!-- book:nav -->
---
**Katsa book** · chapter 1, First steps · page 5 of 8

[← Running and building Katsa](../katsa/building.md) · [Contents](../../book/README.md) · [Framework and scenes →](framework.md)
<!-- /book:nav -->
