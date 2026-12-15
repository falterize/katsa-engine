# Prefabs

A prefab is a scene used as a template: build it once, make as many copies as you like.

**You will learn**

- how a scene becomes a prefab,
- how to instantiate it and change a copy,
- how asset paths work inside one.

## Make and use

A prefab is a scene with a `build` hook. Put it next to the scene that uses it, in `assets/prefabs/<name>/`:

```lua
-- fragment
-- assets/prefabs/crate/main.lua
local Prefab = {}

function Prefab.build(scene, context)   -- once: what it creates is the template
    local world = scene.root:find({ className = 'World3D' })
    local crate = world:create('Mesh3D', { name = 'Crate', size = { 1, 1, 1 } })
    world:create('Mesh3D', { name = 'Lid', size = { 1, 0.1, 1 }, position = { 0, 0.55, 0 } }, crate)
end

return Prefab
```

```lua
-- fragment
local crate = world.prefabs:load('scene://prefabs/crate')   -- once, cached per world
local one = crate:instantiate({ name = 'CrateOne', position = { 0, 0, 5 } })
local two = crate:instantiate({
    name = 'CrateTwo',
    position = { 3, 0, 5 },
    overrides = { ['Crate/Lid'] = { color = { 1, 0, 0 } } },   -- change a node by path
}, parentNode)
```

`instantiate(properties, parent)` builds a fresh copy under a new `Node3D` wrapper whose properties are the first table. `overrides` changes properties of nodes inside the copy, by path. `world.prefabs:instantiate(path, properties)` loads and instantiates in one call.

## Behaviour per copy

A prefab scene may also have the usual hooks, and they run for every copy: `create(scene, context)` (returns the copy's state), `update(state, dt)` and `destroy(state)`. Inside them `scene.node` is the copy's root, and `scene.node:create(...)` puts new nodes under the copy.

## Paths

`scene://x` in a prefab is the prefab scene's own asset. `../scene://x` is an asset of the scene that loaded it. This is how a prefab brings its own models, textures and sounds with it.

A prefab uses the same `Scene.create(scene, context)` shape as a scene, so everything you know about scenes applies. The details (nested prefabs, systems per copy, `scene://` rewriting) are in the [prefabs guide](../../guides/development/prefabs.md).

**Next:** [conf.lua](10-conf-lua.md).
