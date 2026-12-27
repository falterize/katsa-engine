-- Chorus: modulated delay.
return {
    name = 'SoundChorus',
    effectType = 'chorus',
    category = 'time',
    defaults = {
        waveform = 'Sine',
        rate = 1.1,
        depth = 0.3,
        feedback = 0.2,
        delay = 0.016,
    },
    -- Own properties of the class, in Inspector order (nodes/core/properties.lua).
    properties = {
        { 'waveform', type = 'string', options = { 'Sine', 'Triangle' } },
        { 'rate', type = 'number' },
        { 'depth', type = 'number' },
        { 'feedback', type = 'number' },
        { 'delay', type = 'number' },
    },
}
