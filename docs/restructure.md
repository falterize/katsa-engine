# Source restructure map (v109.2)

Working document. It says where every module of `source/` is going and why, in the order the work
is done. Nothing here is moved yet; the owner approves the names first. Tick the boxes at the end as
steps land. The same plan, with the decisions, is kept in the Katsa project as
`claude/source-restructure-plan.md`.

## Goals

- `source/` holds the engine only: `engine`, `katsa`, `plugins`. Everything that makes a project out
  of the engine (the demonstration runtime, joystick, Esc menu, navigation header, editor host,
  startup adapter) belongs to the examples repository.
- A folder holds one responsibility and about 10-12 files. More only when the files are siblings of
  one kind (the node classes under `nodes/`, the constraint types).
- A module holds one responsibility. Files above ~400 lines are split where they mix zones.
- No aliases, no re-export shims: a moved module is moved, and every `require` follows it.
- Layers stay one-way: `plugins` -> `engine` -> `katsa`. The core never requires a plugin, `katsa`
  never requires `engine`. Today there are 0 violations; a check keeps it so.

## What was measured

829 Lua files, 100 k lines: `engine` 599 files, `katsa` 117, `plugins` 99, `runtime` 11, `devtools` 3.
The largest file is 783 lines, so the problem is not size but flat folders that gather unrelated
files:

| Folder | Files at its top level | What is mixed |
| --- | --- | --- |
| `katsa/core` | 24 | window/input/timer/log wrappers, compression (inflate, lzma, 7z), FFI loading, utf8, math |
| `katsa/graphics` | 23 | GL layer, shader tools, GPU objects, drawing |
| `engine/scenes` | 22 | startup and windows, scene package loading, the scene runtime |
| `engine/core` | 19 | the frame loop, resources, utilities, scene factories, interaction groups, version |
| `engine/debug` | 16 | logs, consoles, profiler, crash screens, hot reload, the F4 demo menu |
| `engine/net` | 15 | wire format, transport helpers, RPC, server, client |
| `engine/animation` | 14 (+3 folders) | tweens, ramps, clips, signals, scheduling |
| `engine/ui` | 13 | init plus style, theme, scene root, window input |
| `engine/world` | 10 | the world plus lights, picking, gravity, clocks, layers |
| `engine/input` | 9 | pointers, named actions, free-camera movement, joystick, gamepad walking |

96 files have no literal `require` anywhere. Most are loaded by name (registries, `install`
functions, plugin manifests), so this list is not a dead-code list. Dead code is found by dumping
`package.loaded` after the whole test run and diffing it against the file list (step 0).

## Target layout

Names are proposals. The exact file lists are fixed when each step runs.

### `source/devtools` and `source/runtime` (leave the engine)

| Now | Goes to |
| --- | --- |
| `runtime/game.lua`, `game/scene*.lua` | examples `game/runtime/` (`Game`, without `controls`, `Overlays`, UP/DOWN buttons, camera) |
| `runtime/pauseMenu.lua`, `menu.lua`, `nodeCatalog.lua`, `application.lua`, `modules.lua`, `assetRoots.lua`, `startup.lua` | examples `game/runtime/` |
| `runtime/game/shaders/*` | examples, next to `navigation` |
| `devtools/navigation.lua` | examples `game/runtime/navigation.lua` |
| `devtools/editor.lua` | examples `game/runtime/editor.lua` (the Workspace, inspector and `plugins/imgui` stay engine libraries) |
| `devtools/overlay.lua` (Stats, Console, three-finger gesture) | stays: `engine/debug/overlay.lua` |
| `engine/input/{joystickView,movement,gamepads}.lua`, `actions.lua` | examples `game/runtime/input/` (touch controls, free camera, WASD actions) |
| `engine/debug/menu.lua` (legacy F4 Debug menu, 531 lines) | examples `game/runtime/debugMenu.lua` (owner decision). `physicsFields.lua` stays: the ImGui Debug tool of `plugins/imgui` reads it |

The project names its startup adapter in `conf.lua` (`startup = 'game.runtime.startup'`); the root
`main.lua` of the engine uses a minimal one when the field is absent. `createProject.py` stops
copying `source/runtime` and `source/devtools`.

### `engine/input`

Stays: `input.lua` (without `layout`, joystick and camera state), `inputMap` (783 lines, split into
`inputMap/{init,events,bindings,persistence}` by zone), `pointers/` (`pointers`, `pointerRouting`,
`uiCapture`).

