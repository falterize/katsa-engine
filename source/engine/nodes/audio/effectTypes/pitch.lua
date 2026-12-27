-- Pitch: playback speed via Source:setPitch.
return {
    name = 'SoundPitch',
    effectType = 'pitch',
    category = 'pitch',
    defaults = {
        playbackSpeed = 1,
    },
    -- Own properties of the class, in Inspector order (nodes/core/properties.lua).
    properties = {
        { 'playbackSpeed', type = 'number', min = 0.01, max = 8 },
    },
}
