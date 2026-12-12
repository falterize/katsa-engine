# Constraint2D

Base chain: Node

## Properties (31)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | NO HINT |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| replicated | boolean | false | — | — |  |  | NO HINT |
| allowCollision | nil | — | — | — |  |  | NO HINT |
| angularOffset | nil | — | — | — |  |  | NO HINT |
| attachment0 | nil | — | — | — |  |  | NO HINT |
| attachment1 | nil | — | — | — |  |  | NO HINT |
| breakForce | number | 0 | 0 | — |  |  | NO HINT |
| breakTorque | number | 0 | 0 | — |  |  | NO HINT |
| correctionFactor | nil | — | 0 | 1 |  |  | NO HINT |
| dampingRatio | number | 0.7 | 0 | 1 |  |  | NO HINT |
| frequency | number | 4 | 0 | — |  |  | NO HINT |
| groundAnchor0 | nil | — | — | — |  |  | NO HINT |
| groundAnchor1 | nil | — | — | — |  |  | NO HINT |
| joint0 | nil | — | — | — |  |  | NO HINT |
| joint1 | nil | — | — | — |  |  | NO HINT |
| length | nil | — | 0 | — |  |  | NO HINT |
| limitsEnabled | nil | — | — | — |  |  | NO HINT |
| linearOffset | nil | — | — | — |  |  | NO HINT |
| lowerLimit | number | -45 | — | — |  |  | NO HINT |
| maxForce | number | 10000 | 0 | — |  |  | NO HINT |
| maxLength | nil | — | 0 | — |  |  | NO HINT |
| maxTorque | number | 10000 | 0 | — |  |  | NO HINT |
| motorEnabled | nil | — | — | — |  |  | NO HINT |
| motorForce | number | 0 | 0 | — |  |  | NO HINT |
| motorSpeed | number | 0 | — | — |  |  | NO HINT |
| ratio | number | 1 | — | — |  |  | NO HINT |
| status | string | 'Waiting for attachments' | — | — |  |  | NO HINT |
| target | nil | — | — | — |  |  | NO HINT |
| upperLimit | number | 45 | — | — |  |  | NO HINT |

## Own methods

- `checkBreak` — source/engine/physics/2d/joints.lua:148
- `initialize` — source/engine/nodes/physics/2d/constraints2D.lua:37
- `mount` — source/engine/nodes/physics/2d/constraints2D.lua:49
- `releaseJoint` — source/engine/nodes/physics/2d/constraints2D.lua:72
- `repair` — source/engine/nodes/physics/2d/constraints2D.lua:87
- `step` — source/engine/physics/2d/joints.lua:67