### `engine/core`

| New | Content |
| --- | --- |
| `core/loop/` | `frameLoop`, `sceneManager`, `sceneTime`, `time`, `timing/`, `jitGuard`, `runtime` |
| `core/resources/` | `resources`, `fingerprint`, the loaders of `engine/actors` (`imageLoader`, `soundLoader`, `decodeLoader`, `inlineWorker`, `pool`) |
| `core/util/` | `cleanup`, `tables`, `validate`, `extensions`, `stateMachine`, `objects` |
| `core/version.lua` | stays |
| leaves | `prefabs` -> `scenes/runtime/`, `groups` -> `world/simulation/`, `valueSnapshot` -> `ui/layout/` |

`engine/actors` disappears (its files move to `core/resources/`).

### `engine/scenes`

| New | Content |
| --- | --- |
| `scenes/startup/` | `bootstrap` (382 lines, split: window setup, tests, error flow), `windowHost` (523 lines, split), `windowFailure`, `crashReport`, `empty` |
| `scenes/package/` | `package`, `archive`, `layout`, `loader`, `catalog`, `project`, `paths`, `packed/` |
| `scenes/runtime/` | `host`, `interface`, `systems`, `frame`, `stateSystem`, `sceneCamera`, `rootNode`, `modules`, `physics2D`, `prefabs` |

### `engine/debug`

| New | Content |
| --- | --- |
| `debug/log/` | `journal`, `logExport`, `session`, `csv` |
| `debug/console/` | `consolePanel`, `windowConsole`, `stdinConsole`, `touchGesture`, `overlay` (without the F4 menu) |
| `debug/profile/` | `profiler` (474 lines, split), `perfLog`, `statistics/` |
| `debug/crash/` | `errorScreen`, `crashHistory` |
| `debug/hotReload.lua` | stays |

### `engine/net`

| New | Content |
| --- | --- |
| `net/wire/` | `codec`, `types`, `protocol`, `channels` |
| `net/link/` | `link`, `conditions`, `ping`, `guard` |
| `net/rpc/` | `remote`, `signal`, `registry` |
| `net/server/`, `net/client/` | `server` (699 lines) and `client` (623 lines), each split into a folder by zone (players, simulation, sending, prediction) |
| `net/replication/`, `net/init.lua` | stay |

### `engine/animation`, `engine/world`, `engine/ui`

- `animation/ramp/` (`rampGoals`, `rampLayout`, `rampTimeline`), `animation/clips/` (`retarget`,
  `flipbook`, `sequence`, `bindings`, `formats/`), `animation/values/` (`tween`, `stepValue`,
  `scheduler`, `signal`); `skeleton/` and `tree/` stay.
- `world/rendering/` (`lights`, `surfaces/`, `visibilityLayers`, `layerGroups`),
  `world/simulation/` (`gravity`, `clock`, `picking`, `groups`); `world`, `objects`, `cameras` stay.
- `ui/style/` (`style`, `theme`), `ui/scene/` (`sceneRoot`, `windowInput`, `traversal`); the rest
  stays.

### `engine/import`, small folders

- `import/formats/` (`obj`, `glb`, `gltf/`, `blend`), `blendExport.py` leaves `source/` for
  `tools/import/`.
- `engine/composition/mesh.lua` (one file, used by scenes) -> `engine/world/builders/mesh.lua`.
- `ribbons`, `video`, `tilemap`, `particles`, `audio`, `persistence`, `localization`, `cameras`,
  `components` stay as they are (one feature each, small).

### `katsa`

| New | Content |
| --- | --- |
| `katsa/system/` | `system`, `app`, `appInfo`, `conf`, `timer`, `log`, `math` |
| `katsa/input/` | `event`, `keyboard`, `mouse`, `gamepad` |
| `katsa/files/` | `filesystem/`, `data/`, `archive`, `runtimeAsset` |
| `katsa/compression/` | `inflate`, `lzma`, `sevenZip` |
| `katsa/native/` | `native`, `nativeLib`, `videoLib`, `relativeRequire`, `utf8` |
| `katsa/graphics/gl/` | `gl`, `core`, `state`, `renderState`, `glShaderCheck`, `frame` |
| `katsa/graphics/shader/` | `shader` (543 lines, split), `shaderApi`, `shaderTranslator` |
| `katsa/graphics/objects/` | `mesh` (587), `texture` (571), `canvas`, `font` (621), `quad`, `spriteBatch` |
| `katsa/graphics/draw/` | `draw`, `batch`, `primitives`, `text`, `transform`, `color`, `clear` |

