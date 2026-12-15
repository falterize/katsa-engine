# AnimationGraphNode

*Node class*

One node of an animation tree graph: a clip with its play mode, speed and loop settings.

<!-- generated:begin -->
Base chain: Node

## Properties (13)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | nil | — | — | — |  |  | Off: the node is skipped by the per-frame update (update, update3D, update2D). Its children are not disabled by it. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| clip | string | '' | — | — |  | type in Animation | Animation clip of the model this tree drives. |
| endTime | number | 0 | 0 | — |  | type in Animation | Seconds where the played part ends (0 = clip end). |
| loopMode | string | 'Linear' | — | — | None, Linear, PingPong | type in Animation | None plays once, Linear loops, PingPong turns around at the ends. |
| order | number | 0 | — | — |  | type in Animation | Layer of the clip; higher layers play over lower ones. |
| playMode | string | 'Forward' | — | — | Forward, Backward | type in Animation | Forward, or Backward from the end of the part. |
| speed | number | 1 | 0 | — |  | type in Animation | Playback speed of the clip. |
| startTime | number | 0 | 0 | — |  | type in Animation | Seconds where the played part starts (0 = clip start). |
| stretch | number | 1 | 0 | — |  | type in Animation | Extra speed factor of the played part of the clip. |
| type | string | 'Animation' | — | — | Animation, Blend, Blend1D, Blend2D, Blend3, Add2, Add3, Sub2, OneShot, Transition, TimeScale, TimeSeek, StateMachine |  | Kind of graph node. The children are its inputs, in order (Blend: a, b; Add2: base, add; OneShot: input, shot). |

## Own methods

- `initialize` — source/engine/nodes/animation/animationGraphNode.lua:138
<!-- generated:end -->
