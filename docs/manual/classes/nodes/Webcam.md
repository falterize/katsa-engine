# Webcam

*Node class*

Streams frames from a camera device. Needs the `mediaDevices` plugin.

<!-- generated:begin -->
Base chain: Node

## Properties (13)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | boolean | true | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Off: the node is skipped by the per-frame update (update, update3D, update2D). Its children are not disabled by it. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| active | boolean | false | — | — |  |  | Capture while this is on. |
| actualSize | table | {0, 0} | — | — |  |  | The size the camera really delivers. |
| device | string | 'Default' | — | — | Default |  | Webcam to use. Default is the first one the system lists. |
| fps | number | 30 | 1 | 120 |  |  | Requested frames per second. |
| height | number | 480 | 16 | 4096 |  |  | Requested picture height. |
| measuredFps | number | 0 | — | — |  |  | Frames per second received over the last second. |
| mirror | boolean | false | — | — |  |  | Flip the picture left to right (a selfie view). |
| status | string | 'stopped' | — | — |  |  | ready, stopped, or why the webcam cannot be used. |
| width | number | 640 | 16 | 4096 |  |  | Requested picture width in pixels. |

## Own methods

- `getImage` — source/plugins/media/mediaDevices/nodes/webcam.lua:86
- `getWebcam` — source/plugins/media/mediaDevices/nodes/webcam.lua:81
- `initialize` — source/engine/nodes/core/specialNode.lua:50
- `scriptUpdate` — source/plugins/media/mediaDevices/nodes/webcam.lua:101
- `update` — source/plugins/media/mediaDevices/nodes/webcam.lua:101
<!-- generated:end -->
