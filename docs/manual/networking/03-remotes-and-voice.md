# Remotes and voice

Events between machines, and streaming a microphone.

**You will learn**

- remote events and requests,
- unreliable remotes,
- microphones, webcams and the voice codec.

## Remotes

A remote is a named message channel between client and server:

```lua
-- fragment
server:remote('Chat'):onServer(function(player, text)           -- client -> server
    server:remote('Chat'):fireAll(player.name, text)             -- server -> all clients
end)
client:remote('Chat'):onClient(function(author, text) end)
client:remote('Chat'):fireServer('hello')

server:remote('Buy'):onRequest(function(player, item) return true, 'ok' end)
client:remote('Buy'):request(function(success, status) end, 'nitro')
```

Arguments may be nil, booleans, numbers, strings and tables with string keys or arrays. **Never trust client arguments**: validate them in the server handler (length, range, who may call). `fireOthers(player, ...)` skips one client.

Every message passes the guard of `net/link`: data that breaks the wire format is logged and dropped, and the sender's fault score rises; at 8 the player is disconnected with `Too many invalid messages`. A handler that raises is logged with its traceback and never counted against the sender. There is no password or encryption: a public server checks names and arguments itself.

`server:kick(player, 'reason')` disconnects a player and tells them why; the player may join again.

## Unreliable remotes

```lua
-- fragment
server:remote('voice'):unreliable():onServer(function(player, bytes)
    server:remote('voice'):fireOthers(player, player.id, bytes)
end)
client:remote('voice'):unreliable():onClient(function(speakerId, bytes) play(bytes) end)
```

An unreliable remote has no retransmission and may drop or reorder: right for voice and effects, wrong for anything that must arrive.

## Microphones and webcams

The `mediaDevices` plugin (`plugins = { mediaDevices = true }`) lists and opens them:

```lua
-- fragment
local Devices = require('source.engine.plugins').require('mediaDevices')
local mic, reason = Devices.openMicrophone({ sampleRate = 12000, gain = 1.5 })
if mic then
    mic:start()
    local pcm, count = mic:read()    -- int16 samples since the last read, or nil
    local level = mic:getLevel()     -- loudness 0 to 1
end
```

The operating system asks for permission when the device opens; a refusal comes back as the `reason`. Webcams (`openWebcam`) work on Linux with Video4Linux2; Windows and macOS have no webcam backend yet and return a reason.

## Voice chat

The `multiplayerCars` example sends push-to-talk voice: the microphone is read while V is down, compressed with μ-law (`source.engine.audio.muLaw`: 12 kHz, one byte per sample) and sent in 80 ms packets over an unreliable remote; the server relays them and each client decodes them into a queued source placed on the speaker, so the voice is 3D. Use `MuLaw.encode(samples, count)` and `MuLaw.decode(bytes)` for your own stream.

!!! info "Real hardware"
    Microphone permission dialogs, latency and echo depend on the device and the operating system. The sandbox has no audio hardware.

**Next:** [Hosting and testing](04-hosting-and-testing.md).
