# The frame loop and frame times

This page explains what happens in one frame, what the scene's hooks are for, which `dt` each part
receives, and why 2D and 3D worlds look different. Window focus has its own page: [Window focus](focus.md).

## What a scene exports

`main.lua` exports a module with three required hooks and two optional ones:

| Hook | When it is called | Use it for |
| --- | --- | --- |
| `create(scene, context)` | once | build the content, register systems, keep references to the worlds |
| `update(state, dt)` | every frame, **also while the window is unfocused** | dispatch to `scene.systems` and decide what runs without the focus |
| `destroy(state)` | once | release systems and state |
| `focus(state, focused)` | optional, when the window gains or loses the focus | pause or resume what the engine does not know about (audio of a scene that has the hook) |
| `draw(state)` | optional, every frame the window is visible | own drawing between the 3D scene and the UI |

There are no separate `update3D` and `update2D` hooks: both are *phases of the systems* that `update`
dispatches. A system module may define `update(dt)`, `update3D(dt)` and `update2D(dt)` and
`scene.systems` calls them in registration order.

## One frame, in order

1. The scene manager measures the frame (`dt`, clamped to 0.1 s, and the wall time) and applies the
   application clock: pause and `manager.time.scale`.
2. `scene.time` is filled (see below).
3. A focused scene: the engine updates what runs in wall time (the World2D's HUD, scrolling and
   video, and the UI of billboards, which it advances itself), then the input. The scene's physics,
   nodes and particles are not touched.
4. The scene's `update(state, dt)` runs: it steps both worlds (see below).
5. The engine updates the cameras of both worlds (`world2D:updateCameras()` and
   `world:updateCameras(dt)`, the follow of a moving target) and the audio, then draws (`draw` hook,
   then the UI).

An unfocused scene only runs step 4: nothing else of the engine moves until the focus returns.

## `scene.time`

| Field | Meaning |
| --- | --- |
| `scene.time.delta` | the application delta of this frame (pause and the application time scale are applied). It is the `dt` of `update` |
| `scene.time.unscaledDelta` | the wall-clock delta: for what must not slow down or stop (network timeouts, UI motion, voice capture) |
| `scene.time.elapsed` | the accumulated `delta` (it advances only on focused frames) |
| `scene.time.unscaledElapsed` | the accumulated wall time |
| `scene.time:scaled(world)` | `delta * world.timeScale`: this frame's delta for one World3D or World2D |

`scene.time` used to be a number; that number is now `scene.time.elapsed`. The hooks take no second
delta any more (`realDt` is `scene.time.unscaledDelta`).

## 2D and 3D work the same way

Each World2D and World3D has an **independent `timeScale`** (0 to 100); parent and child clocks are
never multiplied. The two dimensions are driven in parallel and named in parallel (a suffix in shared
contexts such as the scene, none inside a world: `scene.physics3D` / `scene.physics2D`, `world.physics`,
`world:createPhysics(options)`, `world:updateNodes(dt)`, `world:updateCameras()`):

* `main.lua` drives both dimensions alike. `main.lua` asks `scene.time:scaled(world3D)` and
  `scene.time:scaled(world2D)` and hands each result to its phase, so `update3D(dt)` and
  `update2D(dt)` receive a delta that already includes the world's own `TimeScale`.
* The engine itself only drives the parts of a World2D that run in wall time (HUD, scrolling, video).
  Physics and particles are stepped by the scene, in both dimensions the same way:
  `scene.physics3D:update(dt)` + `world3D:updateNodes(dt)` in 3D, `world2D.physics:update(dt)` +
  `world2D:updateNodes(dt)` in 2D. There is no automatic stepping. Afterwards the engine calls
  `world:updateCameras(dt)` and `world2D:updateCameras()` for the camera follow.

## The standard `main.lua`

```lua
-- fragment
function Scene.create(scene, context)
    local state = Content.new(scene)
    state.world3D = scene.root:find('World3D')            -- looked up once, not every frame
    state.world2D = state.world3D:find('World2D')
    ...
    return state
end

function Scene.update(state, dt)
    local scene = state.scene
    local dt3D = scene.time:scaled(state.world3D)
    local dt2D = scene.time:scaled(state.world2D)
    scene.systems:update(dt3D)                            -- always: network, hosted server, ...
    -- Everything below waits while the window is unfocused.
    if scene.focused then
        scene.systems:update3D(dt3D)                      -- gameplay, physics, animation
        scene.systems:update2D(dt2D)                      -- already scaled by the World2D TimeScale
    end
end
```

The focus check is written by the scene: the engine never skips a system on its own and systems
have no "run unfocused" flag. A system whose `update(dt)` must run without the focus simply puts its
work there; a system whose work needs the focus defines `update3D`/`update2D` only.

## Systems: `systems/simulation.lua`

`systems/simulation.lua` is the home of a scene's per-frame work, so `main.lua` stays a dispatcher:

```lua
function Simulation:update(dt)      -- every frame, focused or not
    self.state:serveNetwork(dt)
end

function Simulation:update3D(dt)    -- focused frames only (decided by main.lua)
    local state = self.state
    state.scene.physics3D:update(dt)
    state.world3D:updateNodes(dt)
end

function Simulation:update2D(dt)    -- already scaled by the World2D TimeScale
    local ui = self.state.world2D
    ui.physics:update(dt)
    ui:updateNodes(dt)
end
```

`replicationLab`, `windowsLab` and `multiplayerCars` use `update` this way; the other scenes have no
work that must run without the focus.

## `draw`

The engine draws the scene itself (the 3D world, then the UI), so most scenes have no `draw`. Define
`draw(state)` for custom drawing: it runs after the 3D scene and before the UI, only while the window
is visible. Do not change game state in `draw`.

<!-- book:nav -->
---
**Katsa book** · chapter 2, Scenes and nodes · page 3 of 13

[← The scene manager and the host](framework.md) · [Contents](../../book/README.md) · [Window focus →](focus.md)
<!-- /book:nav -->
