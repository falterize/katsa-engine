# My Game

A standalone game project built with Katsa.

Open it with the engine checkout: `luajit tools/dev/katsa.lua ../MyGame` (or `katsa .` in a project that
bundles the engine, see `createProject.py --bundle-engine`). The start scene is a capsule you walk (WASD or a stick) and jump (Space) over a few platforms,
under a sun and a sky with shadows. Press F3 to inspect Stats.

- Configure title, unique save identity and first scene in `conf.lua`.
- `game/scenes/start/main.lua` only starts things; `scripts/game.lua` steps the game, `scripts/level.lua`
  builds the world and `scripts/player.lua` is the character and its camera.
- The input actions (`moveLeft`, `jump`, ...) are listed in the scene's `conf.lua`.
- Keep UI code in `scripts/ui`, custom nodes in `nodes`, and scene assets in `assets`.
- Use `scene://...` for local assets and `shared://...` for the shared `assets` folder.
- Use `local data = scene.data:scope('game')`, then
  `data:write('progress.json', progress)` and `data:read('progress.json')`.
  Preferences are ordinary tables too; text/binary files retain original bytes.
- Run `katsa . --smoke-test` for ten startup/render frames.
- Build a `.katsa` with `python tools/build/packageProject.py --output dist`.

Scene hooks are `create`, `update` and `destroy` (`focus` and `draw` are optional). Systems
are discovered and ordered by the scene's own `main.lua`. A disabled system does
not update; the host does not run hidden simulation steps. Saving nodes, native
objects, functions or an entire live scene is not supported by the data-save API.

The application owns its save directory. Named JSON saves keep a verified backup; report read errors instead of silently resetting player progress.
Run only one writer per save slot. The example collection's full guides and tests
remain in the original engine distribution.

Project code is MIT; see LICENSE and retained notices in `vendor`.

All scenes expose `scene.data`. Use named scopes for shared progress/preferences
and read/write/openFile for tables, text, binary and streaming data. Files live
in the device's save directory outside the replaceable game folder. Keep
`conf.lua` `identity` stable across updates; schema changes use migrations.
