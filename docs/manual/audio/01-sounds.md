# Sounds

Playing music and effects with `Sound` nodes.

**You will learn**

- creating and playing a `Sound`,
- groups and volume,
- streaming, looping and pausing.

## Play a sound

```lua
-- fragment
local click = world:create('Sound', {
    name = 'Click',
    source = 'shared://audio/effects/click.wav',
    volume = 0.8,
})
click:play()
```

`source` is a path in the usual forms (`scene://audio/jump.wav`, `shared://...`). Formats: WAV, Ogg Vorbis, MP3 and FLAC, the same on every platform (Ogg Opus is not read). A missing file is an error with the path; no silent substitute is made. Stopping a sound releases its voice and `play()` loads it again; data of short sounds is cached for the scene, and every playback is a new voice, so quickly repeated effects overlap properly.

| Property | Meaning |
| --- | --- |
| `playing` | assign `true` to play or resume, `false` to pause |
| `looped` | repeat forever |
| `volume` | 0 to 1 and above |
| `playbackSpeed` | rate; also changes the pitch. Positive and finite |
| `time`, `duration` | position in seconds (assignable) and length (read only) |
| `stream` | decoded while it plays, a quarter of a second at a time with about a second and a half queued ahead, instead of decoded whole into memory; use it for music and other long files. Seeking, looping and pausing work as for any sound. The file's bytes stay in memory (not its decoded samples), and it is not cached for the scene |
| `status` | `Stopped`, `Playing`, and the reason if it could not play |

The methods are `play()`, `pause()`, `stop()`, `isPlaying()`, `seek(seconds)` and `tell()`. Pausing the scene keeps manually paused sounds paused when it resumes.

## Groups

A `SoundGroup` is a volume knob for a family of sounds: music, effects, voices. Gains multiply down the chain: the group, its parent groups, the sound's `volume`, then the master volume.

```lua
-- fragment
local music = world:create('SoundGroup', { name = 'Music', volume = 0.7 })
local effects = world:create('SoundGroup', { name = 'Effects', volume = 1 })
local theme = world:create('Sound', { name = 'Theme', source = 'shared://audio/effects/click.wav', group = music, looped = true, stream = true })
effects.muted = false
music.volume = 0.3          -- one line turns the whole music down: a settings slider
```

A sound uses its explicit `group`, or the nearest `SoundGroup` among its ancestors. Destroying a group clears the reference of its sounds.

## Music

Put music in a `SoundGroup`, with `stream = true` and `looped = true`. To crossfade, lower one sound's `volume` while raising another's over a second with a tween ([time](../core-concepts/13-time-and-pausing.md)).

!!! info "Real hardware"
    The sandbox has no audio device. State, gain and group maths are tested with a null device; what you hear on Windows, Android or a phone's speaker is confirmed on the device.

**Next:** [3D audio](02-3d-audio.md).
