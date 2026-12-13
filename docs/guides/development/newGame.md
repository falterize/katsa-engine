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
        systems/                  your own systems (empty at first)
        scripts/game.lua          steps the player, the physics and the nodes each frame
        scripts/level.lua         the sun, sky, shadows and the platforms
        scripts/player.lua        the capsule, its input and the follow camera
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

The starter scene is a template inside the engine (`tools/project/templates/scene`), so a new
game needs nothing but the engine checkout. It is a first game you can walk through: a capsule that
moves with WASD, the arrow keys or a stick and jumps with Space, a ground, two platforms, a sun, a
sky and shadows. It is made of nodes only (`Body3D` with `Collider3D` and `Mesh3D` children,
`DirectionalLight3D`, `Camera3D`), with no service API.

Read it in this order: `main.lua` (only starts things), `scripts/game.lua` (one frame),
`scripts/level.lua` (the world), `scripts/player.lua` (the character). The actions it reads
(`moveLeft`, `moveRight`, `moveForward`, `moveBack`, `jump`) are declared in the scene's `conf.lua`;
rebind them there. Physics runs in metres (`unitsPerMeter = 1`). The default gravity follows the scale: 9.81 units/s²
at 1 unit per metre, 196.2 at the engine default of 20 units per metre.

A scene is always updated; its `main.lua` reads `scene.focused` to skip the work that should wait while the window is unfocused or minimised, and keeps a hosted server running (see [Window focus](focus.md)).

Scene `conf.lua.frameRateLimit` is optional: `0` is uncapped, and a positive
integer requests a frame ceiling. The scene file controls the chosen value. The loop waits until
the frame deadline, using a high-resolution blocking timer on supported Windows
versions and a checked portable fallback elsewhere. It does not busy-spin or
change VSync. A project default is supported by the standalone bootstrap; an
explicit scene setting overrides it. Short waits are not assumed to be exact.

Press F3 for the shared clickable Stats/history/export UI. The template has no example selector,
demonstration toolbar, Workspace or forced pause menu. Add the engine tools explicitly if your own
game needs them.

`main.lua` only forwards `create`, `update` and `destroy` to `scripts/game.lua`. The game steps the
player, then the physics, then the nodes, once each per frame: the host does not secretly step
physics or nodes a second time.

The scene host owns world, renderer, camera, UI, input routing, audio and
resource teardown. Scene state owns gameplay. Every scene, in a generated game and in the
example collection, runs on it; a scene's conf can give it its own `modules` list:

```text
katsa . --scene start
```

The generated game's bootstrap loads its configured scene directly. Add another
scene with the command below, then change `startScene` in `conf.lua`, or
use `katsa . --scene another-scene`. Scene ZIP packages use the
same layout. Call `scene:createPhysics3D({ backend = 'jolt' })` (or `oimo`, `auto`) in scene creation
when physics is actually needed.
The template creates its physics in `scripts/game.lua`.

Image/audio/model references can use `scene://...` and `shared://...`; the latter
resolves from `conf.lua sharedAssets`. See [scene packages](scenes.md),
[node authoring](nodeAuthoring.md) and [persistence](persistence.md).

## Add a scene with a command

From the engine source directory, point the command at your game:

```text
python tools/project/createScene.py ../MyGame --name myLevel
katsa ../MyGame --scene myLevel
```

The new scene is a copy of the starter template (`tools/project/templates/scene`). It goes to the scenes folder named by
`scenes` in the game's `conf.lua` (`game/scenes` by default; `--scenes <folder>` overrides it).

- It has the layout of [scene authoring](scenes.md): `conf.lua`, `menu-settings.lua`, `main.lua`,
  `scripts/game.lua`, `level.lua`, `player.lua`, and all ten required categories
  (`assets/models`, `textures`, `audio`, `shaders`, `fonts`, `nodes`, `systems`, `scripts`,
  `scripts/ui`), including the empty ones.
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

Generator-only resources live in `tools/project/templates`, not a root `templates` folder:
`game` holds a tiny entry wrapper, initial project metadata and the generated game's README, and
`scene` is the starter scene that `createProject.py` and `createScene.py` copy. Neither stores a
second engine loop. `python tools/testing/checkSceneTemplate.py` checks the scene generator.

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

[← Running and building Katsa](../katsa/building.md) · [Contents](../../book/README.md) · [Project conventions →](../architecture/conventions.md)
<!-- /book:nav -->
