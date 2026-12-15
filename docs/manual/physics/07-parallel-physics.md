# Parallel physics

Running the Jolt solver on worker threads.

**You will learn**

- how to configure workers,
- what stays on the main thread,
- how to measure.

## Workers

Jolt performs a fixed simulation step with its native job system. Windows x64 and Linux x64 include a small project-owned C bridge; Oimo is a Lua solver and stays on the main thread. Android currently uses the synchronous Jolt path.

```lua
-- fragment
local physics = require('source.engine.physics.3d').new({
    backend = 'jolt',
    workerThreads = 4,
    parallelThreshold = 64,
})
```

- `workerThreads` defaults to `min(4, max(1, processorCount - 1))`. `0` means synchronous native dispatch; values 0 to 32 are accepted. An explicit positive count fails on a platform without the native bridge; the default stays usable there.
- `parallelThreshold` is the number of active rigid bodies from which the pool is used (default 64; `0` always uses it). Below it the world uses a synchronous queue, and the pool is created only on the first qualifying step.

These settings do not change the fixed step, solver iterations, collision quality, CCD or interpolation.

## Who runs where

Only Jolt jobs run on workers. The Lua state, the node tree, rendering, gameplay, queries and script events stay on the main thread. Workers never call Lua and never touch nodes: they append contact snapshots to a reusable buffer. The update is a barrier: the caller waits for all jobs before reading bodies or processing begin and end events, so this is parallel solving, not a simulation that is one frame late. The order of contacts between independent bodies can vary with scheduling.

## Measure

`physics.stats` reports `workerThreads`, `parallelStep` (did the last step use the pool), `workerContactCallbacks`, `nativeSolverMilliseconds` (the last Jolt update) and `solverMilliseconds` (including event collection and synchronisation over this frame's fixed steps). More workers are not always faster: test a representative scene on the target hardware. `katsa . --benchmark-v105` runs a CPU-only comparison; `KATSA_BENCH_THREADS` and `KATSA_BENCH_BODIES` select the counts. Do not run two benchmarks at once.

!!! info "Real hardware"
    The Linux bridge is cross-compiled and was not tested on a Linux device by the project; check threads on the machines you target.

**Next:** [Audio](../audio/01-sounds.md).
