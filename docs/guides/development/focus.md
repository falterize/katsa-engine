# Window focus and time scale

A scene is *focused* while its window is in front and *unfocused* when the window is minimised or
another application has the focus. The engine never freezes a scene on its own: `update`,
`update3D` and `update2D` of `main.lua` are called every frame. `main.lua` only dispatches to
`scene.systems`, and the systems decide what to run without the focus.

| API | Where | Effect |
| --- | --- | --- |
| `scene.focused` | the Host / Game / Interface object (`state.scene`) | `true` while the window has the focus; set by the scene manager, `true` by default |
| `system.unfocused = true` | a system module instance | the system is still called while the window is unfocused (it checks `scene.focused` itself) |
| `Scene.focus(state, focused)` | optional hook in `main.lua` | called when the focus changes, for every scene on the stack |
| `systems:update('name', dt)` | `scene.systems` | runs a single system whatever the focus (also `update3D` / `update2D`) |

An unfocused Host or Game runs only the lifecycle hooks (`update2D`, `update`, `update3D`, with
the scaled `dt`); the engine updates neither the HUD, input, camera nor audio until the focus
returns. Inside the hooks `systems:update(dt)` skips every system except those with
`unfocused = true`, so an ordinary scene needs no focus code at all and `main.lua` stays a pure
dispatcher:

```lua
-- scenes/<name>/main.lua
function Scene.update(state, dt)
    state.scene.systems:update(dt)
end

function Scene.update3D(state, dt)
    state.scene.systems:update3D(dt)
end

function Scene.update2D(state, dt)
    state.scene.systems:update2D(dt)
end
```

Without a `focus` hook the top scene's audio is paused and resumed automatically; a scene that
defines the hook takes over. The input state is reset on every change, so no key stays "held"
after alt-tab.

A **server must not freeze**: a hosting player who alt-tabs would stop the bot, the physics and
every connected client. Put the network side into a system with `unfocused = true` (the
`systems/simulation.lua` of the scene) and let it check the focus itself:

```lua
-- scenes/<name>/systems/simulation.lua
Simulation.unfocused = true

function Simulation:update(dt)
    if not self.state.scene.focused then
        self.state:updateNetwork(dt)      -- unfocused: only the network side
    end
end

function Simulation:update3D(dt)
    if not self.state.scene.focused then
        return
    end
    self.state.scene.world:updateNodes(dt)
end
```

`multiplayerCars`, `replicationLab` (server and client connection) and `windowsLab` (the orbiting
panel windows) work this way. The old `conf.lua` key `runInBackground`, the `updateInBackground`
hook and the debug menu toggle are gone; `runInBackground` in a `conf.lua` now fails with a
pointer to this page.

## Which delta you receive

* `dt` is the *scaled* delta: real time multiplied by the scene's time scale (the
  `World3D.TimeScale` / `timeScale` of the world, the debug menu slider and pause). Focused and
  unfocused updates receive the same kind of value, so a host that sets TimeScale 5 sees the bot
  move at 5x whether or not the window has focus. It is also `scene.time.delta`.
* `scene.time.unscaledDelta` is wall-clock time, for things that must not speed up (network
  timeouts, reconnect timers, voice capture). Hooks take no second delta; see
  [Frame times](scenes.md) in the scene guide.

## Physics while unfocused

Fixed-step physics (`fixedDelta`, `maxSteps`) catches up with the elapsed time up to `maxSteps`
steps per call, so a slow tick is absorbed rather than dropped. With `interpolate = true` the
renderer reads `physics.interpolationAlpha` and `node:getRenderWorldMatrix()` (or
`StepValue:sampleFor(physics)`) so motion stays smooth even at TimeScale 10.

## Checklist for a networked scene

1. Keep the server tick and the physics step it needs in a system with `unfocused = true`.
2. Use `scene.time.unscaledDelta` for connection timers; `dt` for gameplay.
3. Read `scene.focused` (or implement `Scene.focus`) instead of polling window state.

<!-- book:nav -->
---
**Katsa book** · chapter 13, Notes and limits · page 3 of 10

[← Save data](saveData.md) · [Contents](../../book/README.md) · [katsa runtime layer →](../katsa/platform.md)
<!-- /book:nav -->
