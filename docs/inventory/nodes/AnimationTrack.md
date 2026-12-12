# AnimationTrack

Base chain: Node

## Properties (19)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | NO HINT |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | nil | — | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| replicated | boolean | false | — | — |  |  | NO HINT |
| additive | nil | — | — | — |  |  | NO HINT |
| additiveReference | nil | — | — | — | FirstFrame, Rest |  | NO HINT |
| boneMask | table | {…} | — | — |  |  | NO HINT |
| endTime | nil | — | 0 | — |  |  | NO HINT |
| fadeIn | number | 0 | 0 | — |  |  | NO HINT |
| fadeOut | number | 0 | 0 | — |  |  | NO HINT |
| loopMode | nil | — | — | — | Linear, PingPong |  | NO HINT |
| looped | boolean | true | — | — |  |  | NO HINT |
| order | number | 0 | — | — |  |  | NO HINT |
| playing | boolean | false | — | — |  |  | NO HINT |
| speed | number | 1 | — | — |  |  | NO HINT |
| startTime | nil | — | 0 | — |  |  | NO HINT |
| subtract | nil | — | — | — |  |  | NO HINT |
| timePosition | number | 0 | 0 | — |  |  | NO HINT |
| weight | number | 1 | 0 | 1 |  |  | NO HINT |

## Own methods

- `advance` — source/engine/nodes/animation/animationTrack.lua:102
- `fade` — source/engine/nodes/animation/animationTrack.lua:46
- `initialize` — source/engine/nodes/animation/animationTrack.lua:23
- `pause` — source/engine/nodes/animation/animationTrack.lua:81
- `play` — source/engine/nodes/animation/animationTrack.lua:63
- `range` — source/engine/nodes/animation/animationTrack.lua:56
- `resume` — source/engine/nodes/animation/animationTrack.lua:87
- `setPlaying` — source/engine/nodes/animation/animationTrack.lua:38
- `stop` — source/engine/nodes/animation/animationTrack.lua:93
