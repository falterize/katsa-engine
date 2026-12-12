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
}
