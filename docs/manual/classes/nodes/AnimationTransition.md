# AnimationTransition

*Node class*

A transition between two states of an animation tree, with a condition, a fade and a priority.

<!-- generated:begin -->
Base chain: Node

## Properties (15)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | nil | — | — | — |  |  | Off: the node is skipped by the per-frame update (update, update3D, update2D). Its children are not disabled by it. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| from | string | '*' | — | — | * |  | State the transition leaves; * is any state. |
| to | string | '' | — | — | End |  | State the transition enters; End finishes the machine. |
| param | string | '' | — | — |  |  | Parameter or trigger name that must be set for the transition to fire. |
| expression | string | '' | — | — |  |  | Condition over the parameters, for example speed > 0.5 and not grounded. |
| onFinish | boolean | false | — | — |  |  | Fire when the current state has finished playing. |
| switch | string | 'Immediate' | — | — | Immediate, Sync, AtEnd |  | Immediate, Sync (new state continues at the same phase) or AtEnd (wait for the clip end). |
| advance | string | 'Auto' | — | — | Auto, Disabled |  | Auto fires by itself; Disabled is only used by travel. |
| priority | number | 0 | — | — |  |  | Lower numbers are tried first. |
| fade | number | -1 | -1 | — |  |  | Crossfade seconds; -1 uses the state machine fade. |
| curve | string | 'Default' | — | — | Default, Linear, Smooth, EaseIn, EaseOut |  | Shape of the crossfade; Default uses the state machine curve. |
| reset | boolean | true | — | — |  |  | Restart the target state when entering it. |

## Own methods

- `initialize` — source/engine/nodes/animation/animationTransition.lua:42
<!-- generated:end -->
