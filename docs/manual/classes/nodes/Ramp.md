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

- `addGoal` — source/engine/animation/ramp/rampLayout.lua:55
- `apply` — source/engine/nodes/animation/ramp.lua:190
- `applyLayout` — source/engine/animation/ramp/rampLayout.lua:70
- `evaluate` — source/engine/nodes/animation/ramp.lua:184
- `exportData` — source/engine/nodes/animation/ramp.lua:229
- `getEnabled` — source/engine/nodes/animation/ramp.lua:51
- `getTarget` — source/engine/animation/ramp/rampLayout.lua:17
- `gradientStops` — source/engine/animation/ramp/rampLayout.lua:113
- `initialize` — source/engine/nodes/animation/ramp.lua:76
- `isLifetime` — source/engine/animation/ramp/rampLayout.lua:23
- `isSpatialGradient` — source/engine/animation/ramp/rampLayout.lua:31
- `mount` — source/engine/nodes/animation/ramp.lua:123
- `pause` — source/engine/nodes/animation/ramp.lua:302
- `play` — source/engine/nodes/animation/ramp.lua:254
- `removeGoal` — source/engine/animation/ramp/rampLayout.lua:60
- `resume` — source/engine/nodes/animation/ramp.lua:302
- `setAdornee` — source/engine/nodes/animation/ramp.lua:169
- `setEnabled` — source/engine/nodes/animation/ramp.lua:57
- `setPlaying` — source/engine/nodes/animation/ramp.lua:68
- `stop` — source/engine/nodes/animation/ramp.lua:302
<!-- generated:end -->
