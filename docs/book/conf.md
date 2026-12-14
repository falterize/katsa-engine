# conf.lua

Every game, project and scene has one `conf.lua`. It is a plain Lua file that returns a table. This
page lists every key. Everything is optional except `identity` of a game or project.

```lua
return {
    -- application (game or project; a scene run on its own may set these too)
    identity = 'my-game',          -- save folder name (Katsa/<identity>); never change it
    title = 'My Game',             -- window title
    version = '1.0.9a',            -- engine version it was made for; a mismatch only warns
    frameRateLimit = 0,            -- 0 = uncapped, otherwise frames per second
    console = true,                -- console window (Windows)
    externalStorage = true,        -- save to external storage (Android)
    window = {
        width = 1280, height = 720, minwidth = 320, minheight = 240,
        resizable = true, borderless = false,
        fullscreen = false, fullscreentype = 'desktop', display = 1,
        x = nil, y = nil,          -- nil: the system chooses
        vsync = false,             -- true, false or 'adaptive'
        msaa = 0, depth = 24, stencil = 8,
        highdpi = true, usedpiscale = true,
    },
    app = {                        -- about the application (see "Application info" below)
        product = 'My Game', company = 'My Studio', description = 'A small game',
        copyright = 'Copyright (c) 2026 My Studio', trademark = '',
        version = '1.0.9', informationalVersion = '1.0.9-beta+5',
        fileVersion = '1.0.9.0', assemblyVersion = '1.0.0.0',
        assemblyName = 'MyGame',   -- file name of the executable; default: identity
        packageId = 'com.mystudio.mygame', -- bundle / Android application id
        icon = 'icon.png',         -- PNG of the project; default: the engine's icon
    },
    audio = { mic = false, mixwithsystem = true },
    modules = { physics = true, video = false },

    -- project: scenes and assets
    startScene = 'game/scenes/menu',   -- scene folder or id; none: a message in the console
    scenes = 'game/scenes',            -- folder of scenes (default: scenes/)
    sharedAssets = { 'extra', '/abs/folder' },  -- more shared:// folders after the engine's

    -- scene (plugins above also work here)
    nodes = { 'vehicle' },             -- node types private to the scene
    plugins = { ik = true, pathfinding = false }, -- project: for every scene; scene: true adds,
                                       -- false removes a project plugin for this scene
    services = { Audio = { volume = 0.8 }, Hud = true }, -- see Services below
    server = 'server.main',            -- dedicated server entry (`--server`)
}
```

Menu data (`id`, `category`, `tags`, `description`) lives in the scene's `menu-settings.lua`.

## Application info

The `app` block describes the program the way .NET's `Product`, `Company`, `AssemblyName` and
`FileVersion` do. Every field is optional and a missing one is derived:

| Field | Default | Used for |
| --- | --- | --- |
| `product` | `title` | product name (Windows file properties, macOS bundle name, Android label) |
| `assemblyName` | `identity` | file name of the executable (`MyGame.exe`, `MyGame.app`, `MyGame.apk`) |
| `company`, `description` | empty | Windows file properties, `.desktop` comment |
| `copyright`, `trademark` | empty | Windows `LegalCopyright` / `LegalTrademarks`, macOS copyright line |
| `version` | `1.0.0` | shown version (Android `versionName`, macOS short version) |
| `informationalVersion` | `version` | free text such as `1.0.9-beta+5` |
| `fileVersion`, `assemblyVersion` | `version` as `a.b.c.d` | Windows numeric versions |
| `packageId` | `com.katsa.<identity>` | macOS bundle id, Android application id |
| `icon` | engine icon | window icon and the icon the packager writes for every platform |

Strings are cut at 250 characters. The window icon is set at start-up; the packager
(`tools/build/packageProject.py`) writes the same values into the executable, so the file
properties, the taskbar and the Task Manager show them before the game even starts.

### Changing it while the game runs

What the operating system took from the executable (the Task Manager description, version
resources) is fixed when the file is built. What a running game can change:

```lua
-- Window icon: an image path of the project or an ImageData
katsa.app.setIcon('icons/low-health.png')
katsa.app.setIcon(katsa.image.newImageData(32, 32))
katsa.app.setIcon()                     -- back to the configured icon

-- Window title (taskbar, alt-tab, and the window list of the Task Manager)
katsa.app.setTitle('My Game - level 3')

-- Process name (Linux: top, ps, system monitor; Windows and macOS return false)
katsa.app.setProcessName('mygame-lobby')

-- Read what conf.lua said
local info = katsa.app.get()
print(info.product, info.version, info.company)
```

The scene `appShowcase` of the examples plays all of it: the window shrinks from a borderless
full-display window, its title, icon and process name change every 0.12 s, it jumps, stretches and fades,
and the pointer is led to the close button, which quits (Escape or the red button quits at any
moment).

A title that follows the game state, an icon that shows an alert or a notification count, and a
name that tells which mode a dedicated server runs in are the usual uses:

```lua
function scene:update(dt)
    if self.health < 0.25 and not self.warned then
        self.warned = true
        katsa.app.setIcon('icons/danger.png')
        katsa.app.setTitle('My Game - LOW HEALTH')
    end
end
```

## Which conf counts

| Started as | Window and application keys | Scenes, plugins |
| --- | --- | --- |
| Project (`conf.lua`, no `main.lua`) | the project's | the project's, then each scene's |
| Scene (`conf.lua` + `main.lua`) on its own | the scene's (`identity`, `title`, `window`, `audio`, `modules`, `console`, `externalStorage`) | the scene's |
| Scene inside a project | the project's: the window exists before any scene loads | the scene's, over the project's |
| Game (own `main.lua`, own copy of the engine) | its own | its own |

The engine's own `conf.lua` is the base of every project and scene run on it, so an unnamed `identity`
falls back to `katsa-engine`.

## Plugins

`plugins = { name = true | false | { settings } }` everywhere. A project turns plugins on for all scenes; a scene
can add more, change the settings (its table is merged onto the project's) or set one to `false` for
itself. An unknown plugin name or setting is an error.

## Services

`services = { Name = true | false | { settings } }` in the same way, for the `className` modules of
`scripts/` that start with the program or the scene: see [Services](../guides/development/services.md).

## What is not in conf.lua

Anything that is not technical setup is code in the scene, written where the scene builds its world:

| Was in conf | Now |
| --- | --- |
| `physics = { backend = 'jolt' }` | `scene:createPhysics3D({ backend = 'jolt' })` |
| `physics2D = { ... }` | `scene:createPhysics2D({ ... })` |
| `gravity`, `gravityDirection` | options of `createPhysics2D` / `createPhysics3D` |
| `world = { sky = ..., ambient = ... }` | `scene.world:configure({ sky = { enabled = false } })` |
| `assets = { stone = { path = ... } }` | `scene.resources:define('stone', { path = ... })` |
| `layoutVersion`, `catalog`, `enabled`, `gammacorrect` | gone |

A scene's conf may still hold its own constants (any other key); the scene reads them through
`scene.settings`. The removed keys above are reported as errors, so old scenes fail loudly.

<!-- book:nav -->
---
**Katsa book** · chapter 1, First steps · page 2 of 8

[← Projects and scenes](projects.md) · [Contents](README.md) · [Quick start →](../guides/development/quickStart.md)
<!-- /book:nav -->
