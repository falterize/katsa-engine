# Your project's files

A reference for where things go. The first tutorial shows the files at work; keep this page for later.

**You will learn**

- what each folder of a project is for,
- the keys of the project `conf.lua`,
- how asset paths are written.

## Folders

| Path | Holds |
| --- | --- |
| `conf.lua` | Title, `identity`, `startScene`, `scenes`, the `app` table (company, version, icon) |
| `assets/` | Files shared by all scenes, reached as `shared://...` |
| `game/scenes/<name>/` | One scene |
| `<scene>/conf.lua` | The input actions of the scene, the plugins and services it switches on |
| `<scene>/main.lua` | `create`, `update`, `destroy`: nothing else |
| `<scene>/menu-settings.lua` | The id, title and tags a scene menu uses |
| `<scene>/scripts/` | Your code, one file per responsibility (`game.lua`, `level.lua`, ...) |
| `<scene>/nodes/` | Custom node classes of the scene |
| `<scene>/systems/` | Systems the scene's `main.lua` discovers and updates |
| `<scene>/assets/` | Files of this scene only, reached as `scene://...` |

Empty folders are normal (a new scene has several). Git does not store empty folders, so a project that is committed lists them in `tools/project/emptyDirectories.txt`.

## conf.lua keys you use first

```lua
return {
    title = 'Coin Run',
    identity = 'katsa-coin-run',
    startScene = 'game/scenes/start',
    scenes = 'game/scenes',
}
```

The full list is in [conf.lua](../core-concepts/10-conf-lua.md).

## Asset paths

- `shared://textures/x.png`: the shared `assets` folder (the engine's own, then those added with `sharedAssets`).
- `scene://assets/x.png`: next to the current scene.
- Paths in scene scripts that load Lua code are relative to the scene root: `context:require('scripts.level')`.

## Rules the code follows

- English in code, comments and file names.
- Four spaces, single quotes, about 100 columns (`stylua.toml`).
- `main.lua` only dispatches; the work lives in `scripts/`.

**Next:** [The tools while you work](tools.md).
