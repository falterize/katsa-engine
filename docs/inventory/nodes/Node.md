# Node

Base chain: —

## Properties (4)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | NO HINT |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | nil | — | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| replicated | boolean | false | — | — |  |  | NO HINT |

## Own methods

- `addTag` — source/engine/nodes/core/hierarchy.lua:223
- `attachment` — source/engine/nodes/core/baseNode.lua:223
- `attributeView` — source/engine/nodes/core/attributes.lua:132
- `clone` — source/engine/nodes/core/baseNode.lua:198
- `connect` — source/engine/nodes/core/signals.lua:19
- `create` — source/engine/nodes/core/baseNode.lua:205
- `destroy` — source/engine/nodes/core/lifecycle.lua:38
- `emit` — source/engine/nodes/core/signals.lua:57
- `find` — source/engine/nodes/core/hierarchy.lua:86
- `findAll` — source/engine/nodes/core/hierarchy.lua:35
- `findAncestor` — source/engine/nodes/core/hierarchy.lua:136
- `getAttribute` — source/engine/nodes/core/attributes.lua:82
- `getAttributeNames` — source/engine/nodes/core/attributes.lua:106
- `getAttributes` — source/engine/nodes/core/attributes.lua:94
- `getChildren` — source/engine/nodes/core/hierarchy.lua:7
- `getDescendants` — source/engine/nodes/core/hierarchy.lua:15
- `getFullName` — source/engine/nodes/core/hierarchy.lua:163
- `getTags` — source/engine/nodes/core/hierarchy.lua:247
- `hasConnections` — source/engine/nodes/core/signals.lua:45
- `hasTag` — source/engine/nodes/core/hierarchy.lua:243
- `isA` — source/engine/nodes/core/baseNode.lua:169
- `isAttributeReference` — source/engine/nodes/core/attributes.lua:121
- `isDescendantOf` — source/engine/nodes/core/hierarchy.lua:150
- `isStored` — source/engine/nodes/core/baseNode.lua:60
- `onAttributeChanged` — source/engine/nodes/core/attributes.lua:126
- `onDestroy` — source/engine/nodes/core/lifecycle.lua:7
- `own` — source/engine/nodes/core/lifecycle.lua:27
- `removeTag` — source/engine/nodes/core/hierarchy.lua:235
- `setAttribute` — source/engine/nodes/core/attributes.lua:36
- `setAttributeReference` — source/engine/nodes/core/attributes.lua:66
- `setParent` — source/engine/nodes/core/baseNode.lua:135
- `setProcess` — source/engine/nodes/core/baseNode.lua:71
- `trackConnection` — source/engine/nodes/core/lifecycle.lua:16
- `waitFor` — source/engine/nodes/core/hierarchy.lua:184
