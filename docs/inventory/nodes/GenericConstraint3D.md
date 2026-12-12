# GenericConstraint3D

Base chain: Constraint3D → Node

## Properties (20)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | NO HINT |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| replicated | boolean | false | — | — |  |  | NO HINT |
| allowCollision | nil | — | — | — |  |  | NO HINT |
| attachment0 | nil | — | — | — |  |  | NO HINT |
| attachment1 | nil | — | — | — |  |  | NO HINT |
| breakForce | number | 0 | 0 | — |  |  | NO HINT |
| breakTorque | number | 0 | 0 | — |  |  | NO HINT |
| dampingRatio | number | 0.7 | 0 | — |  |  | NO HINT |
| frequency | number | 0 | 0 | — |  |  | NO HINT |
| lowerLimit | number | -45 | — | — |  |  | NO HINT |
| motorForce | number | 0 | 0 | — |  |  | NO HINT |
| motorSpeed | number | 0 | — | — |  |  | NO HINT |
| rotationLower | table | {0, 0, 0} | — | — |  | function | NO HINT |
| rotationUpper | table | {0, 0, 0} | — | — |  | function | NO HINT |
| status | string | 'Waiting for attachments' | — | — |  |  | NO HINT |
| translationLower | table | {0, 0, 0} | — | — |  | function | NO HINT |
| translationUpper | table | {0, 0, 0} | — | — |  | function | NO HINT |
| upperLimit | number | 45 | — | — |  |  | NO HINT |

## Own methods

- `mount` — source/engine/nodes/physics/3d/constraintTypes/init.lua:25
