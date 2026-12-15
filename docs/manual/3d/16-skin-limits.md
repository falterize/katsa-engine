# Skin limits

Trading deformation quality for speed on skinned meshes.

**You will learn**

- the two skin limits,
- how they change draw calls,
- how to apply them to a model.

## The properties

Each `Mesh3D` owns its skin quality settings. Bones keep their animation and hierarchy; the limits control how vertices use the skeleton.

| Property | Range, default | Behaviour |
| --- | --- | --- |
| `maxBoneInfluences` | integer 1 to 8, 8 | keep the strongest N imported weights per vertex and normalise their sum |
| `bonePaletteLimit` | integer 1 to 32, 32 | requested number of distinct bones in one GPU draw; smaller palettes split triangles into more draw pieces |
| `effectiveBonePaletteLimit` | read-only | the palette actually used after accounting for indivisible triangles |
| `skinDrawCount` | read-only | draw pieces generated for this mesh |

```lua
-- fragment
-- all skinned parts of one model instance
world:loadModel('assets/models/characters/player.glb', {
    name = 'Character',
    maxBoneInfluences = 2,
    bonePaletteLimit = 16,
})

-- or one mounted mesh, also at run time
mesh.maxBoneInfluences = 1
mesh.bonePaletteLimit = 8
```

## What to expect

- Geometry is rebuilt only when a limit changes, on the next draw. Setting 8 and 32 restores the original geometry exactly; raising a limit cannot invent weights the source does not have. Static meshes have no skin.
- One or two influences give rigid or rough bending: that changes deformation, not the animation clock. A smaller palette keeps the deformation and usually costs more draw calls: it is not a quality slider. No bone is removed.
- A triangle cannot be split between draws, so if it needs more bones than the limit, the effective limit rises to that count. Read `effectiveBonePaletteLimit`.
- The generated `Palette` children are internal draw pieces: edit the limits on the parent mesh. The GPU capacity stays 32 bones per draw.
- Changed caster poses refresh their shadow maps without waiting for `Shadows.updateHz`, so an old pose never shadows the new one.

**Next:** [Physics](../physics/01-bodies-and-colliders.md).
