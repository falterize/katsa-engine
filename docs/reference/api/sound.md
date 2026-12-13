# katsa.sound

Decoded sound data.

SoundData and decoders (Ogg Vorbis via stb_vorbis, MP3 via dr_mp3, FLAC via dr_flac, PCM/float WAV in Lua).

## Functions

| Function | Description |
| --- | --- |
| `katsa.sound.newSoundData(a, b, c, d)` | Creates sound data: newSoundData(frames [, rate [, bits [, channels]]]) a silent buffer (44100 Hz, 16 bit, mono by default), or newSoundData(file) decoded from a sound file. |

## SoundData

| Function | Description |
| --- | --- |
| `soundData:clone()` | Returns an independent copy. |
| `soundData:getBitDepth()` | Returns the bit depth. |
| `soundData:getChannelCount()` | Returns the channel count. |
| `soundData:getDuration()` | Returns the duration. |
| `soundData:getFFIPointer()` | Returns the ffipointer. |
| `soundData:getPointer()` | Returns the pointer. |
| `soundData:getSample(i, channel)` | Returns the sample. |
| `soundData:getSampleCount()` | Returns the sample count. |
| `soundData:getSampleRate()` | Returns the sample rate. |
| `soundData:getSize()` | Returns the size. |
| `soundData:getString()` | Returns the string. |
| `soundData:release()` | Frees the native resources of the object now instead of waiting for garbage collection. |
| `soundData:setSample(i, a, b)` | Sets the sample. |
| `soundData:type()` | Returns the type name of the object. |
| `soundData:typeOf(name)` | Returns `true` when the object is of the given type name or derives from it. |

<!-- book:nav -->
---
**Katsa book** · chapter 12, API reference · page 21 of 25

[← katsa.process](process.md) · [Contents](../../book/README.md) · [katsa.system →](system.md)
<!-- /book:nav -->
