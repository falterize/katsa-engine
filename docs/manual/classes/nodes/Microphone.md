# Microphone

*Node class*

Captures sound from a microphone and reports its level. Needs the `mediaDevices` plugin.

<!-- generated:begin -->
Base chain: Node

## Properties (10)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | boolean | true | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Off: the node is skipped by the per-frame update (update, update3D, update2D). Its children are not disabled by it. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| active | boolean | false | — | — |  |  | Record while this is on. |
| device | string | 'Default' | — | — | Default, ALSA Default |  | Microphone to record from. Default is the one the system uses. |
| gain | number | 1 | 0 | 8 |  |  | Volume applied to what read() returns. |
| level | number | 0 | — | — |  |  | Loudness of the last frame, 0 to 1. |
| sampleRate | number | 12000 | 8000 | 48000 |  |  | Samples per second (mono, 16 bit). 12000 is enough for speech. |
| status | string | 'stopped' | — | — |  |  | ready, stopped, or why the microphone cannot be used. |

## Own methods

- `getMicrophone` — source/plugins/media/mediaDevices/nodes/microphone.lua:71
- `initialize` — source/engine/nodes/core/specialNode.lua:56
- `read` — source/plugins/media/mediaDevices/nodes/microphone.lua:95
- `scriptUpdate` — source/plugins/media/mediaDevices/nodes/microphone.lua:111
- `update` — source/plugins/media/mediaDevices/nodes/microphone.lua:111
<!-- generated:end -->