`katsa/physics`, `audio`, `host`, `platform`, `net`, `thread`, `dialog`, `notification`, `process`
stay (each is already one responsibility); `platform/sdl2/{init,windows}` (683 and 632 lines) are
split by zone.

### `plugins`

Already self-contained (`plugin.lua`, `nodes/`). Only the layout is made uniform; `lodGroup`,
`navMap3D` and `navAgent3D` (390-460 lines) are split if they mix zones.

## How it is done

1. Tools first (once): `tools/dev/moveModule.py` moves files and rewrites every `require` form
   (absolute dotted, `./`, `../`, dotted-after-`../`) in `source`, `validation`, `tools`, `main.lua`,
   the examples repository and the docs; `tools/dev/checkRequires.py` resolves every literal
   `require` and every layer rule and fails on a miss.
2. One step = one commit: move, run `checkRequires`, update docs (EN and RU), run the suites
   (`--test-v106.8`, `v107`, `v107.1`, `v107.2-authoring`, `physics2d`, `v108.x`, `v109`, `v105`,
   `v50`) and the 47-scene smoke test plus `createProject.py` + `createScene.py`.
3. After the last step: the changelog entry (breaking), `docs/architecture.md`, `docs/AGENTS.md`
   (repository map), the diagrams, `buildBook.py`.
4. The examples repository gets its own commit for every step that changes `game/`.

## Order and progress

- [x] 0. Tools (`moveModule`, `checkRequires`, `deadModules` fed by `KATSA_LOADED_MODULES`)
- [x] 1a. `source/runtime`, `devtools/{navigation,editor}`, F4 menu moved to examples `game/runtime/`; `overlay` in `engine/debug`; `engine/scenes/startup.lua`; `conf.lua` `startup` (done, suites green)
- [x] 1b. `Game` without `controls`, `Overlays`, UP/DOWN buttons and the default pause menu: modules `overlays`, `touchControls`, `freeCamera`, `pauseMenu` that scenes list; done with step 2 (suites green, 47 scenes smoke-tested)
- [x] 2. `engine/input`: joystick, camera, actions, gamepad walking out, `pointers/` folder and the `inputMap/` split
- [x] 3. `engine/core` and `engine/actors`
- [x] 4. `engine/scenes` (moved into `startup/`, `package/`, `runtime/`; the `bootstrap` and `windowHost` splits are part of step 10)
- [x] 5. `engine/debug` (`log/`, `console/`, `profile/`, `crash/`; the `profiler` split is part of step 10)
- [x] 6. `engine/net` (`wire/`, `link/`, `rpc/`, `server/`, `client/`, `replication/`)
- [x] 7. `engine/animation`, `engine/world`, `engine/ui`, `engine/import`, `engine/composition`
- [x] 8. `katsa/core` (`system`, `input`, `files`, `compression`, `native`, `window`)
- [x] 9. `katsa/graphics` (`gl`, `shader`, `objects`, `draw`)
- [x] 10. Large-file splits done: `inputMap`, `net/server`, `net/client`, `profiler`, `windowHost` (events), `windowNode` (schema, sync), shader uniforms, mesh vertex arrays, font text, SDL2 content scaling. Left as they are (one closure or shared state, a split would only move lines): `bootstrap`, `sdl2/windows`, `core/window`, `texture`
- [x] 11. `plugins` layout (`ik/core`, `ads/providers`, `pathfinding/search`), architecture diagram

## Notes

- `moveModule.py` also rewrites module names inside the scene archives under `validation/` (zip, tar, tar.gz, tgz) and rebuilds the 7z fixtures with `tools/testing/makeSevenZip.py`.

## Decisions

- Folder names above: approved by the owner.
- `VirtualJoystick` leaves the engine (owner): examples get it as a custom node in
  `game/runtime/input/` if a scene needs it; the engine has no joystick concept.
- `Input` gets a `controller` hook (`claimPress`, `pressWorld`, `move`, `release`, `cancel`, `reset`,
  `update`, `draw`, `trigger`, key/gamepad forwarding); the touch/WASD scheme is the examples'
  controller and keeps `scene.input.actions`, `joystickId`, `cameraId` for scenes and tests.
