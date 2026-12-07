-- Echo: delayed repeats.
return {
    name = 'SoundEcho',
    effectType = 'echo',
    category = 'time',
    defaults = {
        delay = 0.15,
        tapdelay = 0.1,
        damping = 0.5,
        feedback = 0.4,
        spread = -1,
    },
}
