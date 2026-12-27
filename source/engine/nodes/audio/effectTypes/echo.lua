-- Echo: delayed repeats.
return {
    name = 'SoundEcho',
    effectType = 'echo',
    category = 'time',
    defaults = {
        delay = 0.15,
        tapDelay = 0.1,
        damping = 0.5,
        feedback = 0.4,
        spread = -1,
    },
    -- Own properties of the class, in Inspector order (nodes/core/properties.lua).
    properties = {
        { 'delay', type = 'number' },
        { 'tapDelay', type = 'number' },
        { 'damping', type = 'number' },
        { 'feedback', type = 'number' },
        { 'spread', type = 'number' },
    },
}
