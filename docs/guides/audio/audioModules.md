# SoundManager and AudioListener

Two modules split the roles of a scene's audio: the mix and the point it is heard from. `Sound` is a Node3D (see [Sound nodes](audioNodes.md)); there is no separate AudioSource class.

| Module | Role | File |
| --- | --- | --- |
| `SoundManager` | Mix control and bookkeeping for a scene's audio | `engine/audio/manager.lua` |
| `AudioListener` | Where the scene is heard from | `engine/nodes/audio/audioListener.lua` |

## SoundManager

Every Audio scope owns one manager, `scene.audio.manager`. It stores nothing itself: volumes and mute flags
live in the scope's group table, so Sound nodes, direct `audio:play` calls and the UI share one mix.

```lua
local sound = scene.audio.manager
sound:setMasterVolume(0.6)
sound:createGroup('vehicles', { volume = 0.5, parent = 'effects' })
sound:setGroupMuted('music', true)
local gain = sound:getGroupGain('vehicles') -- master * effects * vehicles, 0 when any ancestor is muted
local voice = sound:play('assets/audio/effects/hit.wav', { group = 'vehicles' }) -- fire and forget
sound:pauseAll(); sound:resumeAll(); sound:stopAll()
```

`getVoiceCount()`, `getGroupNames()`, `isMuted()` and `isPaused()` report state. Volumes outside 0..1 and unknown
groups raise errors instead of being clamped silently.

## AudioListener

A Node3D with `enabled`. While at least one enabled AudioListener exists, the first one in creation order replaces
the camera as the listener: position, +Z forward and +Y up are sent to OpenAL (Z mirrored, as for the camera) and
distance attenuation is measured from it. Disabling or destroying it hands the role to the next enabled listener, then
back to the camera. `manager:getActiveListener()` returns the current node or nil.

Verification: `katsa . --test-v108.1` runs 30 audio checks against instrumented katsa audio (routing, attenuation, listener
selection, lifetime). It does not test audible output.

## Live audio: queue playback

`katsa.audio` has the playing half of voice chat (`source/katsa/audio/stream.lua`); the microphone is
the [mediaDevices plugin](mediaDevices.md):

```lua
local voice = katsa.audio.newQueueSource(12000)  -- gapless queue, 3D like any Source
voice:queue(pcm, count)
voice:setPosition(x, y, z); voice:setVolume(0.8)
voice:getQueued()                                -- buffers waiting (use it to cap latency)
voice:release()
```

With the null driver (servers, tests, `KATSA_AUDIO=null`) the queue source swallows data and no
microphone is listed. `source/engine/audio/muLaw.lua` compresses 16-bit samples to one byte
(`MuLaw.encode(samples, count)` / `MuLaw.decode(bytes)`), enough for speech at 8-16 kHz.

<!-- book:nav -->
---
**Katsa book** · chapter 7, Particles and audio · page 6 of 7

[← Sound nodes in v46](audioNodes.md) · [Contents](../../book/README.md) · [Microphones and webcams (`mediaDevices` plugin) →](mediaDevices.md)
<!-- /book:nav -->
