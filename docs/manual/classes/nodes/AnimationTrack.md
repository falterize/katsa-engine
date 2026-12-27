# AnimationTrack

*Node class*

One playing clip with a speed, a time range, looping, fading and an optional bone mask.

<!-- generated:begin -->
Base chain: Node

## Properties (19)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | nil | — | — | — |  |  | Off: the node is skipped by the per-frame update (update, update3D, update2D). Its children are not disabled by it. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| additive | nil | — | — | — |  |  | Adds the track on top of other tracks. |
| additiveReference | nil | — | — | — | FirstFrame, Rest |  | Reference pose used by additive tracks. |
| boneMask | table | {…} | — | — |  |  | Bones the track affects. Empty means all. |
| endTime | nil | — | 0 | — |  |  | End of the played part of the clip, in seconds. |
| fadeIn | number | 0 | 0 | — |  |  | Seconds to fade the track in. |
| fadeOut | number | 0 | 0 | — |  |  | Seconds to fade the track out. |
| loopMode | nil | — | — | — | Linear, PingPong |  | How the track loops. |
| looped | boolean | true | — | — |  |  | Restart at the end. |
| order | number | 0 | — | — |  |  | Sort order of the track; larger is applied later. |
| playing | boolean | false | — | — |  |  | Whether it is playing. |
| speed | number | 1 | — | — |  |  | Speed. |
| startTime | nil | — | 0 | — |  |  | Start of the played part of the clip, in seconds. |
| subtract | nil | — | — | — |  |  | Subtracts the reference pose from the track. |
| timePosition | number | 0 | 0 | — |  |  | Playback position in seconds. |
| weight | number | 1 | 0 | 1 |  |  | Blend weight of the track. |

## Own methods

- `advance` — source/engine/nodes/animation/animationTrack.lua:139
- `fade` — source/engine/nodes/animation/animationTrack.lua:65
- `getMarkerSignal` — source/engine/nodes/animation/animationTrack.lua:43
- `initialize` — source/engine/nodes/animation/animationTrack.lua:26
- `pause` — source/engine/nodes/animation/animationTrack.lua:113
- `play` — source/engine/nodes/animation/animationTrack.lua:92
- `range` — source/engine/nodes/animation/animationTrack.lua:83
- `resume` — source/engine/nodes/animation/animationTrack.lua:120
- `setPlaying` — source/engine/nodes/animation/animationTrack.lua:56
- `stop` — source/engine/nodes/animation/animationTrack.lua:128
<!-- generated:end -->
