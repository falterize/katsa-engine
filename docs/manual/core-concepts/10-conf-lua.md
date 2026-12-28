# conf.lua

Every project and every scene has a `conf.lua`: a Lua file that returns a table. The examples show the keys you will use most; the tables at the end list every key.

**You will learn**

- the keys of a project's `conf.lua`,
- the keys of a scene's `conf.lua`,
- every key, with its default.

## Project

```lua
-- fragment
return {
    identity = 'katsa-coin-run',     -- the save folder name; never change it after release
    title = 'Coin Run',              -- window title
    startScene = 'scenes/start',
    scenes = 'scenes',               -- where the scenes are
    frameRateLimit = 0,              -- 0: no limit
    window = { width = 1280, height = 720, resizable = true, vsync = true },
    app = {                          -- about the program: file properties, bundle, Android label
        company = 'My Studio',
        version = '1.0.0',
        icon = 'assets/icon.png',
    },
    sharedAssets = { 'extra' },      -- more shared:// folders
    plugins = { ik = true },         -- for every scene
    services = { Audio = { volume = 0.8 } },
}
```

Always set `identity`: a project without one inherits `katsa-engine` from the engine and shares that save folder with every other such project. `startScene` names the scene that starts first; without it the window shows a message that there is nothing to run.

## Scene

A scene's `conf.lua` holds what only that scene needs:

```lua
-- fragment
return {
    input = {                                  -- the input actions this scene reads
        jump = { 'key:space', 'pad:a' },
        moveLeft = { 'key:a', 'key:left', 'axis:leftx.left' },
    },
    plugins = { pathfinding = true },          -- true adds, false removes a project plugin
    services = { Audio = { volume = 0.3 } },   -- other settings for this scene
    nodes = { 'vehicle' },                     -- custom node types of this scene
}
```

Menu data (`id`, `title`, `category`, `tags`) is not in `conf.lua`: it lives in `menu-settings.lua`.

## Input binding strings

`'key:a'` is a keyboard key; `'pad:a'` a gamepad button; `'axis:leftx.left'` a stick direction. The player can rebind them, and a binding the player changed is kept when you change the defaults.

## Every project key

| Key | Default | Meaning |
| --- | --- | --- |
| `identity` | `katsa-engine` (from the engine's conf) | the save folder `Katsa/<identity>`; set your own, or projects share one folder |
| `title` | `Katsa Game` | window title and the program name |
| `startScene` | none | the scene that starts first, and the one a menu button returns to |
| `scenes` | `scenes` | the folder whose subfolders with a `main.lua` are scenes |
| `sharedAssets` | none | more `shared://` folders (absolute paths are mounted) |
| `frameRateLimit` | `0` (no limit) | frame-rate cap; a scene's own value replaces it |
| `console` | `true` | a system console for every window that runs a scene (never on Android) |
| `version` | the engine release | the engine version the project was made for; a different one only warns |
| `plugins`, `services` | none | `{ name = true \| false \| { settings } }` for every scene |
| `startup` | none | a module that returns `{ createScene, beforeLoad }` to replace the startup |
| `window` | see below | the native window |
| `app` | see below | program metadata and icon |

`window` keys: `width`, `height` (1280 x 720, scaled by the system DPI), `minwidth`, `minheight` (320 x 240), `title`, `resizable` (`true`), `borderless`, `fullscreen`, `fullscreentype` (`desktop` or `exclusive`), `vsync` (`true`, `false` or `adaptive`; on by default on Android), `msaa`, `depth` (24), `stencil` (8), `highdpi` (`true`), `x`, `y` (centred), and `content` for content scaling (`width`, `height`, `mode` = `Disabled`/`CanvasItems`/`Viewport`, `aspect`, `scaleMode`, `factor`, `filter`, `displayScale`, `layoutScale`).

## Application info

Every `app` field is an optional string used by the packagers (Windows file properties, the macOS bundle, the Linux `.desktop` file, the Android label) and by `katsa.app`:

| Key | Default | Used for |
| --- | --- | --- |
| `product` | `title` | the program name |
| `assemblyName` | `identity` | the file name of the packaged program |
| `company`, `description`, `copyright`, `trademark` | empty | file properties |
| `version` | `1.0.0` | the game's version (`katsa.app.getVersion()`) |
| `informationalVersion` | `version` | the product version text |
| `fileVersion`, `assemblyVersion` | `version` as four numbers | numeric versions (also the Android version code) |
| `packageId` | `com.katsa.<identity>` | the bundle and Android application id |
| `icon` | the engine icon | the window, program and launcher icon |
| `orientation` | `Any` | which way a phone may turn the game: `Any`, `Landscape` (both landscape sides) or `Portrait` (both portrait sides); the APK manifest and SDL's orientation hint |

## Every scene key

| Key | Meaning |
| --- | --- |
| `input` | the scene's input actions |
| `plugins`, `services` | laid over the project's (`false` removes, a table merges) |
| `nodes` | the scene's custom node types |
| `modules` | runtime modules of the scene (default: the plugins' modules and the console overlay) |
| `frameRateLimit`, `console` | replace the project's value while the scene runs |
| `server` | the lifecycle module used instead of `main` under `--server` |
| `version` | the engine version the scene was made for |
| `presentation` | `{ navigation = false }` hides the devTools toolbar and debug menu |

A scene started on its own also takes `identity`, `title`, `window` and `console` for the program. `id`, `category`, `tags` and `description` belong in `menu-settings.lua` and are an error here, as are removed keys such as `gravity`, `physics` and `world` (they are code now).

**Next:** [Saving data](11-saving-data.md).
