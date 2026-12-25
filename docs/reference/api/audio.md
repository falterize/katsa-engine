# katsa.audio

OpenAL audio: sources, queues, listener, spatial settings and effects.

sources, listener and effects. Playback state lives here; a driver (OpenAL, or the silent null driver used for servers and tests) turns it into sound.

## Functions

| Function | Description |
| --- | --- |
| `katsa.audio.getActiveEffects()` | Returns the sorted names of the effects defined with setEffect. |
| `katsa.audio.getActiveSourceCount()` | Returns how many sources are playing now. |
| `katsa.audio.getDistanceModel()` | Returns the distance attenuation model, 'inverseclamped' by default. |
| `katsa.audio.getDopplerScale()` | Returns the Doppler effect scale (1 is realistic, 0 turns it off). |
| `katsa.audio.getDriver()` | Returns the audio driver that plays the sources. |
| `katsa.audio.getEffect(name)` | Returns the settings table an effect was defined with, or nil. |
| `katsa.audio.getMaxSourceEffects()` | Returns how many effects one source can use at once (0 when effects are not supported). |
| `katsa.audio.getOrientation()` | Returns the listener orientation: forward x, y, z and up x, y, z. |
| `katsa.audio.getPosition()` | Returns the listener position: x, y, z. |
| `katsa.audio.getSourceCount()` | Returns how many sources are playing now (same as getActiveSourceCount). |
| `katsa.audio.getVelocity()` | Returns the listener velocity used for the Doppler effect: x, y, z. |
| `katsa.audio.getVolume()` | Returns the master volume, 0 to 1. |
| `katsa.audio.isEffectsSupported()` | Returns true when the audio driver supports effects such as reverb and echo. |
| `katsa.audio.newQueueSource(sampleRate, channels)` | `channels` is 1 (default, positional) or 2 (stereo, not positioned). |
| `katsa.audio.newSource(a, kind)` | Creates a source from a file path, file data or sound data. kind is 'stream' (the default: the file is decoded while it plays, for music and long sounds) or 'static' (decoded once into memory, for short sounds played often). Sound data always plays from memory. |
| `katsa.audio.pause(...)` | Pauses the given sources (or lists of sources); with no arguments pauses every playing source and returns the list of those it paused. |
| `katsa.audio.play(...)` | Starts the given sources or lists of sources. |
| `katsa.audio.setDistanceModel(model)` | Sets how volume falls with distance: 'none', 'inverse', 'inverseclamped', 'linear', 'linearclamped', 'exponent' or 'exponentclamped'. |
| `katsa.audio.setDopplerScale(value)` | Sets the Doppler effect scale: 1 is realistic, 0 turns it off. |
| `katsa.audio.setDriver(newDriver)` | Replaces the audio driver. Used by the host and by tests; games do not call it. |
| `katsa.audio.setEffect(name, settings)` | Defines a named effect from a settings table, or removes it when settings is false. Sources and sound groups refer to it by name. |
| `katsa.audio.setOrientation(fx, fy, fz, ux, uy, uz)` | Sets the listener orientation: forward vector fx, fy, fz and up vector ux, uy, uz. |
| `katsa.audio.setPosition(x, y, z)` | Sets the listener position in 3D world units. |
| `katsa.audio.setVelocity(x, y, z)` | Sets the listener velocity used by the Doppler effect. |
| `katsa.audio.setVolume(value)` | Sets the master volume, 0 (silent) to 1 (full). |
| `katsa.audio.startCapture(options)` | Starts recording the mix the game plays. options: rate (48000), channels (2, or 1), volume (1). Returns the capture, or nil and the reason (no audio device, no loopback support). |
| `katsa.audio.stop(...)` | Stops the given sources; with no arguments stops every source. |
| `katsa.audio.update()` | Once a frame (the frame loop calls it): lets go of the sources that ended and keeps the streaming sources fed. |

## QueueSource

