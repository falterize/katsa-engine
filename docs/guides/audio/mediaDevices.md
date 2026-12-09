# Microphones and webcams (`mediaDevices` plugin)

One plugin lists, selects and opens microphones and webcams. Enable it per scene with
`plugins = { mediaDevices = true }` (the `Microphone` and `Webcam` nodes appear in the Workspace),
or require it from code:

```lua
local Devices = require('source.engine.plugins').require('mediaDevices')
```

## Microphones

```lua
for _, mic in ipairs(Devices.getMicrophones()) do print(mic.name, mic.isDefault) end

local mic, reason = Devices.openMicrophone({ device = 'USB Microphone', sampleRate = 12000, gain = 1.5 })
if mic then
    mic:start()
    local pcm, count = mic:read()   -- int16 cdata, samples since the last read (nil when empty)
    mic:getLevel()                  -- loudness 0..1 of the last read
    mic:setDevice('Headset')        -- switch while recording; the old one stays if this fails
    mic:close()
end
```

`device = nil` (or `'Default'`) is the system default microphone. Samples are mono, 16 bit. The
microphone uses OpenAL capture (Windows, macOS, Linux); with `KATSA_AUDIO=null` (servers, tests)
no device is listed. The operating system asks for permission, or blocks the device, when it
opens: `openMicrophone` returns that as the reason.

## Webcams

```lua
local cam, reason = Devices.openWebcam({ device = nil, width = 640, height = 480, fps = 30 })
if cam then
    cam:start()
    -- every frame
    if cam:update() then
        local image = cam:getImage()       -- a texture that follows the camera
        local pixels = cam:getImageData()  -- RGBA ImageData of cam:getSize()
    end
end
```

The camera may deliver another size than asked; `cam:getSize()` is the real one. `cam.mirror = true`
flips the picture left to right. `cam:getFPS()` is the measured rate.

Webcams use Video4Linux2 on 64-bit Linux (YUYV and Motion-JPEG cameras). Windows and macOS have no
webcam backend yet: `getWebcams()` is empty there and `openWebcam` returns a reason. A backend is a
table `{ name, list() -> { { id, name } }, open(id, width, height, fps) -> capture }`; add one with
`Devices.registerWebcamBackend` (microphones: `registerMicrophoneBackend`).

## Choosing devices

`Devices.getMicrophoneNames()` and `Devices.getWebcamNames()` return a dropdown list (`Default` first).
`Devices.devicesChanged:connect(fn)` fires after a device is plugged or unplugged; the lists are
looked at every two seconds by `Devices.update(dt)` (the nodes call it) or at once by
`Devices.refresh()`.

## Nodes

| Node | Properties |
| --- | --- |
| `Microphone` | `device` (dropdown), `sampleRate`, `gain`, `active`, read-only `level` and `status`; `read()` takes the recorded samples, `getMicrophone()` the object |
| `Webcam` | `device` (dropdown), `width`, `height`, `fps`, `mirror`, `active`, read-only `actualSize`, `measuredFps`, `status`; `getImage()`, `getWebcam()` |

An active node opens its device, reopens it when `device` (or the size) changes, retries every two
seconds while there is no device, and closes it when `active` goes off or the node is destroyed.

## Without hardware

`Devices.enableTestDevices(true)` (or the environment variable `KATSA_MEDIA_TEST=1`) adds a
"Test tone (440 Hz)", a "Test silence" microphone and a "Test pattern" camera. Tests, servers and
machines without devices use them; the `multiplayerCars` voice chat is the reference user of the
microphone (`scripts/game/voice.lua`).

Check: `katsa . --test-v109` runs the `mediaDevices` checks on the test devices. Real microphones
and cameras can only be tried on real hardware.

<!-- book:nav -->
---
**Katsa book** · chapter 7, Particles and audio · page 6 of 6

[← SoundManager and AudioListener (v108.1)](audioModules.md) · [Contents](../../book/README.md) · [Scene-owned input actions →](../input/actions.md)
<!-- /book:nav -->
