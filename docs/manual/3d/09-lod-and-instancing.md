# LOD and instancing

Drawing many things cheaply: fewer triangles far away, and one GPU call for many copies.

**You will learn**

- `LODGroup` and its two modes,
- cross-fades, billboards and cheaper far levels,
- how automatic instancing works and what breaks it.

## LODGroup

Level of detail is the `lod` plugin. Enable it in the scene's `conf.lua` or settings with `plugins = { lod = true }`; without it there is no `LODGroup` node.

An `LODGroup` is a `Node3D` that shows **one of its children at a time**. The children are the levels: the first is the most detailed, the next ones are coarser. It sets `visible` of the children, so put nothing else in it.

```lua
-- fragment
local tree = world:create('LODGroup', { name = 'Tree', mode = 'Distance', distances = { 25, 60, 150 } })
world:create('Mesh3D', { name = 'High', geometry = high }, tree)   -- level 0
world:create('Mesh3D', { name = 'Mid', geometry = mid }, tree)     -- level 1
world:create('Mesh3D', { name = 'Low', geometry = low }, tree)     -- level 2
```

Level 1 starts 25 units from the camera, level 2 at 60, and the whole group hides beyond 150 (the last number is optional: without it nothing hides). Hidden levels are not drawn and cast no shadows. If your model was authored with names such as `tree-lod0`, `tree-lod1`, `tree-lod2`, [loading it](03-models.md) builds the group for you.

| `mode` | Thresholds | Level `k + 1` starts when |
| --- | --- | --- |
| `Distance` (default) | `distances`, ascending world units | the camera is farther than the k-th number |
| `ScreenSize` | `screenSizes`, descending fractions | the group covers less than the k-th fraction of the screen height |

`ScreenSize` follows how big the group *looks*, so a large building changes level farther away than a small rock, whatever the field of view and the resolution. An empty list uses defaults taken from the group's size (`radius`).

## Tuning

| Property | Meaning |
| --- | --- |
| `bias` | above 1 lowers detail sooner (weak devices), below 1 keeps it longer; moves every switch point |
| `hysteresis` | a finer level returns only after passing its switch point by this fraction, so a group on the border does not flicker |
| `fadeTime` | seconds of cross-fade between levels; 0 switches at once. Keep it 0.2 to 0.5 |
| `forceLevel` | pins a level; -1 chooses by the camera |
| `shadowLevel` | the last level that casts shadows; -1 keeps every level as authored |
| `animationRates` | the `Animator.poseRate` per level, for example `60, 30, 10`: a far character updates its bones less often |
| `billboardImage` | adds a last, flat level that faces the camera: a picture for trees seen from far away |

`Environment.render.lodBias` multiplies the `bias` of every group, and the quality profiles set it (Low 1.5, Medium 1.2, High 1), so a phone drops detail sooner without touching a scene. The `stareShooter` example shows two rows of trees, with and without fade, each ending in a billboard.

## Automatic instancing

Nothing needs to be enabled. The renderer takes the visible opaque `Mesh3D` nodes of the frame and puts the ones that would be drawn identically into a group; a group is one instanced draw call. The shadow pass groups its casters the same way.

Position, rotation, scale and `size` never split a group: they go into each copy's matrix. Two nodes share a group only if their shape or model part, texture, `color`, `alphaCutoff`, `doubleSided`, `receiveShadow`, `transparency`, material and the set of lights are equal. Skinned meshes always draw alone, and transparent meshes are not instanced.

```lua
-- example
for i = 1, 20 do
    world:create('Mesh3D', { shape = 'Box', position = { i * 2, 0.5, 0 }, color = { 0.6, 0.6, 0.6 } })   -- one draw call
end
```

The cost is easy to see: twenty grey boxes are one call, twenty boxes each with its own tint are twenty. To keep a forest cheap give the trees the same material instead of tinting each one. Check with the draw calls in the Stats panel (F3) or `katsa.graphics.getStats().drawcalls`.

**Next:** [Decals and world-space panels](10-decals-and-panels.md).