| Function | Description |
| --- | --- |
| `queueSource:clear()` | Stops and drops everything queued (a seek); the played-time counter restarts at zero. |
| `queueSource:getChannelCount()` | Returns the channel count. |
| `queueSource:getPlayedSeconds()` | Seconds of audio that have actually played since the start (or the last clear): the master clock of video playback. |
| `queueSource:getQueued()` | Samples' worth of audio still waiting to play (drives the jitter buffer). |
| `queueSource:isPlaying()` | Returns a boolean: playing. |
| `queueSource:pause()` | Pauses it; `resume` or `play` continues. |
| `queueSource:play()` | Source-style play: starts (or resumes) the queue, keeping it alive across underruns. |
| `queueSource:queue(pcm, count)` | Appends int16 samples; starts (or restarts after an underrun) playback. |
| `queueSource:release()` | Frees the native resources of the object now instead of waiting for garbage collection. |
| `queueSource:resume()` | Starts a source that was paused or whose first buffers are queued but not yet playing. |
| `queueSource:setAttenuationDistances(reference, maximum)` | Sets the attenuation distances. |
| `queueSource:setEffect(name, filter)` | Sets the effect. |
| `queueSource:setFilter(settings)` | Sets the filter. |
| `queueSource:setLooping()` | A live queue does not loop: the feeder queues the data again. |
| `queueSource:setPitch(value)` | Sets the pitch. |
| `queueSource:setPosition(x, y, z)` | Sets the position. |
| `queueSource:setRelative(value)` | Sets the relative. |
| `queueSource:setRolloff(value)` | Sets the rolloff. |
| `queueSource:setVolume(volume)` | Sets the volume. |
| `queueSource:stop()` | Source-style stop: halts playback and keeps nothing queued. |

## RecordingDevice

| Function | Description |
| --- | --- |
| `recordingDevice:close()` | Closes it and releases its resources. |
| `recordingDevice:isRunning()` | Returns a boolean: running. |
| `recordingDevice:read()` | Takes everything recorded since the last read: int16 cdata, sample count; nil when empty. |
| `recordingDevice:start()` | Starts it. |
| `recordingDevice:stop()` | Stops it. |

## Source

| Function | Description |
| --- | --- |
| `source:clone()` | Returns an independent copy. |
| `source:getActiveEffects()` | Returns the active effects. |
| `source:getAirAbsorption()` | Returns the air absorption. |
| `source:getAttenuationDistances()` | Returns the attenuation distances. |
| `source:getChannelCount()` | Returns the channel count. |
| `source:getCone()` | Returns the cone. |
| `source:getDirection()` | Returns the direction. |
| `source:getDuration(unit)` | Returns the duration. |
| `source:getEffect(name)` | Returns the effect. |
| `source:getFilter()` | Returns the filter. |
| `source:getPitch()` | Returns the pitch. |
| `source:getPosition()` | Returns the position. |
| `source:getRolloff()` | Returns the rolloff. |
| `source:getType()` | Returns the type. |
| `source:getVelocity()` | Returns the velocity. |
| `source:getVolume()` | Returns the volume. |
| `source:getVolumeLimits()` | Returns the volume limits. |
| `source:isLooping()` | Returns a boolean: looping. |
| `source:isPaused()` | Returns a boolean: paused. |
| `source:isPlaying()` | Returns a boolean: playing. |
| `source:isRelative()` | Returns a boolean: relative. |
| `source:isStopped()` | Returns a boolean: stopped. |
| `source:pause()` | Pauses it; `resume` or `play` continues. |
| `source:play()` | Starts or resumes playback. |
| `source:release()` | Frees the native resources of the object now instead of waiting for garbage collection. |
| `source:resume()` | Continues after `pause`. |
| `source:rewind()` | Moves back to the start. |
| `source:seek(offset, unit)` | Moves to the given position. |
| `source:setAirAbsorption(value)` | Sets the air absorption. |
| `source:setAttenuationDistances(ref, max)` | Sets the attenuation distances. |
| `source:setCone(inner, outer, gain)` | Sets the cone. |
| `source:setDirection(x, y, z)` | Sets the direction. |
| `source:setEffect(name, filter)` | Sets the effect. |
| `source:setFilter(settings)` | Sets the filter. |
| `source:setLooping(value)` | Sets the looping. |
| `source:setPitch(value)` | Sets the pitch. |
| `source:setPosition(x, y, z)` | Sets the position. |
| `source:setRelative(value)` | Sets the relative. |
| `source:setRolloff(value)` | Sets the rolloff. |
| `source:setVelocity(x, y, z)` | Sets the velocity. |
| `source:setVolume(value)` | Sets the volume. |
| `source:setVolumeLimits(min, max)` | Sets the volume limits. |
| `source:stop()` | Stops it. |
| `source:tell(unit)` | Returns the current position. |
| `source:type()` | Returns the type name of the object. |
| `source:typeOf(name)` | Returns `true` when the object is of the given type name or derives from it. |
