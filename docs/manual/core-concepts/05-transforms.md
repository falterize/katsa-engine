# Transforms

Where a node is, how it is turned and how big it is, and how a child follows its parent.

**You will learn**

- the coordinate system and the units,
- local and world space,
- how to move a node to another parent without it jumping.

## The basics

Every spatial node has `position`, `rotation` and `scale`, relative to its parent. In 3D: +X right, +Y up, +Z forward; angles in **degrees**; `scale` multiplies the whole branch. In 2D: Y up, `rotation` is one number in degrees (counterclockwise), the position is the center.

```lua
-- example
local arm = world:create('Node3D', { name = 'Arm', position = { 2, 0, 0 }, rotation = { 0, 90, 0 } })
local hand = world:create('Node3D', { name = 'Hand', position = { 0, 0, 1 } }, arm)
local p = hand:getWorldTransform().position
print(p[1], p[2], p[3])
```

`getWorldTransform()` returns a new table with `position`, `rotation` and `scale` in world space; `setWorldTransform(pose)` places a node in world space whatever its parents are.

## Local and world

A node's `position` is *local*: it is measured in the space of its parent. When the parent moves, the child moves with it and its `position` does not change. Convert points between the spaces:

```lua
-- example
local box = world:create('Node3D', { position = { 10, 0, 0 }, rotation = { 0, 90, 0 } })
local world_point = box:pointToWorldSpace({ 0, 0, 5 })
local local_point = box:pointToLocalSpace(world_point)
print(local_point[1], local_point[2], local_point[3]) -- 0  0  5
```

`pointToWorldSpace` includes the translation; `vectorToWorldSpace` is for directions and leaves it out. A `Node2D` has the same four calls with `{ x, y }` tables.

## Exact and drawn poses

Physics moves bodies in fixed steps, and with `interpolate = true` the picture is drawn between the last two steps. A body therefore has two poses in a frame:

| Exact (the last physics step) | Drawn (this frame) |
| --- | --- |
| `getWorldPosition()`, `getWorldCFrame()`, `getWorldMatrix()` | `getRenderWorldPosition()`, `getRenderWorldCFrame()`, `getRenderWorldMatrix()` |
| 2D: `getWorldPose()` (x, y, angle) | 2D: `getRenderWorldPose()` |

Use the exact pose for game logic: rays, distances, spawning. Use the drawn one for what must stay glued to the picture, such as a camera that follows a body or a marker over it; following the exact pose makes them shake against the body. A node that physics does not move has one pose, and both calls return it.

## Moving a node to another parent

Assigning `node.parent` keeps the **local** pose: the node jumps if the new parent is elsewhere. To keep it where it is in the world:

```lua
-- example
local a = world:create('Node3D', { name = 'A', position = { 5, 0, 0 } })
local b = world:create('Node3D', { name = 'B', position = { -5, 0, 0 } })
local item = world:create('Node3D', { name = 'Item', position = { 1, 0, 0 } }, a)
item:setParent(b, { keepWorldTransform = true })
print(item:getWorldTransform().position[1], item.position[1]) -- 6  11
```

## CFrame

A `CFrame` is a rigid pose (a position and a rotation, no scale). `node.cframe` is the local one and `node.worldCFrame` the one in the world; writing keeps the node's scale.

```lua
-- example
local marker = world:create('Node3D', { name = 'Marker' })
marker.worldCFrame = CFrame.new(0, 5, 0)
print(marker.position[2]) -- 5
```

!!! note
    Zero or negative scales are not supported. `Mesh3D.size` is the size of the geometry and is not inherited by children; `scale` is.

**Next:** [Signals](06-signals.md).
