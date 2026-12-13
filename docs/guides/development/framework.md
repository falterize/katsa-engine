# The scene manager and the host

Two objects run a game: the **scene manager** owns the stack of scenes and the application clock,
and the **host** is what a scene runs on, the part that installs services, modules and the input
routing for one scene. `main.lua` of the runtime forwards every katsa event (`update`, `draw`,
`resize`, `keypressed`, `mousepressed`, ...) to the manager; your scene never sees raw events unless
it asks for them.

## The scene manager

A scene is created by a *factory*: a function that receives the manager and returns a table with
optional hooks (`update(self, dt, realDt)`, `draw`, `exit`, ...). The manager keeps a stack:

```lua
-- fragment
manager:push(createPause)           -- stacked above the current scene, which is paused
manager:pop()                       -- back to the scene below
manager:switch(createLevel)         -- replaces the whole stack
manager:requestSwitch(createLevel)  -- the same, deferred to a safe point
```

| Call | Effect |
| --- | --- |
| `push(factory, ...)` | Pauses the current scene and runs a new one above it. |
| `pop()` | Destroys the top scene and resumes the one below. |
| `switch(factory, ...)` | Destroys every scene and starts the new one. |
| `requestSwitch(factory, ...)` | Queues a `switch` for the end of the frame. Use it from physics contact callbacks and signal handlers: a world must never be destroyed while its solver is running. |
| `preload(items)` | Loads resources before a switch so the new scene starts without a hitch. |

To leave a scene without losing it, *freeze* it: `manager:freeze(key, factory, ...)` shows the new scene
and keeps the old ones, with their worlds, physics and state, until `manager:thaw(key)` brings them back
instantly. `drop(key)`, `isFrozen(key)` and `getFrozen(key)` complete the set; the details are in
[Scene authoring](scenes.md#switching-stacking-and-freezing-scenes).

## Clocks

`update(dt, realDt)` separates two times. `dt` is simulation time: it stops when the scene is paused
and is scaled by `manager.time.scale`. `realDt` is wall time and keeps running, so UI animation,
scrolling and camera input stay responsive while the simulation is paused. Each World2D and World3D
also has its own `timeScale`, applied once ([The frame loop](frameLoop.md)).

Leaving a scene resets pointer captures and the time scale. Focus or visibility loss clears captures;
a resize refits the safe area, the UI density and the render targets.

## The host

Every scene runs on a `Host`. The host builds the scene's root node, the worlds the scene's `conf.lua`
asks for, the resource and audio scopes, and installs **modules**: optional features listed by the
runtime (pause menu, developer tools, touch controls, the plugin scene modules). A module is a file
whose `install(scene)` returns a table with any of the hooks the host emits (`created`, `update`,
`resize`, `keypressed`, ...); hooks run in list order and a module that returns `true` from an input
hook consumes the event. Removing a feature is removing its line from the list.

The host owns the **overlay layer**, a canvas group above the HUD where pause menus, debug panels and
tool windows draw (`ui.overlays`).

## Input routing

Pointer and keyboard input is offered in a fixed order: the screen UI (and focused text boxes first),
then the reserved on-screen joystick, then world UI, then the 3D click and camera areas. A pointer
keeps its capture until release or cancel. A drag over a scroll frame scrolls without pressing the
buttons under it; a tap presses on release. Game input should read [InputMap actions](../input/actions.md)
rather than raw keys, so it respects this order and the priority and `consume` rules of each action.

## What a scene owns

Resources, audio, UI, input mappings and render targets belong to the scene's scopes, so destroying a
scene releases the world and UI nodes and every renderer resource it created. Write the scene itself
as described in [Scene authoring](scenes.md) and the frame in [The frame loop](frameLoop.md).

<!-- book:nav -->
---
**Katsa book** · chapter 2, Scenes and nodes · page 2 of 13

[← Scene authoring](scenes.md) · [Contents](../../book/README.md) · [The frame loop and frame times →](frameLoop.md)
<!-- /book:nav -->
