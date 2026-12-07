# Instancing

Instancing draws many copies of one mesh in a single GPU call. Katsa has two levels:
the renderer groups identical `Mesh3D` nodes by itself, and `katsa.graphics.drawInstanced`
draws a mesh several times for your own render code.

## Automatic instancing of Mesh3D

Nothing has to be enabled. Opaque `Mesh3D` nodes that look the same are submitted as one
instanced draw, both in the main pass and in the shadow pass. Each node is still culled on its
own: a node that is out of view is left out of the group.

Position, rotation and scale differ per instance, so they never split a group. Nodes share a
group when all of these match:

- the geometry (`Mesh3D` shape or model part) and the `image`;
- the resolved material, including `color`, `surfaceAppearance` and the atlas settings
  (`imageMode`, `atlasFrame`, `atlasGrid`, `tileSize`, ...);
- `receiveShadow`, `doubleSided`, `alphaCutoff` and the effect switches (`lighting`, `shadows`,
  `fog`, `toneMapping`);
- the lights that influence the node;
- the opacity.

Measured with 21 cubes in one world (`--test-v109.instancing`):

| Scene | Draw calls |
| --- | --- |
| 1 cube | the same as 21 cubes with different position, size and rotation |
| 20 more cubes with one new colour | +1 |
| 20 more cubes, each with its own colour | +20 |
| 20 more cubes with `transparency = 0.5` | +20 (transparent meshes are not instanced) |

So to keep a scene cheap, give many objects the same material instead of tinting each one with
its own `color`. A forest of identical trees costs one call; a forest where every tree has a
slightly different tint costs one per tree.

Skinned meshes (with bones) are never grouped: each one is drawn on its own. Wireframe and
transparent draws take the normal path too.

Use the Stats panel (draw calls) or `katsa.graphics.getStats().drawcalls` to check a scene. The
profiler stage "Main submission" shows the CPU cost of submitting them.

## Drawing instances yourself

`katsa.graphics.drawInstanced(mesh, count, ...)` draws `mesh` `count` times. The extra
arguments are the transform of `graphics.draw` (`x, y, angle, sx, sy, ox, oy, kx, ky`).
Each copy gets its own `katsa_InstanceID` (0 to `count - 1`) in the vertex shader, and you can
feed per-instance data through attributes.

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

When the position follows from the index, no second mesh is needed:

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
**Katsa book** · chapter 4, Rendering · page 9 of 11

[← Level of detail: LODGroup](lod.md) · [Contents](../../book/README.md) · [v70 rendering, particles, UI and audio →](particlesShadows.md)
<!-- /book:nav -->
