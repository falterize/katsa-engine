-- Filter: per-voice low/high/band pass.
return {
    name = 'SoundFilter',
    effectType = 'filter',
    category = 'tone',
    defaults = {
        filterType = 'Lowpass',
        highgain = 0.15,
        lowgain = 1,
    },
}
