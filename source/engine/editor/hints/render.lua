-- Inspector descriptions of meshes, decals, surface and billboard UI, cameras and shaders.
-- Editor text only: the classes carry no hint of their own.
-- Shape: { ClassName = { property = 'text' } }; a subclass inherits its base class entries.
local Common = require('./common')

return {
    BillboardUI = {
        offset = 'Anchor translation on the support-local X/Y/Z axes, in world units.',
    },
    PointLight3D = {
        enabled = 'Off: the light is ignored (it neither lights nor casts shadows).',
        radius = 'Radius of the full-strength core, in world units: inside it the light is not '
            .. 'attenuated, from there it fades linearly to nothing at `range`.',
    },
    SpotLight3D = {
        enabled = 'Off: the light is ignored (it neither lights nor casts shadows).',
        radius = 'Radius of the lit disc at distance `range`, in world units: with `range` it sets '
            .. 'the cone (half angle atan(radius / range)); the edge softens over the outer quarter.',
    },
    Camera3D = {
        far = 'Far clip distance; must be above near.',
        fov = 'Vertical field of view in degrees.',
        near = 'Perspective near clip distance; must be below far.',
        projectionMode = 'Perspective shrinks distant objects; Orthographic keeps a constant '
            .. 'scale.',
    },
    Decal3D = {
        brightness = Common.shared.surfaceBrightness,
        lightInfluence = Common.shared.lightInfluence,
        maxDistance = Common.shared.renderRange,
    },
    Mesh3D = {
        bonePaletteLimit = 'Requested bones per draw (1..32). Triangles keep all required '
            .. 'joints; smaller palettes may add draws.',
        effectiveBonePaletteLimit = 'Largest palette used; may exceed the request to preserve '
            .. 'an indivisible triangle.',
        lightInfluence = Common.shared.lightInfluence,
        maxBoneInfluences = 'Strongest weights retained per vertex (1..8), then normalized. '
            .. 'Imported data stays intact.',
        maxDistance = Common.shared.renderRange,
        shape = 'Built-in geometry: Box, Sphere, Capsule, Plane or Quad. Ignored when `geometry` is '
            .. 'set.',
        skinDrawCount = 'Draw pieces after applying skin limits.',
    },
    SurfaceAppearance3D = {
        transparency = 'Material blend weight is 1-Transparency; active weights are normalized. '
            .. 'Mesh opacity remains separate.',
    },
    DirectionalLight3D = {
        enabled = 'Off: the light is ignored (it neither lights nor casts shadows).',
    },
    Shader3D = {
        enabled = 'Off: the shader is not applied.',
    },
}
