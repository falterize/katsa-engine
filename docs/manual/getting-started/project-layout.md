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
| `scenes/<name>/` | One scene (the folder is set by `scenes` in `conf.lua`) |
| `<scene>/conf.lua` | The input actions of the scene, the plugins and services it switches on |
| `<scene>/main.lua` | `create`, `update`, `destroy`: nothing else |
| `<scene>/scripts/content.lua` | What the scene is made of: builds it and returns its state |
| `<scene>/scripts/` | Your code, one file per responsibility (`level.lua`, `player/player.lua`, `ui/interface.lua`, ...) |
| `<scene>/systems/` | What runs every frame, one system per file (`simulation.lua`), found by `scene.systems:discover` |
| `<scene>/nodes/` | Custom node classes of the scene (optional) |
| `<scene>/assets/` | Files of this scene only, reached as `scene://...` (optional) |
| `<scene>/menu-settings.lua` | The id, title and tags a scene menu uses (optional; the id is the folder name otherwise) |

`python tools/project/createScene.py <project> --name <name>` adds a scene made from the starter scene; a taken name gets a number (`name2`).

## conf.lua keys you use first

```lua
return {
    title = 'Coin Run',
    identity = 'katsa-coin-run',
    startScene = 'scenes/start',
}
```

The full list is in [conf.lua](../core-concepts/10-conf-lua.md).

## Asset paths

- `shared://textures/x.png`: the shared `assets` folder (the engine's own, then those added with `sharedAssets`).
- `scene://assets/x.png`: next to the current scene.
- Paths in scene scripts that load Lua code are relative to the scene root: `require('scene.scripts.level')`.

## Rules the code follows

- English in code, comments and file names.
- Four spaces, single quotes, about 100 columns (`stylua.toml`).
- `main.lua` only dispatches; the scene is built in `scripts/content.lua` and run by `systems/`.

**Next:** [The tools while you work](tools.md).
