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

## Properties (23)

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
| volume | number | 1 | 0 | 1 |  |  | Loudness, 1 is the source level. |
| playbackSpeed | number | 1 | 0.01 | 8 |  |  | Playback speed multiplier, 1 is normal. |
| time | number | 0 | — | — |  |  | Playback position in seconds. |
| duration | number | 0 | — | — |  |  | Read-only length in seconds. |
| spatial | boolean | false | — | — |  |  | Position the sound in 3D. |
| stream | boolean | false | — | — |  |  | Stream from disk instead of loading it whole. |
| minDistance | number | 20 | 0 | — |  |  | Distance within which the sound plays at full volume. |
| maxDistance | number | 300 | 0 | — |  |  | Beyond this distance from the camera the node is hidden. 0 means no limit. |
| rolloff | string | 'LinearSquare' | — | — | Linear, LinearSquare, Inverse |  | How fast volume falls with distance. |
| stereoWidth | number | 4 | 0 | — |  |  | Stereo width of the sound. |
| group | nil | — | — | — |  |  | SoundGroup the sound plays through, besides the SoundGroup ancestors it has; its volume and effects apply. |
| timeScaled | boolean | true | — | — |  |  | Follow the time scale of the game clock and the world: slow motion lowers the pitch and a scale of 0 pauses the sound. Off for interface sounds and music. |
| status | string | 'Stopped' | — | — |  |  | Read-only text describing the current state of the node (for example why it is not working). |

## Own methods

- `clearQueue` — source/engine/nodes/audio/sound.lua:358
- `closeQueue` — source/engine/nodes/audio/sound.lua:326
- `feedHold` — source/engine/nodes/audio/sound.lua:374
- `feedStart` — source/engine/nodes/audio/sound.lua:366
- `getEnabled` — source/engine/nodes/audio/sound.lua:90
- `getQueueTime` — source/engine/nodes/audio/sound.lua:345
- `halt` — source/engine/nodes/audio/sound.lua:407
- `initialize` — source/engine/nodes/audio/sound.lua:111
- `isHeld` — source/engine/nodes/audio/sound.lua:352
- `isPlaying` — source/engine/nodes/audio/sound.lua:425
- `mount` — source/engine/nodes/audio/sound.lua:134
- `openQueue` — source/engine/nodes/audio/sound.lua:316
- `pause` — source/engine/nodes/audio/sound.lua:382
- `play` — source/engine/nodes/audio/sound.lua:257
- `queue` — source/engine/nodes/audio/sound.lua:336
- `seek` — source/engine/nodes/audio/sound.lua:430
- `setEnabled` — source/engine/nodes/audio/sound.lua:95
- `setPlaying` — source/engine/nodes/audio/sound.lua:103
- `start` — source/engine/nodes/audio/sound.lua:267
- `stop` — source/engine/nodes/audio/sound.lua:397
- `sync` — source/engine/nodes/audio/sound.lua:168
- `tell` — source/engine/nodes/audio/sound.lua:450
<!-- generated:end -->
