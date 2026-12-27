# AnimationTrack

*Node class*

One playing clip with a speed, a time range, looping, fading and an optional bone mask.

<!-- generated:begin -->
Base chain: Node

## Properties (20)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | nil | — | — | — |  |  | Off: the node is skipped by the per-frame update (update, update3D, update2D). Its children are not disabled by it. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| playing | boolean | false | — | — |  |  | Whether it is playing. |
| speed | number | 1 | 0 | — |  |  | Speed. |
| looped | boolean | true | — | — |  |  | Restart at the end. |
| timePosition | number | 0 | 0 | — |  |  | Playback position in seconds. |
| weight | number | 1 | 0 | 1 |  |  | Blend weight of the track. |
| order | number | 0 | — | — |  |  | Sort order of the track; larger is applied later. |
| fadeIn | number | 0 | 0 | — |  |  | Seconds to fade the track in. |
| fadeOut | number | 0 | 0 | — |  |  | Seconds to fade the track out. |
| boneMask | table | {…} | — | — |  |  | Bones the track affects. Empty means all. |
| startTime | nil | — | 0 | — |  |  | Start of the played part of the clip, in seconds. |
| endTime | nil | — | 0 | — |  |  | End of the played part of the clip, in seconds. |
| loopMode | nil | — | — | — | Linear, PingPong |  | How the track loops. |
| additive | nil | — | — | — |  |  | Adds the track on top of other tracks. |
| subtract | nil | — | — | — |  |  | Subtracts the reference pose from the track. |
| additiveReference | nil | — | — | — | FirstFrame, Rest |  | Reference pose used by additive tracks. |
| clip | nil | — | — | — |  |  | The animation clip this track plays (the animator sets it when it loads the clip). |

## Own methods

- `advance` — source/engine/nodes/animation/animationTrack.lua:141
- `fade` — source/engine/nodes/animation/animationTrack.lua:67
- `getMarkerSignal` — source/engine/nodes/animation/animationTrack.lua:45
- `initialize` — source/engine/nodes/animation/animationTrack.lua:28
- `pause` — source/engine/nodes/animation/animationTrack.lua:115
- `play` — source/engine/nodes/animation/animationTrack.lua:94
- `range` — source/engine/nodes/animation/animationTrack.lua:85
- `resume` — source/engine/nodes/animation/animationTrack.lua:122
- `setPlaying` — source/engine/nodes/animation/animationTrack.lua:58
- `stop` — source/engine/nodes/animation/animationTrack.lua:130
<!-- generated:end -->
