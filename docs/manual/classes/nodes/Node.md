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

- `addTag` — source/engine/nodes/core/hierarchy.lua:231
- `attachment` — source/engine/nodes/core/baseNode.lua:235
- `attributeView` — source/engine/nodes/core/attributes.lua:141
- `clone` — source/engine/nodes/core/baseNode.lua:208
- `create` — source/engine/nodes/core/baseNode.lua:215
- `destroy` — source/engine/nodes/core/lifecycle.lua:44
- `find` — source/engine/nodes/core/hierarchy.lua:91
- `findAll` — source/engine/nodes/core/hierarchy.lua:40
- `findAncestor` — source/engine/nodes/core/hierarchy.lua:141
- `getAttribute` — source/engine/nodes/core/attributes.lua:89
- `getAttributeNames` — source/engine/nodes/core/attributes.lua:113
- `getAttributeSignal` — source/engine/nodes/core/attributes.lua:135
- `getAttributes` — source/engine/nodes/core/attributes.lua:101
- `getChildren` — source/engine/nodes/core/hierarchy.lua:9
- `getDescendants` — source/engine/nodes/core/hierarchy.lua:18
- `getFullName` — source/engine/nodes/core/hierarchy.lua:169
- `getPropertySignal` — source/engine/nodes/core/baseNode.lua:201
- `getTags` — source/engine/nodes/core/hierarchy.lua:258
- `hasTag` — source/engine/nodes/core/hierarchy.lua:253
- `isA` — source/engine/nodes/core/baseNode.lua:172
- `isAttributeReference` — source/engine/nodes/core/attributes.lua:128
- `isDescendantOf` — source/engine/nodes/core/hierarchy.lua:156
- `isStored` — source/engine/nodes/core/baseNode.lua:60
- `onDestroy` — source/engine/nodes/core/lifecycle.lua:8
- `own` — source/engine/nodes/core/lifecycle.lua:31
- `removeTag` — source/engine/nodes/core/hierarchy.lua:244
- `setAttribute` — source/engine/nodes/core/attributes.lua:39
- `setAttributeReference` — source/engine/nodes/core/attributes.lua:71
- `setParent` — source/engine/nodes/core/baseNode.lua:137
- `setProcess` — source/engine/nodes/core/baseNode.lua:73
- `trackConnection` — source/engine/nodes/core/lifecycle.lua:18
- `waitFor` — source/engine/nodes/core/hierarchy.lua:190
<!-- generated:end -->
