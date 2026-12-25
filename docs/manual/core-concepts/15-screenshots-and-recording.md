# Screenshots and recording

Saving a picture of the scene, or a video with its sound, of only the layers you choose.

**You will learn**

- taking a screenshot with `scene:capture`,
- recording a video with `scene:record`,
- leaving layers out (a HUD, the 3D world),
- which formats need the ffmpeg plugin.

## Screenshots

```lua
-- fragment
scene:capture({ file = 'shots/level1.png' })           -- PNG in the save directory
scene:capture({ done = function(image) ... end })      -- or the ImageData itself
```

The picture is taken after the next frame is drawn. It holds what the scene draws (the 3D view
and the screen UI) and nothing the engine draws on top: the console, the stats overlay and the
editor are left out. `katsa.graphics.captureScreenshot` still takes the whole window as it was
shown.

| Option | Meaning |
| --- | --- |
| `file` | a PNG path in the save directory (folders are created) |
| `done(image)` | receives the ImageData; give `file`, `done` or both |
| `layers` | names of layer groups to draw: 3D objects and screen UI nodes of other groups are left out |
| `camera` | another `Camera3D` to look through, or `false` for no 3D view at all (the screen UI alone) |
| `size` | `{ width, height }` in pixels: the picture is scaled to it (by default it has the window's size) |

## Layers

Every node has a `layerGroup` ([cameras and layers](04-worlds-and-cameras.md)). A capture with
`layers` draws only the nodes of those groups, the screen UI included, so the interface is a layer
like any other: put the HUD's `CanvasGroup` in a group of its own and leave that group out.

```lua
-- fragment
world.layerGroups:add('Hud')
hud.layerGroup = 'Hud'                                  -- the HUD's CanvasGroup
scene:capture({ file = 'shots/clean.png', layers = { 'Default', 'Player' } })   -- no HUD
scene:capture({ file = 'shots/hud.png', layers = { 'Hud' }, camera = false })   -- only the HUD
```

A UI node of a group that is left out hides its children too. The sky and post effects belong to
the camera's view: they are drawn whenever there is a 3D view, so use `camera = false` for a
picture of the interface alone.

## Recording

```lua
-- fragment
local recording, problem = scene:record({ file = 'clips/run.ogv', fps = 30, audio = true })
-- ... play ...
recording:stop()                                        -- writes the file: true, or false and why
```

A recording takes `fps` pictures per second of real time; when a frame takes longer than that,
its picture is repeated, so the clip keeps the real pace. Encoding runs on a worker thread; if it
falls behind by a few frames the game waits for it, so no picture is lost. Stopping writes what is
left and closes the file. A scene records one clip at a time (`scene:getRecording()`), and a
recording still running when the scene is released is written out.

| Option | Meaning |
| --- | --- |
| `file` | the path in the save directory; its extension picks the format |
| `fps` | pictures per second, 30 by default |
| `quality` | 0 to 1, 0.75 by default; `bitrate` (bits per second) instead sets a fixed rate |
| `audio` | `true`, or `{ volume = 0.8, rate = 48000, channels = 2 }`: records the game's sound |
| `layers`, `camera`, `size` | as for screenshots |
| `done(ok, message)` | called when the file is written |

The sound is the game's own mix, rendered a second time at the recording's pace, so picture and
sound stay together however slow the frames are. The speakers are not affected:
`audio.volume` and `recording:setVolume(v)` change the recorded mix only. Sound needs an audio
device; without one `scene:record` with `audio` returns nil and the reason.

## Formats

| Extension | Video and sound | Needs |
| --- | --- | --- |
| `.ogv` (or `.ogg`) | Theora and Vorbis | nothing: built in, every platform including Android |
| `.webm` | VP9 and Opus | the [ffmpeg plugin](../user-interface/11-video.md) |
| `.mp4`, `.mov` | H.264 and AAC with a system FFmpeg; VP9 and Opus with the plugin's Windows build | the ffmpeg plugin |
| `.mkv` | H.264 or VP9, Opus | the ffmpeg plugin |

With the plugin the encoder is the first one FFmpeg has for the container, with fast presets
meant for recording while the game runs. A format nothing can write is refused by `scene:record`
with the reason.

!!! info "Real hardware"
    Recording is tested on software OpenGL with a null audio device. How fast the encoder keeps up
    at your window size is confirmed on the device.

You have now seen the core of Katsa. The next sections explain one area each.
