# Meshes and shapes

`Mesh3D` draws a shape: a built-in one or your own geometry.

**You will learn**

- the built-in shapes and their sizes,
- colour, transparency and lighting,
- double-sided surfaces and the draw order.

## Built-in shapes

```lua
-- example
local floor = world:create('Mesh3D', { name = 'Floor', shape = 'Box', size = { 40, 1, 40 }, color = { 0.4, 0.5, 0.4 } })
local ball = world:create('Mesh3D', { name = 'Ball', shape = 'Sphere', size = { 2, 2, 2 }, position = { 0, 2, 0 } })
local person = world:create('Mesh3D', { name = 'Person', shape = 'Capsule', size = { 0.8, 1.8, 0.8 }, position = { 3, 1, 0 } })
local sign = world:create('Mesh3D', { name = 'Sign', shape = 'Quad', size = { 2, 1, 1 }, position = { -3, 2, 0 } })
```

| `shape` | `size` means |
| --- | --- |
| `Box` | edge lengths X, Y, Z |
| `Sphere` | diameters |
| `Capsule` | X and Z are the diameters, Y is the **total** height with both caps; the same convention as a `Collider3D` capsule, so mesh and collider match when you give them the same size |
| `Plane` | a flat rectangle in X and Z facing up (Y is ignored) |
| `Quad` | a flat rectangle in X and Y facing -Z (Z is ignored) |

A mesh never uses `scale` for its size: `size` sets the geometry, `scale` belongs to the hierarchy and multiplies everything below. Prefer `size`.

## Colour and light

- `color` is `{ r, g, b }` from 0 to 1 and multiplies the texture.
- `transparency` goes from 0 (opaque) to 1 (invisible). The opacity of a node is the product over its parents, so a faded parent fades its children; a fully transparent mesh leaves rendering and picking but keeps its physics.
- `lightInfluence` from 0 to 1: `0` is unlit (flat colour, no lights, shadows, fog or tone mapping), `1` is fully lit. Use `0` for signs and glowing screens.
- `castShadow` and `receiveShadow` choose whether the mesh writes into and reads from shadows.
- `doubleSided = true` draws both faces of every triangle: leaves, flags, a quad seen from behind. Single-sided is cheaper and the default.
- `alphaCutoff` discards pixels with alpha below the value, for leaf cards and fences.
- `maxDistance` stops drawing a mesh beyond a distance (0 means no limit): a cheap cull for small props.

## Order and layers

`zIndex` orders overlapping transparent meshes; `onTop = true` draws a mesh over the scene (a weapon in the hands, an outline). `layerGroup` is a named visibility group: a camera can show some groups and hide others, which is how a minimap camera ignores the roof.

## Your own geometry

`geometry` takes a table of vertices and indices (see the `engine.graphics.geometry.primitives` API page), or a model's mesh. Most games load models instead: [Models](03-models.md).

!!! tip
    Many identical meshes are drawn in one GPU call automatically (instancing): same shape, same colour and material, any position. Reuse shape and colour for a forest of rocks; each different colour is a new group.

**Next:** [Models](03-models.md).
