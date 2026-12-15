# 3D audio

Sounds that come from a place: louder when near, panned left and right.

**You will learn**

- spatial sounds and distance,
- the listener,
- attaching a sound to an object.

## A spatial sound

```lua
-- fragment
local engine = world:create('Mesh3D', { name = 'Generator', shape = 'Box', size = { 2, 2, 2 }, position = { 10, 1, 0 } })
local hum = world:create('Sound', {
    name = 'Hum',
    source = 'shared://audio/effects/click.wav',
    spatial = true,
    looped = true,
    minDistance = 5,
    maxDistance = 60,
    rolloff = 'LinearSquare',
}, engine)
hum:play()
```

A `Sound` is a `Node3D`: when `spatial` is on, its position in the world is the emitter. Put it under a mesh and it moves with it, or alone as a free speaker. Scale and transparency do not apply.

| Property | Meaning |
| --- | --- |
| `spatial` | place the sound in the world; off plays it flat, like music |
| `minDistance` | up to this distance the volume does not drop |
| `maxDistance` | beyond it the sound fades out (the exact fall depends on `rolloff`) |
| `rolloff` | `LinearSquare` (default), `Linear` or `Inverse` |
| `stereoWidth` | a stereo file is played as two emitters this far apart |

Distance uses world units. Mono files are best for spatial sounds; a stereo file has no single position.

## The listener

The **active camera** is the listener: position and orientation come from it. To listen from somewhere else (the player's head, while the camera is far above), create an `AudioListener` node and move it with the player: the first enabled `AudioListener` receives the sound. Its read-only `status` says why it is idle.

```lua
-- fragment
local ears = world:create('AudioListener', { name = 'Ears', position = { 0, 1.6, 0 } })
print(ears.enabled)
```

## Tips

- A footstep is a short non-looping `Sound` created, played and destroyed, or a pool of a few reused ones.
- Use `SoundPitch`, or vary `playbackSpeed` by about 5% randomly, so repeated sounds do not sound mechanical.
- A top-down game with a high camera usually wants an `AudioListener` near the action instead of the camera.
- Doppler is not simulated.

**Next:** [Audio effects](03-audio-effects.md).
