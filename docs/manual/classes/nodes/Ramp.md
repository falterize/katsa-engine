# Ramp

*Node class*

A value curve with goals and gradient stops, used to drive properties over a range.

<!-- generated:begin -->
Base chain: Node

## Properties (8)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Off: the node is skipped by the per-frame update (update, update3D, update2D). Its children are not disabled by it. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| adornee | nil | — | — | — |  |  | Node whose properties the ramp changes. Empty uses the Parent. |
| goals | table | {…} | — | — |  |  | Property values to reach. |
| mode | string | 'Static' | — | — | Static, Animated |  | Static: the ramp only supplies values (a gradient, a lifetime curve). Animated: it plays and moves its target properties. |
| points | table | {{…}, {…}} | — | — |  |  | Progress keys over the pass: each point has a time (0..1) and a value; a colour ramp holds colours instead of numbers. |

## Own methods

- `addGoal` — source/engine/animation/ramp/rampLayout.lua:54
- `apply` — source/engine/nodes/animation/ramp.lua:189
- `applyLayout` — source/engine/animation/ramp/rampLayout.lua:69
- `evaluate` — source/engine/nodes/animation/ramp.lua:183
- `exportData` — source/engine/nodes/animation/ramp.lua:224
- `getEnabled` — source/engine/nodes/animation/ramp.lua:50
- `getTarget` — source/engine/animation/ramp/rampLayout.lua:16
- `gradientStops` — source/engine/animation/ramp/rampLayout.lua:112
- `initialize` — source/engine/nodes/animation/ramp.lua:75
- `isLifetime` — source/engine/animation/ramp/rampLayout.lua:22
- `isSpatialGradient` — source/engine/animation/ramp/rampLayout.lua:30
- `mount` — source/engine/nodes/animation/ramp.lua:122
- `pause` — source/engine/nodes/animation/ramp.lua:285
- `play` — source/engine/nodes/animation/ramp.lua:249
- `removeGoal` — source/engine/animation/ramp/rampLayout.lua:59
- `resume` — source/engine/nodes/animation/ramp.lua:285
- `setAdornee` — source/engine/nodes/animation/ramp.lua:168
- `setEnabled` — source/engine/nodes/animation/ramp.lua:56
- `setPlaying` — source/engine/nodes/animation/ramp.lua:67
- `stop` — source/engine/nodes/animation/ramp.lua:285
<!-- generated:end -->
