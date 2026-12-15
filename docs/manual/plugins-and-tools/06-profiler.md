# Profiler

Finding out where a frame goes, in numbers.

**You will learn**

- the Stats panel and the profiler,
- measuring your own code,
- recording and exporting.

## Stats and profiler

**F3** shows frame time, FPS, draw calls, triangles and memory. **F4 then the profiler** (the `profiler` plugin, enabled with `plugins = { profiler = true }`, and by `devTools`) is off until you switch it on and costs nothing while off.

- **Profiler ON/OFF**, **Record session** (every frame, up to twenty minutes), **Export JSON / CSV** (to `logs/profile-<utc>.json|csv`), **Clear**.
- A summary over the last ten seconds: mean frame time and FPS, p95, p99, the worst frame, the 1% low FPS and the number of spikes (frames slower than twice the median). The bar chart colours frames above the 60 Hz budget red.
- A stage list sorted by mean time with p95, peak and share of the frame. Nested stages overlap, so shares can add up past 100%.
- Memory every 30 profiled frames: Lua kibibytes and texture bytes.

The command line flag `--profile` records the whole session and saves both formats on quit.

The engine's stages are the first thing to read: scene update, node and gameplay update, physics, shadow build, main submission, screen UI. A big "Main submission" means too many draw calls, a big "Shadow build" means shadows are being redrawn ([Render quality](../3d/15-render-quality.md)).

## Measure your own code

```lua
-- fragment
local profiler = manager.profiler               -- scene.manager.profiler inside a scene
local stamp = profiler:begin()                   -- nil while the profiler is off
-- ... work ...
profiler:finish('Bot AI', stamp)
local path = profiler:scope('Pathfinding', function() return grid:findPath(x, y, tx, ty) end)
```

Named tasks can span many frames and nest. `end` is a Lua keyword, so the call is `stop`:

```lua
-- fragment
katsa.profiler.start('generating map')
-- ... across frames ...
local milliseconds = katsa.profiler.stop('generating map')
```

A running task appears as `RUNNING <name> <seconds>`; each `stop` adds a sample under that name, so the task appears among the other stages. While the profiler is off both calls do nothing.

## Reading the numbers

- Compare mean and p99: a good mean with a bad p99 is a **hitch**, caused by something that happens now and then (loading, garbage collection, a spawn).
- The average FPS hides spikes: look at the 1% low.
- The sandbox runs on software OpenGL: its GPU time is meaningless. Profile on the target device.

**Next:** [Level editor](07-level-editor.md).
