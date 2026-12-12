# Bone3D

Base chain: Node3D → Node

## Properties (14)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | NO HINT |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | nil | — | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| replicated | boolean | false | — | — |  |  | NO HINT |
| position | userdata | Vector3(0, 0, 0) | — | — |  |  | NO HINT |
| rotation | userdata | Vector3(0, 0, 0) | — | — |  |  | NO HINT |
| scale | userdata | Vector3(1, 1, 1) | — | — |  |  | NO HINT |
| inheritScale | nil | — | — | — |  |  | Include spatial parent scale in this node frame and local translation. False strips parent scale; descendants inherit the resulting frame according to their own setting. Attachment3D defaults false. |
| layerGroup | nil | — | — | — | Default, Player, SceneCamera |  | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| transformPosition | table | {0, 0, 0} | — | — |  |  | Offset of the bone from its animated pose, in the bone frame (model units). It bends the skin. Zero together with the rotation costs nothing. |
| transformRotation | table | {0, 0, 0} | — | — |  |  | Rotation offset of the bone from its animated pose, in degrees, in the bone frame. It bends the skin. |
| restPosition | nil | — | — | — |  |  | NO HINT |
| restRotation | nil | — | — | — |  |  | NO HINT |
| restScale | nil | — | — | — |  |  | NO HINT |

## Own methods

