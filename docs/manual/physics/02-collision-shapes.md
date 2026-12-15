# Collision shapes

Colliders for level geometry, models and points: exact, convex and cheap.

**You will learn**

- the `Geometry` collider and its detail levels,
- static triangle meshes,
- why shapes are round and how to get a stretched one.

## Geometry from a model

```lua
-- fragment
world:create('Collider3D', {
    shape = 'Geometry',
    geometrySource = 'scene://models/level.glb',   -- a Mesh3D node, a whole model node, or a file path
    collisionLevel = 'Trimesh',
}, body)
```

`geometrySource` is a node of the same world or a model path (glb, gltf, obj). For a file, `size` multiplies the model's authored size. The collider's own `position` and `rotation` apply once as an offset in the body. Files load once per source and the shapes are cached; changes to the source rebuild them.

| `collisionLevel` | Result | Use |
| --- | --- | --- |
| `Bounding Box` | one box for the whole source | the cheapest |
| `Single Convex` | one convex hull | a rock, a crate |
| `Simplified Convex` | a simplified hull | when the hull is too heavy |
| `Multiple Convex` | a concave model cut into several hulls | a dynamic L-shaped object |
| `Trimesh` | the exact triangles; **static bodies only** | level geometry, terrain |

`maxTriangles` bounds the work. Skinned models use their bind geometry, not the animated pose. A collision-only model never creates a visible mesh. `status` reports an invalid or unavailable source and the last valid shape stays.

## Static triangle meshes by hand

```lua
-- fragment
world:create('Collider3D', {
    shape = 'Mesh',
    vertices = { { 0, 0, 0 }, { 10, 0, 0 }, { 0, 0, 10 } },
    indices = { 1, 3, 2 },      -- 1-based, three per triangle
}, groundBody)
```

Triangles must be wound counter-clockwise seen from the side that should collide: back faces are ignored, so a mesh seen from behind lets bodies through. A dynamic body should use boxes, spheres, capsules or convex shapes.

## Points

`shape = 'Points'` is an editable point cloud (with optional triangle indices) in body-local coordinates, baked from a model or authored by hand. Extraction copies the vertices and never changes the render mesh.

## Round primitives

A `Sphere` uses the largest of its X, Y and Z for all three; a `Capsule`, `Cylinder` or `Cone` uses the larger of X and Z for both diameters. A `size` that is not round is fixed and the console says so once, naming the collider and its body. A capsule that is not taller than it is wide is a sphere. For a stretched shape (an egg, a pancake) use a `Geometry` or `Points` collider with your own model.

## Collision from names

If your model has parts named `wall-col` or `wall-colonly`, [loading it](../3d/03-models.md) creates these static bodies and colliders for you.

!!! tip
    Turn on the physics debug (F4, 3D Physics) to see the shapes. `Debug pose` shows them on the visuals (`Render`), at the newest solver step (`Solver`) or both.

**Next:** [Constraints](03-constraints.md).
