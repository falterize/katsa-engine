# Models

Loading models made in Blender or another editor, and using what is in them.

**You will learn**

- `world:loadModel` and what it returns,
- finding parts by name, collision and level of detail from names,
- Blender files and other formats.

## Load a model

```lua
-- fragment
local root, model, meshes = world:loadModel('scene://models/crate.glb', {
    name = 'Crate',
    position = { 0, 0, 5 },
    scale = { 1, 1, 1 },
})
```

`loadModel` returns the named root `Node3D` (it owns the transform and the lifetime), the model instance (poses, tracks, bones) and the flat list of the `Mesh3D` nodes. Load a file twice to place it twice: the GPU data is shared, the instances are separate. Destroy the root and everything of the model goes. glTF (`.glb`, `.gltf`), OBJ with a basic MTL and Blender files are read at run time.

!!! warning
    glTF is authored with +Y up and the model's front toward +Z in the engine. Models that look the other way need a yaw of 180 on the root.

## What you get

A source node with one mesh becomes a `Mesh3D`; one with several materials stays a `Node3D` group with `Mesh3D` children; bones become `Bone3D`. Every node keeps the name of its glTF node, so the same part has the same name in every instance (a node with several materials names its meshes `<name>_Part1`, `<name>_Part2`...). To reach a part:

```lua
-- fragment
local wheel = root:find('Wheel', true)                      -- search by name, deeply
local hand = model.byNodeName['mixamorig:RightHand'].instance  -- a Bone3D
```

Parts can be moved, hidden and tinted like any node. A static asset has no animator; a skinned asset gets an `Animator` (see [Animation](11-animation.md)).

## Collision and LOD from names

If the world has physics, name objects in the editor with a suffix:

| Name | Result |
| --- | --- |
| `wall-col` | the mesh is drawn and also gets an exact static `Body3D` with a `Collider3D` |
| `wall-colonly` | the mesh is hidden and used for collision only; with a mesh named `wall` the collider joins it |
| `tree-lod0`, `tree-lod1`... | with the `lod` plugin the levels become one `LODGroup` ([LOD](09-lod-and-instancing.md)) |

Matching ignores letter case and Blender's `.001` suffix. `autoCollision = false` in the settings turns the naming off. The created bodies are listed in `model.collisionBodies`.

## Blender and others

A `.blend` file loads like a glb: Katsa asks an installed Blender (3.6 or newer, found through `KATSA_BLENDER`, `PATH` or the usual folder) to export it, and caches the result in the save folder. Players do not have Blender, so export when you ship: `python tools/build/packageKatsa.py --source <game> --convert-blend` stores a `.glb` next to each file, and Android needs it. FBX is converted offline with `tools/import/convertModel.py` through Blender. Materials keep base colour and alpha; other maps go through `SurfaceAppearance3D` ([Materials](04-materials.md)). The renderer is not a full PBR pipeline, and compressed glTF extensions need offline conversion.

!!! info "Real hardware"
    The Blender export and the packaging script were tested in the sandbox only for the glb cache path; Android loading of converted models is confirmed on a device.

**Next:** [Materials](04-materials.md).
