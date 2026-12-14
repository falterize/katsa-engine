# Services

A service is a [class name](libraries.md#class-names) module that lives on its own: created at
the start of the program (or of a scene), updated every frame and destroyed at the end. Use one for
things there is exactly one of: sound, saves, settings. State shared between nodes belongs in signals
and attributes; a type that many objects are made from is a plain class.

Not to be confused with the `services` key of a plugin manifest (objects a plugin adds to the scene
manager): this page is about `services` in conf.lua.

## Writing one

```lua
-- scripts/audio.lua
local Audio = {
    className = 'Audio',
    options = { volume = 1 },            -- the settings it takes, with defaults
}

function Audio:create(context)           -- once, when it starts
    self.volume = context.options.volume
end

function Audio:update(dt)                -- every frame, real frame time
    -- fade the music, run the queue
end

function Audio:destroy() end             -- when it stops

function Audio:play(name) end

return Audio
```

Every hook is optional and is called with the module as `self`:

| Hook | When |
| --- | --- |
| `create(context)` | The service starts. `context.options` are its settings, `context.scene` the scene of a scene service, `context.name` its name. |
| `update(dt)` | Every frame while it runs (`dt` is real time, not scaled by the world clocks). |
| `destroy()` | It stops for good. |
| `pause()` and `resume()` | A scene switched it off for a while and it can wait (both are needed). |
| `configure(options)` | A scene gave it other settings while it runs. |

## Switching services on (conf.lua)

```lua
-- project conf.lua: every scene
return {
    services = { Audio = { volume = 0.8 }, Saves = true },
}
```

```lua
-- one scene's conf.lua
return {
    services = {
        Hud = true,                     -- a service of this scene's own scripts/
        Audio = { volume = 0.3 },       -- other settings for this scene
        Saves = false,                  -- not needed here
    },
}
```

The value is `true`, `false` or a table of settings, like `plugins`: a project service starts with
the program and stays through every scene; a service of a scene's `scripts/` starts when the scene
loads (before its `create`) and is destroyed with it. A scene's table is merged onto the project's,
`false` switches the service off while that scene runs. An unknown name or setting is an error that
lists the known ones.

## What a scene's `false` or new settings do

- **No `pause`/`resume` in the module:** the service is destroyed when the scene starts and created
  again when it ends. It starts from nothing unless the module keeps its state elsewhere.
- **`pause` and `resume` present:** `pause()` is called, `update` stops, and `resume()` follows
  when the scene ends. The module keeps its state (music keeps its place).
- **New settings:** `configure(options)` is called when the scene starts and again with the project's
  settings when it ends. Without `configure` the service is destroyed and created again with them.
- A scene that is frozen (`manager:freeze`) gives up its services the same way and gets them back when
  thawed. A scene's services update only while it is the top scene.

## Order and dependencies

Services start in alphabetical order. A service that reads another one in `create` (`Saves.data`)
makes that one start first, so you never list an order; services that need each other in a loop are
an error that names them. Reading a service that is switched off in the current scene is an error
too, with the line to add to conf.lua.

## Settings tables for plugins

Plugins take the same values: `plugins = { pathfinding = { cellSize = 2 }, ik = true }`. A scene's table
is merged onto the project's, `false` removes the plugin for that scene. A plugin declares what it
accepts in its manifest, `options = { cellSize = 1, label = 'grid' }` (name to default); a plugin
reads its settings with `Plugins.options(world, name)`. A plugin that declares nothing takes no settings.

<!-- book:nav -->
---
**Katsa book** · chapter 13, Notes and limits · page 4 of 7

[← Public libraries](libraries.md) · [Contents](../../book/README.md) · [Current limitations →](limitations.md)
<!-- /book:nav -->
