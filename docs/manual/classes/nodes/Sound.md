# Sound

*Node class*

Plays an audio file, optionally positioned in 3D, with volume, speed, looping and streaming; also a queue for generated audio.

```lua
-- fragment
local sound = world:create('Sound', { source = 'shared://audio/effects/click.wav', spatial = true }, world)
sound.playing = true
```

<!-- generated:begin -->
Base chain: Node3D → Node

## Properties (21)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Off: the sound is silent (its gain is 0). |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| position | userdata | Vector3(0, 0, 0) | — | — |  |  | Position in the parent space (Y up). For UI nodes see the UDim2 position of the layout. |
| rotation | userdata | Vector3(0, 0, 0) | — | — |  |  | Rotation in degrees. |
| layerGroup | nil | — | — | — | Default, Player, SceneCamera |  | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| source | string | '' | — | — |  |  | File or object the node reads from. |
| playing | boolean | false | — | — |  |  | Whether it is playing. |
| looped | boolean | false | — | — |  |  | Restart at the end. |
| volume | number | 1 | — | — |  |  | Loudness, 1 is the source level. |
| playbackSpeed | number | 1 | — | — |  |  | Playback speed multiplier, 1 is normal. |
| time | number | 0 | — | — |  |  | Playback position in seconds. |
| duration | number | 0 | — | — |  |  | Read-only length in seconds. |
| spatial | boolean | false | — | — |  |  | Position the sound in 3D. |
| stream | boolean | false | — | — |  |  | Stream from disk instead of loading it whole. |
| minDistance | number | 20 | — | — |  |  | Distance within which the sound plays at full volume. |
| maxDistance | number | 300 | — | — |  |  | Beyond this distance from the camera the node is hidden. 0 means no limit. |
| rolloff | string | 'LinearSquare' | — | — | Linear, LinearSquare, Inverse |  | How fast volume falls with distance. |
| stereoWidth | number | 4 | — | — |  |  | Stereo width of the sound. |
| status | string | 'Stopped' | — | — |  |  | Read-only text describing the current state of the node (for example why it is not working). |

## Own methods

- `clearQueue` — source/engine/nodes/audio/sound.lua:332
- `closeQueue` — source/engine/nodes/audio/sound.lua:303
- `feedHold` — source/engine/nodes/audio/sound.lua:348
- `feedStart` — source/engine/nodes/audio/sound.lua:340
- `getEnabled` — source/engine/nodes/audio/sound.lua:73
- `getQueueTime` — source/engine/nodes/audio/sound.lua:319
- `halt` — source/engine/nodes/audio/sound.lua:381
- `initialize` — source/engine/nodes/audio/sound.lua:94
- `isHeld` — source/engine/nodes/audio/sound.lua:326
- `isPlaying` — source/engine/nodes/audio/sound.lua:399
- `mount` — source/engine/nodes/audio/sound.lua:117
- `openQueue` — source/engine/nodes/audio/sound.lua:295
- `pause` — source/engine/nodes/audio/sound.lua:356
- `play` — source/engine/nodes/audio/sound.lua:240
- `queue` — source/engine/nodes/audio/sound.lua:313
- `seek` — source/engine/nodes/audio/sound.lua:404
- `setEnabled` — source/engine/nodes/audio/sound.lua:78
- `setPlaying` — source/engine/nodes/audio/sound.lua:86
- `start` — source/engine/nodes/audio/sound.lua:250
- `stop` — source/engine/nodes/audio/sound.lua:371
- `sync` — source/engine/nodes/audio/sound.lua:151
- `tell` — source/engine/nodes/audio/sound.lua:422
<!-- generated:end -->
