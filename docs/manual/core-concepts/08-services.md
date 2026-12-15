# Services

A service is a class that lives on its own: it starts with the program (or the scene), updates every frame and stops at the end. Use one for things there is exactly one of: sound, saves, settings.

**You will learn**

- how to write a service,
- how to switch it on in `conf.lua`,
- what a scene can change about it.

## Writing one

A service is a `className` module in `scripts/` with optional hooks:

```lua
-- fragment
-- scripts/audio.lua
local Audio = {
    className = 'Audio',
    options = { volume = 1 },            -- the settings it takes, with defaults
}

function Audio:create(context)           -- once, when it starts
    self.volume = context.options.volume
end

function Audio:update(dt) end            -- every frame, real frame time
function Audio:destroy() end             -- when it stops

return Audio
```

| Hook | When |
| --- | --- |
| `create(context)` | It starts. `context.options` holds its settings, `context.scene` the scene of a scene service. |
| `update(dt)` | Every frame while it runs. `dt` is real time, not scaled by any world. |
| `destroy()` | It stops for good. |
| `pause()` and `resume()` | A scene switched it off for a while and it may keep its state. |
| `configure(options)` | A scene gave it other settings while it runs. |

## Switching it on

```lua
-- fragment
-- project conf.lua: every scene
return {
    services = { Audio = { volume = 0.8 }, Saves = true },
}
```

`true`, `false` or a table of settings. A scene's `conf.lua` can merge its own table onto the project's, or turn a project service off with `false`. An unknown name or setting is an error that lists the known ones. A service that reads another in `create` makes it start first; services that need each other in a loop are an error that names them.

Because the service is a class by name, you reach it from anywhere as `Audio`. Plugins take the same `true`, `false` or table of settings under `plugins = {...}`.

The full rules, including what `false` does to a service that has `pause` and `resume`, are in the [services guide](../../guides/development/services.md).

**Next:** [Prefabs](09-prefabs.md).
