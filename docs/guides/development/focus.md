# Window focus

A scene is *focused* while its window is in front and *unfocused* when the window is minimised or
another application has the focus. The engine never freezes a scene on its own: the scene's
`update` hook is called every frame, and **the scene decides, in code, what runs without the
focus** by reading `scene.focused` (`true` by default). The frame itself is described in
[The frame loop and frame times](frameLoop.md).

| API | Where | Effect |
| --- | --- | --- |
| `scene.focused` | the Host / Game / Interface object (`state.scene`) | `true` while the window has the focus; set by the scene manager |
| `Scene.focus(state, focused)` | optional hook in `main.lua` | called when the focus changes, for every scene on the stack |

What the engine does itself: an unfocused scene runs only its `update` hook (with `scene.time.delta`);
the engine's HUD, input, camera and audio work waits until the focus returns. The input state is
reset on every change, so no key stays "held" after alt-tab. Without a `focus` hook the top scene's
audio is paused and resumed automatically; a scene that defines the hook takes over.

Nothing else is filtered: systems have no "run unfocused" flag and `scene.systems` never skips a
phase. The scene writes the check itself, in one place:

```lua
function Scene.update(state, dt)
    local scene = state.scene
    local dt3D = scene.time:scaled(state.world3D)
    local dt2D = scene.time:scaled(state.world2D)
    scene.systems:update(dt3D)                 -- phase "always": runs with or without the focus
    if scene.focused then                      -- everything below waits for the focus
        scene.systems:update3D(dt3D)
        scene.systems:update2D(dt2D)
    end
end
```

Put work that must continue into the system's `update(dt)` and keep the rest in `update3D` and
`update2D`. A **server must not freeze**: a hosting player who alt-tabs would stop the bot, the
physics and every connected client, so the network side lives in `update`:

```lua
-- scenes/<name>/systems/simulation.lua
function Simulation:update(dt)      -- every frame, focused or not
    self.state:serveNetwork(dt)
end

function Simulation:update3D(dt)    -- only while focused
    self.state.world3D:updateNodes(dt)
end
```

`multiplayerCars` (hosted server), `replicationLab` (server and client connection) and `windowsLab`
(the orbiting panel windows) work this way. A system that needs the focus inside `update` can read
`self.state.scene.focused` itself.

The old `conf.lua` key `runInBackground`, the `updateInBackground` hook and the debug menu toggle
are gone; `runInBackground` in a `conf.lua` now fails with a pointer to this page.

## Which delta you receive

* `dt` / `scene.time.delta` is the *application* delta: real time with the pause and the application
  time scale applied, the same whether or not the window has focus.
* `scene.time:scaled(world3D)` adds that world's own `TimeScale` (a host that sets TimeScale 5 sees
  the bot move at 5x with or without focus). World2D applies its own scale inside.
* `scene.time.unscaledDelta` is wall-clock time, for what must not speed up (network timeouts,
  reconnect timers, voice capture).

## Physics while unfocused

Fixed-step physics (`fixedDelta`, `maxSteps`) catches up with the elapsed time up to `maxSteps`
steps per call, so a slow tick is absorbed rather than dropped. With `interpolate = true` the
renderer reads `physics.interpolationAlpha` and `node:getRenderWorldMatrix()` (or
`StepValue:sampleFor(physics)`) so motion stays smooth even at TimeScale 10.

## Checklist for a networked scene

1. Keep the server tick and the physics step it needs in a system's `update(dt)`.
2. Use `scene.time.unscaledDelta` for connection timers; `dt` for gameplay.
3. Read `scene.focused` (or implement `Scene.focus`) instead of polling window state.

<!-- book:nav -->
---
**Katsa book** · chapter 2, Scenes and nodes · page 4 of 13

[← The frame loop and frame times](frameLoop.md) · [Contents](../../book/README.md) · [Nodes, hierarchy and lifecycle →](nodeLifecycle.md)
<!-- /book:nav -->
