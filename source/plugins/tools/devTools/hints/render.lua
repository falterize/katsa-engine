-- Inspector descriptions of meshes, decals, surface and billboard UI, cameras and shaders.
-- Editor text only: the classes carry no hint of their own.
-- Shape: { ClassName = { property = 'text' } }; a subclass inherits its base class entries.
local Common = require('./common')

return {
    BillboardUI = {
        anchorPoint = 'Point of the node, in 0..1 of its own size, that `position` refers to.',
        debugEnabled = 'Draw debug information.',
        doubleSided = 'Draw both faces of every triangle.',
        maxDistance = 'Beyond this distance from the camera the node is hidden. 0 means no limit.',
        onTop = 'Draw above the rest of the scene.',
        pixelate = 'Draw with nearest-neighbour sampling instead of smoothing.',
        positionRelativeTo = 'Overrides the layout space of `position`.',
        relativeTo = 'Layout space the position and size are measured in.',
        screenPosition = 'Position on the screen.',
        size = 'Size of the node. UI nodes use a UDim2 (scale and pixels).',
        sizeMode = 'Whether `size` is in world units or screen pixels.',
        sizeRelativeTo = 'Overrides the layout space of `size`.',
        supportStatus = 'Read-only text telling whether the current hardware can do this.',
        zIndex = 'Draw order among siblings; larger draws on top.',
        offset = 'Anchor translation on the support-local X/Y/Z axes, in world units.',
    },
    PointLight3D = {
        enabled = 'Off: the light is ignored (it neither lights nor casts shadows).',
        radius = 'Radius of the full-strength core, in world units: inside it the light is not '
            .. 'attenuated, from there it fades linearly to nothing at `range`.',
    },
    SpotLight3D = {
        enabled = 'Off: the light is ignored (it neither lights nor casts shadows).',
        radius = 'Radius of the lit disc at distance `range`, in world units: with `range` it '
            .. 'sets the cone (half angle atan(radius / range)); the edge softens over the outer '
            .. 'quarter.',
    },
    Camera3D = {
        far = 'Far clip distance; must be above near.',
        fov = 'Vertical field of view in degrees.',
        near = 'Perspective near clip distance; must be below far.',
        projectionMode = 'Perspective shrinks distant objects; Orthographic keeps a constant '
            .. 'scale.',
    },
    Decal3D = {
        anchorPoint = 'Point of the node, in 0..1 of its own size, that `position` refers to.',
        color = 'Colour of the node.',
        doubleSided = 'Draw both faces of every triangle.',
        face = 'Face of the target surface the decal is projected onto.',
        fitMode = 'How the image is fitted to the node (for example stretch or tile).',
        image = 'Path of the image.',
        imageMode = 'How the image is interpreted: single image, atlas cell or XML sprite.',
        imageOffset = 'Offset of the image inside the decal.',
        imageRotation = 'Rotation of the image in degrees.',
        onTop = 'Draw above the rest of the scene.',
        pixelate = 'Draw with nearest-neighbour sampling instead of smoothing.',
        positionRelativeTo = 'Overrides the layout space of `position`.',
        relativeTo = 'Layout space the position and size are measured in.',
        size = 'Size of the node. UI nodes use a UDim2 (scale and pixels).',
        sizeRelativeTo = 'Overrides the layout space of `size`.',
        spatialPosition = 'Position in world space.',
        supportStatus = 'Read-only text telling whether the current hardware can do this.',
        surfaceOffset = 'Distance from the surface.',
        zIndex = 'Draw order among siblings; larger draws on top.',
        brightness = Common.shared.surfaceBrightness,
        lightInfluence = Common.shared.lightInfluence,
        maxDistance = Common.shared.renderRange,
    },
    Mesh3D = {
        canQuery = 'Whether pointer picking (clicks in a ViewportFrame, the editor) can hit the mesh. '
            .. 'Off for helpers such as gizmos and grids.',
        blend = 'Draw with alpha blending, sorted with the transparent objects (the glTF BLEND alpha mode).',
        surfaceAppearance = 'Creation only: the properties of a SurfaceAppearance3D child to create with the mesh.',
        alphaCutoff = 'Pixels with alpha below this value are discarded.',
        color = 'Colour of the node.',
        doubleSided = 'Draw both faces of every triangle.',
        geometry = 'Shape or geometry source of the mesh.',
        onTop = 'Draw above the rest of the scene.',
        shadowBoundsPadding = 'Extra space added around the shadow bounds.',
        size = 'Size of the node. UI nodes use a UDim2 (scale and pixels).',
        zIndex = 'Draw order among siblings; larger draws on top.',
        bonePaletteLimit = 'Requested bones per draw (1..32). Triangles keep all required '
            .. 'joints; smaller palettes may add draws.',
        effectiveBonePaletteLimit = 'Largest palette used; may exceed the request to preserve an '
            .. 'indivisible triangle.',
        lightInfluence = Common.shared.lightInfluence,
        maxBoneInfluences = 'Strongest weights retained per vertex (1..8), then normalized. '
            .. 'Imported data stays intact.',
        maxDistance = Common.shared.renderRange,
        shape = 'Built-in geometry: Box, Sphere, Capsule, Plane or Quad. Ignored when `geometry` '
            .. 'is set.',
        skinDrawCount = 'Draw pieces after applying skin limits.',
    },
    SurfaceAppearance3D = {
        alphaMode = 'How the material alpha is used.',
        color = 'Colour of the node.',
        colorMap = 'Base colour texture.',
        emissionColor = 'Colour of the emission.',
        emissionMap = 'Emission texture.',
        emissionStrength = 'Brightness of the emission.',
        fitMode = 'How the image is fitted to the node (for example stretch or tile).',
        imageMode = 'How the image is interpreted: single image, atlas cell or XML sprite.',
        metalness = 'Metalness, 0 dielectric to 1 metal.',
        metalnessMap = 'Metalness texture.',
        normalMap = 'Normal map texture.',
        normalScale = 'Strength of the normal map.',
        occlusionMap = 'Ambient occlusion texture.',
        occlusionStrength = 'Strength of the occlusion map.',
        pixelate = 'Draw with nearest-neighbour sampling instead of smoothing.',
        roughness = 'Surface roughness, 0 mirror to 1 matte.',
        roughnessMap = 'Roughness texture.',
        transparency = 'Material blend weight is 1-Transparency; active weights are normalized. '
            .. 'Mesh opacity remains separate.',
    },
    DirectionalLight3D = {
        enabled = 'Off: the light is ignored (it neither lights nor casts shadows).',
    },
    Shader3D = {
        animated = 'Updates the shader every frame.',
        boundsMode = 'How the render bounds of the shader are computed.',
        shaderLayer = 'Shader layer: priority and interactions with the other shaders and the '
            .. 'engine systems (lighting, shadows, fog) on the same objects.',
        layerGroup = 'Layer group of the shader: it acts on the objects (in its scope) whose '
            .. "group, or an ancestor's, interacts with this one, as a camera sees.",
        shaderPath = 'Path of the shader file.',
        uniforms = 'Values passed to the shader uniforms by name.',
        zIndex = 'Order among the shaders on the same node; larger runs later.',
        enabled = 'Off: the shader is not applied.',
        transparency = 'How much of what the shader is given shows through its result '
            .. '(0 = only the shader, 1 = as if it were not there: it does not run).',
    },
    SurfaceUI = {
        face = 'Face of the target surface the decal is projected onto.',
        spatialPosition = 'Position in world space.',
        surfaceOffset = 'Distance from the surface.',
    },
}
