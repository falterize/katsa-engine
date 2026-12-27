-- Reverb: room tail.
return {
    name = 'SoundReverb',
    effectType = 'reverb',
    category = 'space',
    defaults = {
        gain = 0.35,
        decayTime = 1.8,
        density = 1,
        diffusion = 1,
    },
    -- Own properties of the class, in Inspector order (nodes/core/properties.lua).
    properties = {
        { 'gain', type = 'number' },
        { 'density', type = 'number', min = 0 },
        { 'diffusion', type = 'number' },
        { 'decayTime', type = 'number' },
    },
}
