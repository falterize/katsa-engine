# InverseKinematics3D

*Node class*

Solves a bone chain toward a target (two-bone, look-at, FABRIK, CCD, Jacobian, spline or FK). Needs the `ik` plugin.

```lua
-- fragment
-- needs plugins = { ik = true }
world:create('InverseKinematics3D', { type = 'TwoBone', target = hand })
```

<!-- generated:begin -->
Base chain: Node

## Properties (13)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| enabled | boolean | true | — | — |  |  | Off: the node is skipped by the per-frame update (update, update3D, update2D). Its children are not disabled by it. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| debug | boolean | false | — | — |  |  | Draw the chain, target and pole over the 3D view. |
| influence | number | 1 | 0 | 1 |  |  | Blend between the animation (0) and the solved pose (1). |
| midBone | string | '' | — | — |  | type in TwoBone | Middle bone (elbow, knee). Empty = the parent of the tip bone. |
| pole | nil | — | — | — |  | type in TwoBone/FABRIK | Node the elbow / knee bends toward. |
| priority | number | 0 | — | — |  |  | Order among the modifiers of one model; lower runs first. |
| rootBone | string | '' | — | — |  |  | First bone of the chain (TwoBone: the upper arm or thigh). |
| softness | number | 0 | 0 | — |  | type in TwoBone | Model units over which the limb eases into full extension. |
| target | nil | — | — | — |  | type in TwoBone/CCD/FABRIK/Jacobian/LookAt | Node the end of the chain reaches for or looks at. |
| tipBone | string | '' | — | — |  |  | Last bone of the chain: the hand, foot, head or end effector. |
| type | string | 'TwoBone' | — | — | TwoBone, CCD, FABRIK, Jacobian, Spline, LookAt, FK |  | TwoBone: arm or leg. CCD / FABRIK / Jacobian: chains. Spline: chain follows a curve. LookAt: aim bones at a target. FK: pose bones by angles. |

## Own methods

- `drawDebug` — source/plugins/animation/ik/nodes/inverseKinematics3D.lua:263
- `initialize` — source/engine/nodes/core/specialNode.lua:56
- `process` — source/plugins/animation/ik/nodes/inverseKinematics3D.lua:240
- `scriptUpdate` — source/plugins/animation/ik/nodes/inverseKinematics3D.lua:234
- `update` — source/plugins/animation/ik/nodes/inverseKinematics3D.lua:234
<!-- generated:end -->
