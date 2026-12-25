# Video

A `VideoFrame` plays a video inside the interface.

**You will learn**

- how to play a file,
- the controls and signals,
- which formats work.

## Playing

```lua
-- example
local video = ui:create('VideoFrame', {
    source = 'scene://video/intro.ogv',
    size = { 1, 0, 1, 0 },
    looped = false,
    volume = 0.8,
    fitMode = 'Fit',
}, ui.content)
video.finished:connect(function() print('the intro is over') end)
```

`VideoFrame` is an ordinary widget: layers, `clip`, `UICorner`, transparency and styles work on it, and it can sit in screen UI, `BillboardUI` and `SurfaceUI` (a TV in a room).

| Property | Meaning |
| --- | --- |
| `source` | file path; changing it loads another |
| `playing` | plays while true, pauses while false |
| `looped` | restarts at the end and emits `restarted` instead of `finished` |
| `volume` | 0 to 1 |
| `playbackSpeed` | 0.1 to 4; the pitch follows |
| `time` | position in seconds; writing it seeks |
| `duration`, `status` | read only; `status` is `Empty`, `ready`, `playing`, `finished` or `error` |
| `fitMode` | `Fit`, `Crop` or `Stretch` |
| `maxResolution` | cap on the decoded height, to save memory (0 is no cap) |

A video that cannot be opened draws the checker and logs the reason; it never throws from drawing. A video that is not on screen pauses by itself.

## Formats

- **Ogg Theora with Vorbis (`.ogv`)** plays everywhere with nothing to install: Windows, Linux, macOS, Android.
- **WebM, MKV, MP4, AVI** need the optional `ffmpeg` plugin (`plugins = { ffmpeg = true }`) and the FFmpeg libraries. The plugin is covered in the Plugins and tools section. With it `scene:record` also writes `.webm`, `.mp4`, `.mkv` and `.mov` ([screenshots and recording](../core-concepts/15-screenshots-and-recording.md)).

To convert a clip to the built-in format: `ffmpeg -i clip.mp4 -c:v libtheora -q:v 6 -c:a libvorbis clip.ogv`.

!!! note
    The sandbox has no sound device and no GPU. Frame timing and audio sync of a video are checked on a real machine.

**Next:** [A menu screen](12-a-menu-screen.md).
