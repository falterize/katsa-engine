# Node

*Node class*

The base of every object in a scene: a name, a parent, children, tags, attributes, signals and the lifecycle hooks. Every other class extends it.

```lua
-- fragment
local group = world:create('Node3D', { name = 'Enemies' })
local child = world:create('Mesh3D', { name = 'Enemy1' }, group)
group:addTag('hostile')
child:setAttribute('hp', 3)
child:destroy()
```

<!-- generated:begin -->
Base chain: —

## Properties (4)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | nil | — | — | — |  |  | Off: the node is skipped by the per-frame update (update, update3D, update2D). Its children are not disabled by it. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |

## Own methods

- `addTag` — source/engine/nodes/core/hierarchy.lua:230
- `attachment` — source/engine/nodes/core/baseNode.lua:230
- `attributeView` — source/engine/nodes/core/attributes.lua:140
- `clone` — source/engine/nodes/core/baseNode.lua:203
- `connect` — source/engine/nodes/core/signals.lua:46
- `create` — source/engine/nodes/core/baseNode.lua:210
- `destroy` — source/engine/nodes/core/lifecycle.lua:44
- `emit` — source/engine/nodes/core/signals.lua:97
- `find` — source/engine/nodes/core/hierarchy.lua:90
- `findAll` — source/engine/nodes/core/hierarchy.lua:39
- `findAncestor` — source/engine/nodes/core/hierarchy.lua:140
- `getAttribute` — source/engine/nodes/core/attributes.lua:88
- `getAttributeNames` — source/engine/nodes/core/attributes.lua:112
- `getAttributes` — source/engine/nodes/core/attributes.lua:100
- `getChildren` — source/engine/nodes/core/hierarchy.lua:8
- `getDescendants` — source/engine/nodes/core/hierarchy.lua:17
- `getFullName` — source/engine/nodes/core/hierarchy.lua:168
- `getTags` — source/engine/nodes/core/hierarchy.lua:257
- `hasConnections` — source/engine/nodes/core/signals.lua:83
- `hasTag` — source/engine/nodes/core/hierarchy.lua:252
- `isA` — source/engine/nodes/core/baseNode.lua:174
- `isAttributeReference` — source/engine/nodes/core/attributes.lua:127
- `isDescendantOf` — source/engine/nodes/core/hierarchy.lua:155
- `isStored` — source/engine/nodes/core/baseNode.lua:60
- `onAttributeChanged` — source/engine/nodes/core/attributes.lua:134
- `onDestroy` — source/engine/nodes/core/lifecycle.lua:8
- `own` — source/engine/nodes/core/lifecycle.lua:31
- `removeTag` — source/engine/nodes/core/hierarchy.lua:243
- `setAttribute` — source/engine/nodes/core/attributes.lua:38
- `setAttributeReference` — source/engine/nodes/core/attributes.lua:70
- `setParent` — source/engine/nodes/core/baseNode.lua:139
- `setProcess` — source/engine/nodes/core/baseNode.lua:73
- `trackConnection` — source/engine/nodes/core/lifecycle.lua:18
- `waitFor` — source/engine/nodes/core/hierarchy.lua:189
<!-- generated:end -->
