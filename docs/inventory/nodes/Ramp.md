# Ramp

Base chain: Node

## Properties (8)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | NO HINT |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| replicated | boolean | false | — | — |  |  | NO HINT |
| adornee | nil | — | — | — |  |  | Independent spatial support in this World3D. Parent still owns the node. Removed support hides it until a new reference or explicit None is chosen. |
| goals | table | {…} | — | — |  |  | NO HINT |
| mode | string | 'Static' | — | — | Static, Animated |  | NO HINT |
| points | table | {{…}, {…}} | — | — |  |  | NO HINT |

## Own methods

- `addGoal` — source/engine/animation/ramp/rampLayout.lua:48
- `apply` — source/engine/nodes/animation/ramp.lua:178
- `applyLayout` — source/engine/animation/ramp/rampLayout.lua:60
- `evaluate` — source/engine/nodes/animation/ramp.lua:174
- `exportData` — source/engine/nodes/animation/ramp.lua:212
- `getEnabled` — source/engine/nodes/animation/ramp.lua:47
- `getTarget` — source/engine/animation/ramp/rampLayout.lua:15
- `gradientStops` — source/engine/animation/ramp/rampLayout.lua:101
- `initialize` — source/engine/nodes/animation/ramp.lua:69
- `isLifetime` — source/engine/animation/ramp/rampLayout.lua:19
- `isSpatialGradient` — source/engine/animation/ramp/rampLayout.lua:26
- `mount` — source/engine/nodes/animation/ramp.lua:116
- `pause` — source/engine/nodes/animation/ramp.lua:269
- `play` — source/engine/nodes/animation/ramp.lua:235
- `removeGoal` — source/engine/animation/ramp/rampLayout.lua:52
- `resume` — source/engine/nodes/animation/ramp.lua:269
- `setAdornee` — source/engine/nodes/animation/ramp.lua:161
- `setEnabled` — source/engine/nodes/animation/ramp.lua:51
- `setPlaying` — source/engine/nodes/animation/ramp.lua:61
- `stop` — source/engine/nodes/animation/ramp.lua:269
