-- Inspector descriptions of lighting properties. Editor text only.
-- Shape: { ClassName = { property = 'text' } }; a subclass inherits its base class entries.
return {
    DirectionalLight3D = {
        color = 'Colour of the node.',
    },
    Environment = {
        ambient = 'Ambient light colour.',
        exposure = 'Exposure of tone mapping.',
        systemLayers = 'Engine layers drawn by this environment.',
        toneMapping = 'Tone-mapping operator.',
    },
    PointLight3D = {
        color = 'Colour of the node.',
        rainbow = 'Cycles the light colour over time.',
        range = 'Distance at which the light fades out.',
    },
    SpotLight3D = {
        color = 'Colour of the node.',
        rainbow = 'Cycles the light colour over time.',
        range = 'Distance at which the light fades out.',
    },
}
