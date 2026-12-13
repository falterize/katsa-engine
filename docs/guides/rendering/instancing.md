# Instancing

Instancing draws many copies of one mesh in a single GPU call. Katsa has two levels:
the renderer groups identical `Mesh3D` nodes by itself, and `katsa.graphics.drawInstanced`
draws a mesh several times for your own render code.

<!-- diagram:instancing -->
<p align="center"><picture>
<source media="(prefers-color-scheme: dark)" srcset="../../images/diagrams/instancing-dark.png">
<img alt="Four different meshes need four draw calls; four identical meshes with different matrices are drawn by one drawInstanced call." src="../../images/diagrams/instancing-light.png" width="900">
</picture></p>
<!-- /diagram:instancing -->

## Automatic instancing of Mesh3D

Nothing has to be enabled. The renderer takes the visible opaque `Mesh3D` nodes of the frame and
puts nodes that would be drawn identically into one group. A group is one instanced draw call. The
shadow pass groups its casters the same way. Each node is still culled on its own: a node that is
out of view is not part of the group.

### How it works

1. For every node the renderer looks for an existing group whose first node (the example) is
   equal to it (`same` in `source/engine/graphics/pipeline/batches.lua`). It joins the first
   match, otherwise it starts a new group.
2. For each group it fills a small helper mesh with one vertex per node. The vertex holds that
   node's model matrix (`instanceRow1` to `instanceRow4`), its normal matrix and its light
   mask.
3. The helper mesh is attached to the shared geometry as `perinstance` attributes, the group is
   drawn with one `drawInstanced(geometry, nodeCount)`, and the attributes are detached.

Engine shaders read the matrix from those attributes instead of a per-draw uniform, so every node
keeps its own place in the world while the whole group costs one call.

### What may differ between nodes of one group

These values are stored per node, so they never split a group:

- `position`, `rotation`, `scale` and `size` (all end up in the model matrix);
- the normal matrix and the light mask, which come with the matrix.

### What must be equal

Two nodes share a group only when every item below is equal:

| Group | Compared values |
| --- | --- |
| Mesh and texture | the mesh drawn this frame (LOD level or model part), `geometry`, `image` |
| Material | the resolved material, `color` (all four channels), `alphaCutoff`, `doubleSided`, `receiveShadow` |
| Opacity | the render opacity (`transparency`) |
| Surface | `surfaceAppearance`: compatible scalar and vector settings, equal textures |
| Atlas and tiling | `imageMode`, `atlasFrame`, `atlasGrid`, `textureSize`, `textureOffset`, `tileSize`, `tileOffset` |
| Lighting | the set of lights that influence the node |
| Effect switches | `lighting`, `shadows`, `fog`, `toneMapping`: all on or off alike |

A node with a skeleton (`skin`) is only equal to itself, so it always sits in a group of its own.

### Cost of each difference

Measured with 21 cubes in one world (`--test-v109.instancing`):

| Scene | Draw calls |
| --- | --- |
| 1 cube | the same as 21 cubes with different position, `size`, `scale` and rotation |
| 20 more cubes with one new colour | +1 |
| 20 more cubes, each with its own colour | +20 |
| 20 more cubes with `transparency = 0.5` | +20 (transparent meshes are not instanced) |

To keep a scene cheap, give many objects the same material instead of tinting each one with its
own `color`. A forest of identical trees costs one call; a forest where every tree has a slightly
different tint costs one per tree.

To check a scene read `katsa.graphics.getStats().drawcalls` or the draw calls in the Stats panel.
The profiler stage "Main submission" shows the CPU cost of submitting them.

## Drawing instances yourself

`katsa.graphics.drawInstanced(mesh, count, ...)` draws `mesh` `count` times. The extra
arguments are the transform of `graphics.draw` (`x, y, angle, sx, sy, ox, oy, kx, ky`).
The vertex shader runs for every vertex once per copy. `katsa_InstanceID` is the number of the
copy being drawn (0 to `count - 1`; it is `gl_InstanceID` of OpenGL). The shader uses it, or
per-instance attributes, to place each copy. `drawInstanced` itself draws the copies identically
otherwise.

### Per-instance attributes

Put the instance data in a second mesh with one vertex per instance, attach it to the mesh you
draw with the step `'perinstance'`, and declare the same name as an `attribute` in the shader:

```lua
local graphics = katsa.graphics

-- The shape: two triangles that make a 6 x 6 square.
local square = graphics.newMesh({ { 'VertexPosition', 'float', 2 } }, {
    { 0, 0 }, { 6, 0 }, { 0, 6 },
    { 6, 0 }, { 0, 6 }, { 6, 6 },
}, 'triangles')

-- One vertex per instance: where its copy goes.
local offsets = graphics.newMesh({ { 'Offset', 'float', 2 } }, {
    { 2, 1 }, { 12, 1 }, { 22, 1 },
}, 'points')

local shader = graphics.newShader([[
attribute vec2 Offset;
vec4 position(mat4 transformProjection, vec4 vertexPosition) {
    return transformProjection * (vertexPosition + vec4(Offset, 0.0, 0.0));
}]])

square:attachAttribute('Offset', offsets, 'perinstance')
graphics.setShader(shader)
graphics.drawInstanced(square, 3)
graphics.setShader()
```

Update the instance data with `offsets:setVertices(...)`; the next draw uses it. Call
`square:detachAttribute('Offset')` when the mesh is drawn without instances again: an attached
per-instance attribute stays in effect for every later draw of that mesh.

`attachAttribute(name, other, step, attachName)` takes the attribute of `other` called
`attachName` (default: `name`). `step` is `'pervertex'` or `'perinstance'`.

### Without data: katsa_InstanceID

When the position follows from the copy number, no second mesh is needed:

```lua
local shader = graphics.newShader([[
vec4 position(mat4 transformProjection, vec4 vertexPosition) {
    float shift = float(katsa_InstanceID) * 10.0;
    return transformProjection * (vertexPosition + vec4(shift, 0.0, 0.0, 0.0));
}]])
```

### Notes

- The shader is a `newShader` shader (`position` and `effect` functions), not a Godot-style
  `Shader3D` file. `Shader3D` keeps working with the automatic instancing above.
- Drawing is one call, but the vertices are processed `count` times: it pays off for many
  copies of a small mesh.
- The transform arguments of `drawInstanced` apply to all copies alike.

The engine's own use is `source/engine/graphics/pipeline/batches.lua`: it keeps one mesh per
group with the rows `instanceRow1..4` (the model matrix), attaches it to the shared geometry,
draws, and detaches.

Tests: `validation/tests/versions/v109/instancing.lua` (flag `--test-v109.instancing`).

<!-- book:nav -->
---
**Katsa book** · chapter 4, Rendering · page 9 of 9

[← Level of detail: LODGroup](lod.md) · [Contents](../../book/README.md) · [Models, opacity and surface materials — v64 →](../import/models.md)
<!-- /book:nav -->
