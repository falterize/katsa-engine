# Collider3D and attachment constraints

Collider3D is a child of Body3D. Use shape="Geometry", geometrySource pointing to
one Mesh3D, a whole Node3D model, or a model file path, and
collisionLevel="Trimesh", "Single Convex", "Simplified Convex", "Multiple Convex" or
"Bounding Box" (see `collisionLevels.md`). Bounding Box creates one box for the whole source; Single
Convex one hull; Trimesh thin triangle prisms and requires a Static body; Multiple
Convex cuts a concave model into several hulls. maxTriangles bounds the work. Skinned models
use bind geometry, not live GPU vertex deformation. Source transforms and geometry
changes rebuild cached shapes; stable geometry reuses them. Status reports invalid
or unavailable sources.

## Primitive shapes

Box, Sphere, Capsule, Cylinder and Cone are sized by `size`, in world units, the same way a
Mesh3D of that shape is:

| Shape | `size` |
| --- | --- |
| `Box` | edge lengths X, Y, Z |
| `Sphere` | diameters X, Y, Z |
| `Cylinder`, `Cone` | X and Z are the diameters, Y is the height |
| `Capsule` | X and Z are the diameters, Y is the total height (both end caps included) |

There is no radius or height property, and these shapes are always round, like a Roblox ball: a
Sphere uses the largest of X, Y, Z for all three, and a Capsule, Cylinder or Cone uses the larger of X
and Z for both diameters (Y stays the height). A size that is not round is fixed that way and the
console says so once, naming the collider and its body, also when the size is changed during play
(`Collider3D Egg (body Ball): Sphere size { 1, 2, 4 } is not round, so it is used as { 4, 4, 4 }`). A
capsule no taller than it is wide is a sphere. A stretched shape (an ellipsoid, a pancake) needs a
`Geometry` or `Points` collider with your own model, see `collisionLevels.md`.

```lua
-- fragment
world:create('Collider3D', { shape = 'Capsule', size = { 0.8, 1.8, 0.8 } }, body) -- a person
world:create('Collider3D', { shape = 'Sphere', size = { 2, 2, 2 } }, body)        -- a ball
```

## Model files

Geometry sources accept OBJ, GLB and glTF through the common model importer.
Paths support `scene://`, `shared://` and project-relative resources, including
resources inside a mounted scene archive. glTF external buffers/textures remain
relative to the glTF file. Existing importer restrictions and sidecars still apply.

```lua
local collider = world3D:create('Collider3D', {
    shape = 'Geometry',
    geometrySource = 'shared://models/examples/pyramid.obj',
    size = { 2, 2, 2 },
    collisionLevel = 'Single Convex',
}, body)
```

For a file source, Size multiplies the model's authored local dimensions; embedded
node transforms are preserved. For a node reference, dimensions come from the
source hierarchy as before. Collider Position and Rotation apply once as an
additional body-local offset in both cases. File collision uses the imported rest
geometry and does not follow skeletal animations.

Workspace's GeometrySource picker includes a Model path TextBox above the node
list. Enter a supported file path and confirm, or choose a live node. An empty
source disables that explicit collider until a source is assigned. Invalid file
edits report status and keep the last valid collider. Failed loads are cached;
change the source or reload the scene after repairing a previously invalid file.
No missing-model visual cube is substituted for collision.

Files are loaded once per source, with resources shared by the scene scope.
Stable sources reuse collected geometry and native shapes. No visible mesh or
animation controller is created for a collision-only model. The Collision Models
example demonstrates node references, direct file sources and baked Points.

For editable point extraction, see [point colliders](pointColliders.md).

## Attachment constraints

Create Attachment3D children beneath each Body3D (or a descendant, including Bone3D).
Create a constraint node in the same world and set attachment0 and attachment1 to
those attachments. Their positions and orientations define the joint frames.
Available classes: BallSocketConstraint3D, HingeConstraint3D, SliderConstraint3D,
CylindricalConstraint3D, UniversalConstraint3D, RagdollConstraint3D, WeldConstraint3D,
GenericConstraint3D, RopeConstraint3D and SpringConstraint3D. Each family lives in its own module under
`nodes/physics/3d/constraintTypes/` (hinge, slider, spring, ...) and registers through
`constraintTypes/init.lua`; add a family by adding a module and listing it there. Constraint3D is the configurable base. The inspector provides
reference pickers and applicable limits, motors and spring settings. Generic exposes
translation and rotation limits. Disabled or destroyed constraints remove their
native connection; attachment changes rebuild it. Rope/Spring use a radial impulse
solver and honor AllowCollision through their native connection.

The Animation & Physics Laboratory demonstrates all ten concrete constraints,
a bone-driven rope, an animated physical rig, rolling balls and an inclined ramp.

## Static triangle meshes

`{ shape = 'Mesh', vertices = { {x,y,z}, ... }, indices = { 1,2,3, ... } }` builds a static
triangle-mesh collider (Jolt backend, `Static` bodies only). Indices are 1-based, three per
triangle, and triangles must be wound counter-clockwise when seen from the side that should
collide: back faces are ignored, so a mesh viewed from behind lets bodies through. Use it for
terrain, ramps and level geometry; a dynamic body should use boxes, spheres, capsules or Convex.

<!-- book:nav -->
---
**Katsa book** · chapter 6, Physics · page 3 of 8

[← 3D physics backends](backends.md) · [Contents](../../book/README.md) · [Parallel physics →](parallel.md)
<!-- /book:nav -->
