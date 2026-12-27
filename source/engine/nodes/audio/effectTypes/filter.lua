-- Filter: per-voice low/high/band pass.
return {
    name = 'SoundFilter',
    effectType = 'filter',
    category = 'tone',
    defaults = {
        filterType = 'Lowpass',
        highGain = 0.15,
        lowGain = 1,
    },
    -- Own properties of the class, in Inspector order (nodes/core/properties.lua).
    properties = {
        { 'filterType', type = 'string', options = { 'Lowpass', 'Highpass', 'Bandpass' } },
        { 'gain', type = 'number' },
        { 'highGain', type = 'number' },
        { 'lowGain', type = 'number' },
    },
}
