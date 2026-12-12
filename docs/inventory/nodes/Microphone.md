# Microphone

Base chain: Node

## Properties (10)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | NO HINT |
| visible | boolean | true | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| replicated | boolean | false | — | — |  |  | NO HINT |
| active | boolean | false | — | — |  |  | Record while this is on. |
| device | string | 'Default' | — | — | Default, ALSA Default |  | Microphone to record from. Default is the one the system uses. |
| gain | number | 1 | 0 | 8 |  |  | Volume applied to what read() returns. |
| level | number | 0 | — | — |  |  | Loudness of the last frame, 0 to 1. |
| sampleRate | number | 12000 | 8000 | 48000 |  |  | Samples per second (mono, 16 bit). 12000 is enough for speech. |
| status | string | 'stopped' | — | — |  |  | ready, stopped, or why the microphone cannot be used. |

## Own methods

- `getMicrophone` — source/plugins/media/mediaDevices/nodes/microphone.lua:71
- `initialize` — source/engine/nodes/core/specialNode.lua:50
- `read` — source/plugins/media/mediaDevices/nodes/microphone.lua:95
- `scriptUpdate` — source/plugins/media/mediaDevices/nodes/microphone.lua:111
- `update` — source/plugins/media/mediaDevices/nodes/microphone.lua:111
