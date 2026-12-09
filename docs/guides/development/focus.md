# Window focus and time scale

A scene is *focused* while its window is in front and *unfocused* when the window is minimised or
another application has the focus. The engine never freezes a scene on its own: `update`,
`update3D` and `update2D` of `main.lua` are called every frame, and the scene decides what to
run by reading `scene.focused`.

| API | Where | Effect |
| --- | --- | --- |
| `scene.focused` | the Host / Game / Interface object (`state.scene`) | `true` while the window has the focus; set by the scene manager, `true` by default |
| `Scene.focus(state, focused)` | optional hook in `main.lua` | called when the focus changes, for every scene on the stack |
| `systems:update('name', dt)` | `scene.systems` | runs a single system (also `update3D` / `update2D`), e.g. a hosted server |

An unfocused Host or Game runs only the lifecycle hooks (`update2D`, `update`, `update3D`, with
the scaled `dt`). Engine input, camera and audio work waits until the focus returns. Without a
`focus` hook the top scene's audio is paused and resumed automatically; a scene that defines the
hook takes over (and should pause or resume its audio itself). The input state is reset on every
change, so no key stays "held" after alt-tab.

```lua
-- scenes/<name>/main.lua
function Scene.update(state, dt)
    if state.scene.focused then
        state.scene.systems:update(dt)
    end
end

function Scene.update3D(state, dt)
    if state.scene.focused then
        state.scene.systems:update3D(dt)
    end
end

function Scene.update2D(state, dt, realDt)
    if state.scene.focused then
        state.scene.systems:update2D(dt, realDt)
    end
end
```

A **server must not freeze**: a hosting player who alt-tabs would stop the bot, the physics and
every connected client. Keep the network side outside the focus check:

```lua
function Scene.update(state, dt)
    if state.scene.focused then
        state.scene.systems:update(dt)
    else
        state.scene.systems:update('network', dt)   -- or state:updateNetwork(dt)
    end
end
```

`multiplayerCars`, `replicationLab` (server and client connection) and `windowsLab` (the orbiting
panel windows) work this way. The old `conf.lua` key `runInBackground`, the
`updateInBackground` hook and the debug menu toggle are gone; `runInBackground` in a `conf.lua`
now fails with a pointer to this page.

## Which delta you receive

* `dt` is the *scaled* delta: real time multiplied by the scene's time scale (the
  `World3D.TimeScale` / `timeScale` of the world, the debug menu slider and pause). Focused and
  unfocused updates receive the same kind of value, so a host that sets TimeScale 5 sees the bot
  move at 5x whether or not the window has focus.
* `realDt` is unscaled wall-clock time, for things that must not speed up (network timeouts,
  reconnect timers, voice capture).

## Physics while unfocused

Fixed-step physics (`fixedDelta`, `maxSteps`) catches up with the elapsed time up to `maxSteps`
steps per call, so a slow tick is absorbed rather than dropped. With `interpolate = true` the
renderer reads `physics.interpolationAlpha` and `node:getRenderWorldMatrix()` (or
`StepValue:sampleFor(physics)`) so motion stays smooth even at TimeScale 10.

## Checklist for a networked scene

1. Keep the server tick and the physics step it needs outside the `scene.focused` check.
2. Use `realDt` for connection timers; `dt` for gameplay.
3. Read `scene.focused` (or implement `Scene.focus`) instead of polling window state.

<!-- book:nav -->
---
**Katsa book** · chapter 13, Notes and limits · page 3 of 10

[← Save data](saveData.md) · [Contents](../../book/README.md) · [katsa runtime layer →](../katsa/platform.md)
<!-- /book:nav -->
