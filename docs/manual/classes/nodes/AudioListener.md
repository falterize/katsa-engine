# AudioListener

*Node class*

The ears of the 3D audio: the pose from which spatial sounds are heard.

<!-- generated:begin -->
Base chain: Node3D → Node

## Properties (8)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Off: this listener is skipped; the first enabled AudioListener receives sound. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| position | userdata | Vector3(0, 0, 0) | — | — |  |  | Position in the parent space (Y up). For UI nodes see the UDim2 position of the layout. |
| rotation | userdata | Vector3(0, 0, 0) | — | — |  |  | Rotation in degrees. |
| layerGroup | nil | — | — | — | Default, Player, SceneCamera |  | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| status | string | 'Idle' | — | — |  |  | Read-only text describing the current state of the node (for example why it is not working). |

## Own methods

- `getPose` — source/engine/nodes/audio/audioListener.lua:38
- `initialize` — source/engine/nodes/audio/audioListener.lua:10
- `mount` — source/engine/nodes/audio/audioListener.lua:15
<!-- generated:end -->
