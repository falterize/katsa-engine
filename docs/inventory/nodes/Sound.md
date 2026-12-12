# Sound

Base chain: Node3D → Node

## Properties (21)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | NO HINT |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| replicated | boolean | false | — | — |  |  | NO HINT |
| position | userdata | Vector3(0, 0, 0) | — | — |  |  | NO HINT |
| rotation | userdata | Vector3(0, 0, 0) | — | — |  |  | NO HINT |
| layerGroup | nil | — | — | — | Default, Player, SceneCamera |  | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| source | string | '' | — | — |  |  | NO HINT |
| playing | boolean | false | — | — |  |  | NO HINT |
| looped | boolean | false | — | — |  |  | NO HINT |
| volume | number | 1 | — | — |  |  | NO HINT |
| playbackSpeed | number | 1 | — | — |  |  | NO HINT |
| time | number | 0 | — | — |  |  | NO HINT |
| duration | number | 0 | — | — |  |  | NO HINT |
| spatial | boolean | false | — | — |  |  | NO HINT |
| stream | boolean | false | — | — |  |  | NO HINT |
| minDistance | number | 20 | — | — |  |  | NO HINT |
| maxDistance | number | 300 | — | — |  |  | NO HINT |
| rolloff | string | 'LinearSquare' | — | — | Linear, LinearSquare, Inverse |  | NO HINT |
| stereoWidth | number | 4 | — | — |  |  | NO HINT |
| status | string | 'Stopped' | — | — |  |  | NO HINT |

## Own methods

- `clearQueue` — source/engine/nodes/audio/sound.lua:325
- `closeQueue` — source/engine/nodes/audio/sound.lua:296
- `feedHold` — source/engine/nodes/audio/sound.lua:339
- `feedStart` — source/engine/nodes/audio/sound.lua:333
- `getEnabled` — source/engine/nodes/audio/sound.lua:72
- `getQueueTime` — source/engine/nodes/audio/sound.lua:312
- `halt` — source/engine/nodes/audio/sound.lua:370
- `initialize` — source/engine/nodes/audio/sound.lua:91
- `isHeld` — source/engine/nodes/audio/sound.lua:319
- `isPlaying` — source/engine/nodes/audio/sound.lua:387
- `mount` — source/engine/nodes/audio/sound.lua:114
- `openQueue` — source/engine/nodes/audio/sound.lua:289
- `pause` — source/engine/nodes/audio/sound.lua:346
- `play` — source/engine/nodes/audio/sound.lua:234
- `queue` — source/engine/nodes/audio/sound.lua:306
- `seek` — source/engine/nodes/audio/sound.lua:391
- `setEnabled` — source/engine/nodes/audio/sound.lua:76
- `setPlaying` — source/engine/nodes/audio/sound.lua:83
- `start` — source/engine/nodes/audio/sound.lua:244
- `stop` — source/engine/nodes/audio/sound.lua:360
- `sync` — source/engine/nodes/audio/sound.lua:146
- `tell` — source/engine/nodes/audio/sound.lua:408
