# Time and pausing

Slowing the game down, stopping a world and keeping the menu alive.

**You will learn**

- the clocks of the engine,
- how to slow or stop a world,
- what a pause does and does not touch.

## Clocks

| Clock | Where | Effect |
| --- | --- | --- |
| Application time scale | `manager.time.scale` | Slows or pauses everything the scene gets as `delta` |
| World clock | `world.timeScale` (0 to 100) | Slows or stops one world: its physics, nodes, particles |
| Real time | `scene.time.unscaledDelta` | Never scaled: UI motion, network timeouts, voice |

The world clocks are independent: a 2D world inside a 3D world has its own, and the engine never multiplies parent and child.

```lua
-- example
world.timeScale = 0.25          -- slow motion for the 3D world
ui.timeScale = 1                -- the screen keeps running at normal speed
print(world.timeScale, ui.timeScale)
world.timeScale = 0             -- a pause: the world does not advance
world.timeScale = 1
```

## Using them

Take every frame's `dt` for a world from `scene.time:scaled(world)`:

```lua
-- fragment
local dt3D = scene.time:scaled(world3D)
scene.physics3D:update(dt3D)
world3D:updateNodes(dt3D)
```

A world at `timeScale = 0` gets `dt = 0`: physics and nodes stay where they are, and zero-time updates are skipped, not divided by. Put the things that must keep running during a pause (a pause menu, a transition) in the HUD world or drive them with `scene.time.unscaledDelta`.

## A pause menu

The simplest pause is `world.timeScale = 0` for the game world, with a menu in the screen world, which keeps its own clock. A whole-application pause (stopping audio, input) belongs to the scene manager (`manager:push(pauseScene)` stacks a scene over the game and pauses the one below).

**Next:** [Errors and debugging](14-errors-and-debugging.md).
