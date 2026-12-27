-- Inspector descriptions of spatial properties. Editor text only.
-- Shape: { ClassName = { property = 'text' } }; a subclass inherits its base class entries.
return {
    Camera2D = {
        drawDistance = 'Largest distance from the camera that is drawn.',
        followTarget = 'Node the camera follows.',
        fov = 'Field of view in degrees.',
        referenceHeight = 'Height in pixels that corresponds to a zoom of 1.',
        zoom = 'Zoom factor, 1 is no zoom.',
    },
    Camera3D = {
        drawDistance = 'Largest distance from the camera that is drawn.',
        followMode = 'Camera follow style.',
        pitchLimit = 'Largest up or down look angle in degrees for `look` on a Free camera; empty '
            .. 'means no limit.',
    },
    Node2D = {
        position = 'Position in the parent space (Y up). For UI nodes see the UDim2 position of '
            .. 'the layout.',
        rotation = 'Rotation in degrees.',
        scale = 'Scale along each axis.',
        size = 'Size of the node. UI nodes use a UDim2 (scale and pixels).',
        transparency = '0 is opaque, 1 is invisible.',
    },
    Node3D = {
        poseMatrix = "Matrix applied before the node's own transform: the pose an imported model gives the node. Empty = none.",
        position = 'Position in the parent space (Y up). For UI nodes see the UDim2 position of '
            .. 'the layout.',
        rotation = 'Rotation in degrees.',
        scale = 'Scale along each axis.',
        transparency = '0 is opaque, 1 is invisible.',
    },
    World3D = {
        currentCamera = 'The camera that renders this world.',
        timeScale = 'Speed of this world clock, 1 is real time, 0 pauses (range 0..100).',
    },
}
