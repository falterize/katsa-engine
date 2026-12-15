# Scenes

A scene is a folder with a `main.lua`. It builds nodes, updates them every frame and cleans up. A project is a set of scenes; one of them starts first.

**You will learn**

- the three hooks of a scene and what each receives,
- what the `scene` object gives you,
- how a scene loads its own files and how scenes switch.

## The hooks

```lua
-- fragment
local Scene = {}

function Scene.create(scene, context)       -- once, when the scene starts
    return { score = 0 }                    -- whatever you return is `state`
end

function Scene.update(state, dt)            -- every frame
end

function Scene.destroy(state)               -- once, when the scene ends
end

return Scene
```

`focus(state, focused)` and `draw(state)` are optional. `update` runs every frame, **even when the window is unfocused**; what should run only with focus (physics, nodes) is for your code to guard. A good `main.lua` only passes the calls on to `scripts/`, as in the tutorials.

## The scene object

`scene` is the running scene. The parts you use most:

| Field | What it is |
| --- | --- |
| `scene.root` | The root of the node tree: `scene.root:find('World3D')`, `scene.root:find('World3D/World2D')` |
| `scene.input.map` | The input actions of the scene's `conf.lua` (`justPressed`, `getAxis`, ...) |
| `scene.time` | Frame times: `delta`, `unscaledDelta`, `elapsed`, `scaled(world)` |
| `scene.data` | Saving: `scene.data:scope('name')` |
| `scene.resources` | Loaded assets: images, models, sounds |
| `scene.systems` | The systems of the scene (`systems/` folder) |
| `scene:createPhysics3D(options)` and `scene:createPhysics2D(options)` | Switch physics on for the world |

## Loading your own files

`context` belongs to the scene. `context:require('scripts.level')` loads `scripts/level.lua` of this scene, and the file may call `context:require` again. A module is loaded once and cached.

```lua
-- fragment
local Level = context:require('scripts.level')
Level.build(world)
```

`context.root` is the path of the scene's folder, for `katsa.filesystem` calls.

## Switching scenes

A project may hold many scenes (a menu, levels). The scene manager changes them:

```lua
-- fragment
manager:switch(sceneFactory)        -- replace the current scene
manager:push(sceneFactory)          -- stack a scene above (the one below is paused)
manager:pop()                       -- back to the scene below
manager:requestSwitch(sceneFactory) -- the same as switch, at a safe point of the frame
```

Use `requestSwitch` from a collision callback or a signal handler: a world must not be destroyed while its physics runs. The full manager is described in the [framework guide](../../guides/development/framework.md).

**Next:** [Nodes and the tree](02-nodes-and-the-tree.md).
