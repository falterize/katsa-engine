# conf.lua

Every project and every scene has a `conf.lua`: a Lua file that returns a table. This page lists the keys you will use; the [full list](../../book/conf.md) has the rest.

**You will learn**

- the keys of a project's `conf.lua`,
- the keys of a scene's `conf.lua`.

## Project

```lua
-- fragment
return {
    identity = 'katsa-coin-run',     -- the save folder name; never change it after release
    title = 'Coin Run',              -- window title
    startScene = 'game/scenes/start',
    scenes = 'game/scenes',          -- where the scenes are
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

`identity` is the only key a project must have. `startScene` names the scene that starts first; without it the window shows a message that there is nothing to run.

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

**Next:** [Saving data](11-saving-data.md).
