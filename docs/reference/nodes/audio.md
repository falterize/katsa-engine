# Audio

Sounds, groups, effects and the listener.


Node index: [AudioListener](#audiolistener), [Sound](#sound), [SoundChorus](#soundchorus), [SoundDistortion](#sounddistortion), [SoundEcho](#soundecho), [SoundEffect](#soundeffect), [SoundFilter](#soundfilter), [SoundGroup](#soundgroup), [SoundPitch](#soundpitch), [SoundReverb](#soundreverb)

### AudioListener

Places the ears of the scene; the first enabled listener decides what is heard.

Base class and inherited properties: [Node3D](spatial.md#node3d) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `status` | — | — | — | Read-only text describing the current state of the node (for example why it is not working). |

Methods:

- `AudioListener:getPose(position, forward, up)` — Position, forward (+Z) and up (+Y) of the listener in world space.

### Sound

A sound source: a file, volume, pitch, looping and optional 3D positioning.

Base class and inherited properties: [Node3D](spatial.md#node3d) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `source` | — | — | — | File or object the node reads from. |
| `playing` | — | — | — | Whether it is playing. |
| `looped` | — | — | — | Restart at the end. |
| `volume` | — | — | — | Loudness, 1 is the source level. |
| `playbackSpeed` | — | — | — | Playback speed multiplier, 1 is normal. |
| `time` | — | — | — | Playback position in seconds. |
| `duration` | — | — | — | Read-only length in seconds. |
| `spatial` | — | — | — | Position the sound in 3D. |
| `stream` | — | — | — | Stream from disk instead of loading it whole. |
| `minDistance` | — | — | — | Distance within which the sound plays at full volume. |
| `maxDistance` | — | — | — | Beyond this distance from the camera the node is hidden. 0 means no limit. |
| `rolloff` | string | — | `Linear`, `LinearSquare`, `Inverse` | How fast volume falls with distance. |
| `stereoWidth` | — | — | — | Stereo width of the sound. |
| `status` | — | — | — | Read-only text describing the current state of the node (for example why it is not working). |

Methods:

- `Sound:clearQueue()` — Drops everything queued and restarts the media clock (a seek).
- `Sound:closeQueue()`
- `Sound:feedHold()`
- `Sound:feedStart()` — The linked video's side of play/pause: the voice follows, the `playing` flag is the video's.
- `Sound:getEnabled()`
- `Sound:getQueueTime()` — Seconds of queued audio played since the start or the last clearQueue (a media clock).
- `Sound:halt()` — Releases the voice (a linked Sound's own stop; the video's queue stays with the node).
- `Sound:isHeld()` — True while the voice is paused by the engine (game pause, a time scale of 0), not by the feeder running dry: a media clock should stand still then.
- `Sound:isPlaying()`
- `Sound:openQueue(sampleRate, channels)` — Live sound: instead of a file, the node plays PCM that code feeds into a queue (a VideoFrame's audio track). The voice still goes through the node's volume, groups, effects, pitch and spatial settings. `channels` is 1 (positional when `spatial`) or 2; the queue lives until the node does.
- `Sound:pause()`
- `Sound:play()`
- `Sound:queue(pcm, count)` — Appends `count` int16 frames (interleaved for stereo) to the live queue.
- `Sound:seek(seconds)`
- `Sound:setEnabled(value)`
- `Sound:setPlaying(value)`
- `Sound:start()` — Creates (or resumes) the voice: what play() does for a Sound that is not linked.
- `Sound:stop()`
- `Sound:sync(deferApply)`
- `Sound:tell()`

### SoundChorus

Chorus effect for a Sound or SoundGroup.

Base class and inherited properties: [SoundEffect](audio.md#soundeffect) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `waveform` | string | — | `sine`, `triangle` | Waveform of the modulation. |
| `rate` | — | — | — | Particles emitted per second. |
| `depth` | — | — | — | Depth of the effect. |
| `feedback` | — | — | — | Amount fed back into the effect. |
| `delay` | — | — | — | Delay in seconds. |

### SoundDistortion

Distortion effect for a Sound or SoundGroup.

Base class and inherited properties: [SoundEffect](audio.md#soundeffect) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `gain` | — | — | — | Gain of the effect. |
| `edge` | — | — | — | Edge of the distortion. |

### SoundEcho

Echo effect for a Sound or SoundGroup.

Base class and inherited properties: [SoundEffect](audio.md#soundeffect) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `delay` | — | — | — | Delay in seconds. |
| `tapdelay` | — | — | — | Delay of the second echo tap in seconds. |
| `damping` | — | — | — | Damping of the soft constraint. |
| `feedback` | — | — | — | Amount fed back into the effect. |
| `spread` | — | — | — | Cone angle of the emission in degrees. |

### SoundEffect

Base class of audio effects applied to a Sound or SoundGroup parent.

Base class and inherited properties: [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `volume` | — | — | — | Loudness, 1 is the source level. |
| `effectType` | — | — | — | Kind of the effect. |
| `status` | — | — | — | Read-only text describing the current state of the node (for example why it is not working). |

### SoundFilter

Low-pass, high-pass or band-pass filter effect.

Base class and inherited properties: [SoundEffect](audio.md#soundeffect) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `filterType` | string | — | `lowpass`, `highpass`, `bandpass` | Low-pass, high-pass or band-pass. |
| `gain` | — | — | — | Gain of the effect. |
| `highgain` | — | — | — | Gain of the high frequencies. |
| `lowgain` | — | — | — | Gain of the low frequencies. |

### SoundGroup

Mixer group: volume and mute for the sounds that belong to it.

Base class and inherited properties: [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `volume` | number | `1` | — | Loudness, 1 is the source level. |
| `muted` | boolean | `false` | — | Silences the group. |

### SoundPitch

Pitch-shift effect for a Sound or SoundGroup.

Base class and inherited properties: [SoundEffect](audio.md#soundeffect) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `playbackSpeed` | — | — | — | Playback speed multiplier, 1 is normal. |

### SoundReverb

Reverb effect for a Sound or SoundGroup.

Base class and inherited properties: [SoundEffect](audio.md#soundeffect) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `gain` | — | — | — | Gain of the effect. |
| `density` | — | — | — | Mass per area (2D) or volume (3D). |
| `diffusion` | — | — | — | Echo density of the reverb. |
| `decaytime` | — | — | — | Reverb decay time in seconds. |

<!-- book:nav -->
---
**Katsa book** · chapter 11, Node reference · page 8 of 13

[← Animation](animation.md) · [Contents](../../book/README.md) · [Interaction →](interaction.md)
<!-- /book:nav -->
