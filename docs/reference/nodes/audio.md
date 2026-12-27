# Audio

Sounds, groups, effects and the listener.


Node index: [AudioListener](#audiolistener), [Sound](#sound), [SoundChorus](#soundchorus), [SoundDistortion](#sounddistortion), [SoundEcho](#soundecho), [SoundEffect](#soundeffect), [SoundFilter](#soundfilter), [SoundGroup](#soundgroup), [SoundPitch](#soundpitch), [SoundReverb](#soundreverb)

### AudioListener

Places the ears of the scene; the first enabled listener decides what is heard.

Base class and inherited properties: [Node3D](spatial.md#node3d) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `enabled` | boolean | `true` | — | Off: this listener is skipped; the first enabled AudioListener receives sound. |
| `status` | string | `Idle` | — | Read-only text describing the current state of the node (for example why it is not working). |

Methods:

- `AudioListener:getPose(position, forward, up)` — Position, forward (+Z) and up (+Y) of the listener in world space.

### Sound

A sound source: a file, volume, pitch, looping and optional 3D positioning.

```lua
-- fragment
local music = world:create('Sound', { source = 'assets/audio/theme.ogg', looped = true })
music:play()
music.volume = 0.5
```

Base class and inherited properties: [Node3D](spatial.md#node3d) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `enabled` | boolean | `true` | — | Off: the sound is silent (its gain is 0). |
| `source` | string | `''` | — | File or object the node reads from. |
| `playing` | boolean | — | — | Whether it is playing. |
| `looped` | boolean | — | — | Restart at the end. |
| `volume` | number | `1` | 0…1 | Loudness, 1 is the source level. |
| `playbackSpeed` | number | `1` | 0.01…8 | Playback speed multiplier, 1 is normal. |
| `time` | number | — | — | Playback position in seconds. |
| `duration` | number | — | — | Read-only length in seconds. |
| `spatial` | boolean | — | — | Position the sound in 3D. |
| `stream` | boolean | — | — | Stream from disk instead of loading it whole. |
| `minDistance` | number | `20` | 0… | Distance within which the sound plays at full volume. |
| `maxDistance` | number | `300` | 0… | Beyond this distance from the camera the node is hidden. 0 means no limit. |
| `rolloff` | string | — | `Linear`, `LinearSquare`, `Inverse` | How fast volume falls with distance. |
| `stereoWidth` | number | `4` | 0… | Stereo width of the sound. |
| `group` | node | — | — | SoundGroup the sound plays through, besides the SoundGroup ancestors it has; its volume and effects apply. |
| `timeScaled` | boolean | `true` | — | Follow the time scale of the game clock and the world: slow motion lowers the pitch and a scale of 0 pauses the sound. Off for interface sounds and music. |
| `status` | string | `Stopped` | — | Read-only text describing the current state of the node (for example why it is not working). |

Methods:

- `Sound:clearQueue()` — Drops everything queued and restarts the media clock (a seek).
- `Sound:closeQueue()` — Stops the sound and releases the stream queue that feedQueue filled.
- `Sound:feedHold()` — Holds a streamed sound while its queue is being fed: pauses the voice and sets the status to Paused.
- `Sound:feedStart()` — The linked video's side of play/pause: the voice follows, the `playing` flag is the video's.
- `Sound:getEnabled()` — Returns true unless the sound was disabled with setEnabled(false).
- `Sound:getQueueTime()` — Seconds of queued audio played since the start or the last clearQueue (a media clock).
- `Sound:halt()` — Releases the voice (a linked Sound's own stop; the video's queue stays with the node).
- `Sound:isHeld()` — True while the voice is paused by the engine (game pause, a time scale of 0), not by the feeder running dry: a media clock should stand still then.
- `Sound:isPlaying()` — Returns true while the sound is audible: playing and not paused.
- `Sound:openQueue(sampleRate, channels)` — Live sound: instead of a file, the node plays PCM that code feeds into a queue (a VideoFrame's audio track). The voice still goes through the node's volume, groups, effects, pitch and spatial settings. `channels` is 1 (positional when `spatial`) or 2; the queue lives until the node does.
- `Sound:pause()` — Pauses the sound; play continues from the same point. Returns the sound.
- `Sound:play()` — Starts the sound, or continues it after a pause. Returns the sound.
- `Sound:queue(pcm, count)` — Appends `count` int16 frames (interleaved for stereo) to the live queue.
- `Sound:seek(seconds)` — Jumps to a position in seconds. Returns the sound.
- `Sound:setEnabled(value)` — Turns the sound on or off. A disabled sound is silent and stops playing.
- `Sound:setPlaying(value)` — Starts (true) or pauses (false) the sound.
- `Sound:start()` — Creates (or resumes) the voice: what play() does for a Sound that is not linked.
- `Sound:stop()` — Stops the sound and rewinds it to the start. Returns the sound.
- `Sound:sync(deferApply)` — Pushes the node properties (volume, pitch, position, looped ...) to the audio voice. Called when properties change; scripts do not call it.
- `Sound:tell()` — Returns the playback position in seconds.

### SoundChorus

Chorus effect for a Sound or SoundGroup.

Base class and inherited properties: [SoundEffect](audio.md#soundeffect) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `waveform` | string | — | `Sine`, `Triangle` | Waveform of the modulation. |
| `rate` | number | `1.1` | — | Particles emitted per second. |
| `depth` | number | `0.3` | — | Depth of the effect. |
| `feedback` | number | `0.2` | — | Amount fed back into the effect. |
| `delay` | number | `0.016` | — | Delay in seconds. |

### SoundDistortion

Distortion effect for a Sound or SoundGroup.

Base class and inherited properties: [SoundEffect](audio.md#soundeffect) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `gain` | number | `0.1` | — | Gain of the effect. |
| `edge` | number | `0.2` | — | Edge of the distortion. |

### SoundEcho

Echo effect for a Sound or SoundGroup.

Base class and inherited properties: [SoundEffect](audio.md#soundeffect) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `delay` | number | `0.15` | — | Delay in seconds. |
| `tapDelay` | number | `0.1` | — | Delay of the second echo tap in seconds. |
| `damping` | number | `0.5` | — | Damping of the soft constraint. |
| `feedback` | number | `0.4` | — | Amount fed back into the effect. |
| `spread` | number | `-1` | — | Cone angle of the emission in degrees. |

### SoundEffect

Base class of audio effects applied to a Sound or SoundGroup parent.

Base class and inherited properties: [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `enabled` | boolean | `true` | — | Off: the effect is not applied to its Sound or SoundGroup. |
| `volume` | number | `1` | 0…1 | Loudness, 1 is the source level. |
| `effectType` | string | — | — | Kind of the effect. |
| `status` | string | `Not applied` | — | Read-only text describing the current state of the node (for example why it is not working). |

### SoundFilter

Low-pass, high-pass or band-pass filter effect.

Base class and inherited properties: [SoundEffect](audio.md#soundeffect) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `filterType` | string | — | `Lowpass`, `Highpass`, `Bandpass` | Low-pass, high-pass or band-pass. |
| `gain` | number | — | — | Gain of the effect. |
| `highGain` | number | `0.15` | — | Gain of the high frequencies. |
| `lowGain` | number | `1` | — | Gain of the low frequencies. |

### SoundGroup

Mixer group: volume and mute for the sounds that belong to it.

Base class and inherited properties: [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `volume` | number | `1` | 0…1 | Loudness, 1 is the source level. |
| `muted` | boolean | `false` | — | Silences the group. |

### SoundPitch

Pitch-shift effect for a Sound or SoundGroup.

Base class and inherited properties: [SoundEffect](audio.md#soundeffect) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `playbackSpeed` | number | `1` | 0.01…8 | Playback speed multiplier, 1 is normal. |

### SoundReverb

Reverb effect for a Sound or SoundGroup.

Base class and inherited properties: [SoundEffect](audio.md#soundeffect) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `gain` | number | `0.35` | — | Gain of the effect. |
| `density` | number | `1` | 0… | Reverb density: how thickly the late reverb is packed with modes (1 is the full effect). |
| `diffusion` | number | `1` | — | Echo density of the reverb. |
| `decayTime` | number | `1.8` | — | Reverb decay time in seconds. |
