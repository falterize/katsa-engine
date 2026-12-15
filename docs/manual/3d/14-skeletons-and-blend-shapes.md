# Skeletons and blend shapes

Bending a mesh by hand: bones that you pose from code, and morph targets such as a smile.

**You will learn**

- `Bone3D` and attaching things to bones,
- `Bone3D.transform`,
- blend shapes from Blender shape keys,
- ragdolls.

## Bones

Every bone of a skinned model is a `Bone3D` node. Move **what is attached** to a bone, such as a weapon in the hand, with an `Attachment3D` child:

```lua
-- fragment
local hand = model.byNodeName['mixamorig:RightHand'].instance
local grip = world:create('Attachment3D', { name = 'WeaponGrip', position = { 0, 3, 0 } }, hand)
sword.parent = grip
```

`Position`, `Rotation` and `Scale` of a bone move the node and its children but not the skin: the skin follows the animated skeleton. To bend the mesh, set the **`transform`** of the bone, an offset on top of the animated pose in the bone's own frame:

```lua
-- fragment
local head = model.byNodeName['mixamorig:Head'].instance
head.transform = CFrame.angles(0, math.rad(35), 0)    -- turn the head over the animation
head.transform = CFrame.new(0, 0, 0)                   -- back to pure animation
```

`transformPosition` (model units) and `transformRotation` (degrees) are the two parts of `transform` and appear in the inspector. The offset is applied once per pose evaluation, before IK, so it never accumulates. Only bones with a non-zero offset cost anything. `bone.cframe` and `bone.worldCFrame` return the pose including the offset.

## Blend shapes

glTF morph targets import as blend shapes. In Blender they are the **Shape Keys**; export glTF 2.0 with *Shape Keys* enabled. Indices are 1-based, and a shape is addressed by name or by index.

```lua
-- fragment
local _, _, meshes = world:loadModel('scene://models/face.glb', { name = 'Face' })
local face = meshes[1]
print(face:getBlendShapeCount())            -- 0 for a mesh without shapes
face:setBlendShapeValue('Smile', 0.7)       -- weight, usually 0 to 1
print(face:findBlendShapeByName('Smile'), face:getBlendShapeValue('Smile'))
```

An unknown name is an error. All draws of one glTF mesh share the weights, so setting one updates them all. A clip with a `weights` channel animates the shapes through the `Animator`; a shape no track animates keeps the value you set, so a clip and your script can drive different shapes of one face.

The cost is `vertices x active shapes` on the CPU plus one upload per changed mesh per frame; shapes at weight 0 are skipped. Tangent deltas are ignored.

## Ragdolls

The `ragdoll` plugin (`plugins = { ragdoll = true }`) turns a humanoid skinned model into physical bodies:

```lua
-- fragment
local ragdoll = world:create('Ragdoll3D', { name = 'PlayerRagdoll', source = playerBody }, model.root)
ragdoll.active = true          -- builds a capsule body per segment, joined by constraints
local pelvis = ragdoll:getBody('Hips')
```

While `active`, physics drives the bones; switching it off removes the bodies and the animation takes over. `source` gives the initial velocity, `jointLimit` bounds the swing in degrees, and `status` says why a model could not start (an unrecognised skeleton). Segments: `Hips`, `Chest`, `Head`, and `UpperArm`, `Forearm`, `Hand`, `Thigh`, `Shin`, `Foot` with an `L` or `R` suffix.

**Next:** [Render quality](15-render-quality.md).
