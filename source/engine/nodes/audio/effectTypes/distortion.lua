-- Distortion: waveshaping.
return {
    name = 'SoundDistortion',
    effectType = 'distortion',
    category = 'tone',
    defaults = {
        gain = 0.1,
        edge = 0.2,
    },
    -- Own properties of the class, in Inspector order (nodes/core/properties.lua).
    properties = {
        { 'gain', type = 'number' },
        { 'edge', type = 'number' },
    },
}
