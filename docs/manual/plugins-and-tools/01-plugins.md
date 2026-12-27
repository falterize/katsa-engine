# Plugins

Optional features that the core never requires, and how to write one.

**You will learn**

- which plugins ship and how to enable them,
- what a manifest can contribute,
- how to make your own.

## Enable a plugin

A plugin lives in `source/plugins/<group>/<name>/` (the groups are only folders). Name it in the scene's `conf.lua`:

```lua
-- fragment
return {
    id = 'myScene',
    plugins = { pathfinding = true, ik = true, uiStyler = true },
    -- or with settings: plugins = { pathfinding = { cellSize = 2 } },
}
```

A scene that does not list a plugin sees none of its node types, debug sections or editor entries. `plugins = { devTools = false }` removes the tool bar from one scene. From code `require('source.engine.plugins').require('name')` loads the Lua API, and `Plugins.names()` lists the plugins present in the build.

## The shipped plugins

| Plugin | Adds |
| --- | --- |
| `pathfinding` | A* on grids, graphs and floors, a baked navigation mesh, `NavMap3D`, `NavAgent3D`, `NavObstacle3D`: [Pathfinding](03-pathfinding.md) |
| `uiStyler` | style sheets and themes for UI: [UI styler](02-ui-styler.md) |
| `lod` | `LODGroup` ([LOD](../3d/09-lod-and-instancing.md)) |
| `ik` | `InverseKinematics3D` ([IK](../3d/13-inverse-kinematics.md)) |
| `ragdoll` | `Ragdoll3D` ([ragdolls](../3d/14-skeletons-and-blend-shapes.md)) |
| `mediaDevices` | microphones and webcams ([voice](../networking/03-remotes-and-voice.md)) |
| `ffmpeg` | more video formats for `VideoFrame` (Windows bundled; Linux and macOS need a system FFmpeg; none on Android) |
| `ads` | rewarded video through a provider (API keys come from configuration) |
| `devTools`, `imgui`, `profiler` | the developer tools: [Developer tools](04-developer-tools.md) |

A plugin that adds something to scenes shows up as **nodes with properties** in the inspector, like `InverseKinematics3D`. Only pure providers such as `ads` have no nodes.

## Make one

```text
source/plugins/<group>/myPlugin/
  plugin.lua    the manifest
  init.lua      the entry; returns the plugin API
  nodes/        one module per node type
  extensions/   settings and methods added to existing node classes
```

```lua
-- fragment
-- plugin.lua: the name must equal the folder name
return {
    name = 'myPlugin', title = 'My plugin', version = '1.0.0',
    description = 'What it adds.', requires = {},
    options = { speed = 1 },                                   -- name = default; a wrong type is an error

    nodes = { Spinner3D = './nodes.spinner3D' },               -- new node types
    extend = { Body3D = './extensions.body3D' },               -- settings and methods on existing classes
    quality = { Low = { myCost = 0.5 }, High = { myCost = 1 } },  -- values per quality profile
    debug = { key = 'myPlugin', title = 'My plugin',
              defaults = { enabled = false }, draw = './debug' },  -- Environment.debug.myPlugin
    services = { profiler = './profiler' },                    -- replace a null service
    sceneModules = { './toolbar' },                            -- modules installed on the scene host
    extensions = { propertyHints = './hints' },                -- optional files other plugins read
}
```

A node definition is registered like `world:registerNodeType` with `base`, `properties` (descriptors with `type`, `default`, `min`, `max`, `options`, `visibleWhen`), `initialize` and `update`. Those names are exactly what `world:create` accepts for the node: an unknown name is an error that names the closest one. A plugin can `require` other plugins and they come in first. The core must never require a plugin.

## Plugins working together

A plugin can offer an optional file that other plugins read, without either requiring the other. The manifest names it under `extensions` with a kind; the reader asks for every module of that kind:

```lua
-- fragment
-- manifest of the plugin that has the file
extensions = { propertyHints = './hints' },

-- the plugin that reads such files
local Extensions = require('source.engine.plugins.extensions')
for _, entry in ipairs(Extensions.modules('propertyHints')) do
    print(entry.plugin, entry.module.classes)
end
```

Only plugins a scene enabled are listed, and a module is loaded the first time it is asked for, so the files of plugins that are off, or that nobody reads, are never loaded. The long form `extensions = { kind = { name = { module = './x', ... } } }` adds named entries with more fields.

The descriptions the Inspector and the node reference show work this way: they are editor text, so the engine has none. The devTools plugin brings the engine's (`source/plugins/tools/devTools/hints/`) and every plugin brings its own in a `hints.lua`:

```lua
-- fragment
-- hints.lua of a plugin
return {
    classes = { Spinner3D = { speed = 'Degrees per second.' } },
}
```

!!! tip
    Copy the smallest plugin that looks like yours (`ik` for a node with a solver, `lod` for a node that controls its children) and rename it.

**Next:** [UI styler](02-ui-styler.md).
