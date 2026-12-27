-- Inspector descriptions of audio properties. Editor text only.
-- Shape: { ClassName = { property = 'text' } }; a subclass inherits its base class entries.
return {
    AudioListener = {
        status = 'Read-only text describing the current state of the node (for example why it is '
            .. 'not working).',
    },
    Sound = {
        timeScaled = 'Follow the time scale of the game clock and the world: slow motion lowers the '
            .. 'pitch and a scale of 0 pauses the sound. Off for interface sounds and music.',
        group = 'SoundGroup the sound plays through, besides the SoundGroup ancestors it has; its '
            .. 'volume and effects apply.',
        duration = 'Read-only length in seconds.',
        looped = 'Restart at the end.',
        maxDistance = 'Beyond this distance from the camera the node is hidden. 0 means no limit.',
        minDistance = 'Distance within which the sound plays at full volume.',
        playbackSpeed = 'Playback speed multiplier, 1 is normal.',
        playing = 'Whether it is playing.',
        rolloff = 'How fast volume falls with distance.',
        source = 'File or object the node reads from.',
        spatial = 'Position the sound in 3D.',
        status = 'Read-only text describing the current state of the node (for example why it is '
            .. 'not working).',
        stereoWidth = 'Stereo width of the sound.',
        stream = 'Stream from disk instead of loading it whole.',
        time = 'Playback position in seconds.',
        volume = 'Loudness, 1 is the source level.',
    },
    SoundChorus = {
        delay = 'Delay in seconds.',
        depth = 'Depth of the effect.',
        feedback = 'Amount fed back into the effect.',
        rate = 'Particles emitted per second.',
        waveform = 'Waveform of the modulation.',
    },
    SoundDistortion = {
        edge = 'Edge of the distortion.',
        gain = 'Gain of the effect.',
    },
    SoundEcho = {
        damping = 'Damping of the soft constraint.',
        delay = 'Delay in seconds.',
        feedback = 'Amount fed back into the effect.',
        spread = 'Cone angle of the emission in degrees.',
        tapDelay = 'Delay of the second echo tap in seconds.',
    },
    SoundEffect = {
        effectType = 'Kind of the effect.',
        status = 'Read-only text describing the current state of the node (for example why it is '
            .. 'not working).',
        volume = 'Loudness, 1 is the source level.',
    },
    SoundFilter = {
        filterType = 'Low-pass, high-pass or band-pass.',
        gain = 'Gain of the effect.',
        highGain = 'Gain of the high frequencies.',
        lowGain = 'Gain of the low frequencies.',
    },
    SoundGroup = {
        muted = 'Silences the group.',
        volume = 'Loudness, 1 is the source level.',
    },
    SoundPitch = {
        playbackSpeed = 'Playback speed multiplier, 1 is normal.',
    },
    SoundReverb = {
        decayTime = 'Reverb decay time in seconds.',
        density = 'Reverb density: how thickly the late reverb is packed with modes (1 is the '
            .. 'full effect).',
        diffusion = 'Echo density of the reverb.',
        gain = 'Gain of the effect.',
    },
}
