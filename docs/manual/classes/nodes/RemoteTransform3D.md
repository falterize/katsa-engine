# RemoteTransform3D

*Node class*

Copies its own pose onto another node every frame, by reference.

<!-- generated:begin -->
Base chain: Node3D → Node

## Properties (13)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| enabled | boolean | true | — | — |  |  | Off: the target keeps its own pose. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| position | userdata | Vector3(0, 0, 0) | — | — |  |  | Position in the parent space (Y up). For UI nodes see the UDim2 position of the layout. |
| rotation | userdata | Vector3(0, 0, 0) | — | — |  |  | Rotation in degrees. |
| scale | userdata | Vector3(1, 1, 1) | 1e-06 | — |  |  | Scale along each axis. |
| inheritScale | nil | — | — | — |  |  | Include spatial parent scale in this node frame and local translation. False strips parent scale; descendants inherit the resulting frame according to their own setting. Attachment3D defaults false. |
| source | nil | — | — | — |  |  | Node3D whose pose is copied. Empty: this node itself, so the node can sit under the source or anywhere else. |
| target | nil | — | — | — |  |  | Node3D that receives the pose. It stays where it is in the hierarchy; it must not be this node or one of its ancestors. |
| useGlobal | boolean | true | — | — |  |  | On: the world pose is copied (the target ends up at the same place in the world). Off: the local pose is copied. |
| updatePosition | boolean | true | — | — |  |  | Copy the position to the target. |
| updateRotation | boolean | true | — | — |  |  | Copy the rotation to the target. |
| updateScale | boolean | true | — | — |  |  | Copy the scale to the target. Body3D scale cannot change after creation. |

## Own methods

- `apply` — source/engine/nodes/spatial/remoteTransform3D.lua:84
- `initialize` — source/engine/nodes/spatial/remoteTransform3D.lua:35
- `mount` — source/engine/nodes/spatial/remoteTransform3D.lua:43
- `update` — source/engine/nodes/spatial/remoteTransform3D.lua:105
<!-- generated:end -->
