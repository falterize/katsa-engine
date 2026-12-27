# Bone3D

*Node class*

A bone of a model skeleton. `transformPosition` and `transformRotation` offset it over the animated pose and bend the skin.

<!-- generated:begin -->
Base chain: Node3D → Node

## Properties (14)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | nil | — | — | — |  |  | Off: the node is skipped by the per-frame update (update, update3D, update2D). Its children are not disabled by it. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| position | userdata | Vector3(0, 0, 0) | — | — |  |  | Position in the parent space (Y up). For UI nodes see the UDim2 position of the layout. |
| rotation | userdata | Vector3(0, 0, 0) | — | — |  |  | Rotation in degrees. |
| scale | userdata | Vector3(1, 1, 1) | 1e-06 | — |  |  | Scale along each axis. |
| inheritScale | nil | — | — | — |  |  | Include spatial parent scale in this node frame and local translation. False strips parent scale; descendants inherit the resulting frame according to their own setting. Attachment3D defaults false. |
| layerGroup | nil | — | — | — | Default, Player, SceneCamera |  | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| transformPosition | table | {0, 0, 0} | — | — |  |  | Offset of the bone from its animated pose, in the bone frame (model units). It bends the skin. Zero together with the rotation costs nothing. |
| transformRotation | table | {0, 0, 0} | — | — |  |  | Rotation offset of the bone from its animated pose, in degrees, in the bone frame. It bends the skin. |
| restPosition | nil | — | — | — |  |  | Rest-pose position. |
| restRotation | nil | — | — | — |  |  | Rest-pose rotation. |
| restScale | nil | — | — | — |  |  | Rest-pose scale. |

## Own methods
<!-- generated:end -->
