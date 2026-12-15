# Audio effects

Reverb, echo, filters and pitch as child nodes.

**You will learn**

- which effects exist,
- where to put them,
- their limits.

## Effects are children

An effect is a node placed **directly under** a `Sound` or a `SoundGroup`. It has `enabled` and `volume` and a read-only `status`.

```lua
-- fragment
local voice = world:create('Sound', { name = 'Voice', source = 'shared://audio/effects/click.wav' })
local reverb = world:create('SoundReverb', { decayTime = 1.8, gain = 0.35 }, voice)
local echo = world:create('SoundEcho', { delay = 0.2, feedback = 0.4 }, voice)
reverb.enabled = false          -- switch it without removing it
```

| Node | Main settings | What it does |
| --- | --- | --- |
| `SoundReverb` | `gain`, `decayTime`, `density`, `diffusion` | a room or a cave |
| `SoundEcho` | `delay`, `tapDelay`, `damping`, `feedback`, `spread` | repeats |
| `SoundChorus` | `waveform`, `rate`, `depth`, `feedback`, `delay` | a thicker, wobbling voice |
| `SoundDistortion` | `gain`, `edge` | a rough, overdriven sound |
| `SoundPitch` | `playbackSpeed` | multiplies the speed of the source, which changes the pitch and the duration (not a time stretch) |
| `SoundFilter` | `filterType`, `highGain`, `lowGain`, `volume` | low-pass, high-pass or band-pass: a muffled voice behind a wall |

Put an effect on a `SoundGroup` to apply it to every sound of that group: one reverb for the whole "inside the cave" part. Group effects share one native slot.

## Limits

- The reverb, echo, chorus and distortion are *sends* added to the dry sound, not a serial chain, and the device allows a limited number of sends per source (`katsa.audio.getMaxSourceEffects()`). Extra effects are skipped and `status` says so.
- The filter's `highGain` and `lowGain` are normalised gains, not frequencies in hertz.
- A shared tail of a group effect may ring on after one sound stops.
- Without effect support on the device (`katsa.audio.isEffectsSupported()` is false) the dry sound still plays.

The listening lab example plays a short probe with presets Dry, Reverb, Echo, Chorus, Distortion, Low and High pitch, Low-pass and Group reverb: open it to hear each setting.

!!! info "Real hardware"
    Effects depend on the device and OpenAL. The sandbox checks the state and the gains, not what you hear.

**Next:** [Effects: particles](../effects/01-particles.md).
