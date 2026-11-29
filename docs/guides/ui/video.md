# VideoFrame

`VideoFrame` plays a video file inside UI. It is a normal `UINode`: layers, `clip`, `UICorner`,
transparency and uiStyler work unchanged, and it works on screen UI, `BillboardUI` and `SurfaceUI`.

```lua
local video = ui:video({
    name = 'Intro',
    source = 'scene://video/intro.ogv',
    size = { 1, 0, 1, 0 },
    looped = true,
})
```

## Properties

| Property | Meaning |
| --- | --- |
| `source` | File path (`scene://`, `shared://` or a plain path). Changing it reloads. |
| `playing` | Plays while true; pauses while false. Default true. |
| `looped` | Restart at the end. Emits `looped` instead of `finished`. |
| `volume` | 0..1. |
| `speed` | 0.1..4. Any speed other than 1 mutes audio. |
| `time` | Playback position in seconds (writable: seeks). |
| `duration`, `status` | Read only. `status` is `ready`, `playing`, `finished` or `error`. |
| `fitMode` | `Fit`, `Crop` or `Stretch`. |

A video that cannot be opened (or uses a codec the decoder lacks) draws the diagnostic checker and
logs the reason; it never raises from a render callback. A video that is not drawn (hidden, off screen, panel out of range) pauses.

## Formats and requirements

There are two decoders, chosen by the file:

| Decoder | Plays | Needs |
| --- | --- | --- |
| **Built in** (libtheora, libvorbis, libogg inside `katsa_native`) | **Ogg Theora + Vorbis (`.ogv`)** | nothing: the same code on Windows, Linux, macOS and Android |
| **FFmpeg** (optional) | WebM (VP8/VP9/AV1), MKV, MP4, AVI, ... | the FFmpeg libraries, below |

**Use `.ogv` for video that must play everywhere** (this is what Godot and LÖVE do). Encode with
`ffmpeg -i in.mp4 -c:v libtheora -q:v 7 -c:a libvorbis -q:a 4 out.ogv`. Theora and Vorbis are
royalty-free. Pictures are decoded at their own size (`maxHeight` is ignored), and seeking restarts
the file and skips to the time, which is instant for short clips.

FFmpeg is **not bundled**. Without it, other formats draw the checker and the console prints
`VideoFrame: FFmpeg libraries are not available (only Ogg Theora .ogv plays without them): ...` once,
with the searched folders and the reason the system gave.

On Windows FFmpeg is one file, `katsa_video.dll` (a small LGPL build with avformat, avcodec,
swscale, swresample and avutil merged). `python tools\native\build.py windows` copies it into
`native\build\windows` with the other DLLs; `--video=none|build|build-patented` changes that (see
`docs/guides/katsa/building.md`). The recipe is `tools/native/video/build.sh`, run by the `ffmpeg`
GitHub workflow. Put the DLL next to `luajit.exe` or the game `.exe`, in its `lib` folder, or in the
folder named by `KATSA_LIB_DIR`. On Linux and macOS the system libraries are used (`libavformat`,
`libavcodec`, `libswscale`, `libswresample`, FFmpeg 5.1 or newer).

The `katsa_video.dll` of the workflow is **royalty-free by default**: WebM/MKV/OGG/MP4 containers
with VP8, VP9, AV1 (dav1d), Theora video and Vorbis, Opus, FLAC, MP3 audio. H.264, H.265, MPEG-4
and AAC are patent-encumbered (a commercial release may owe royalties); the `patented` input adds
their decoders. FFmpeg is LGPL: ship its license text. Files inside archives are copied to
`video-cache/` first.

Decoding runs on a worker thread into a ring buffer; audio goes through an OpenAL queue and its
played time is the master clock (wall clock when there is no audio device).

## Not done yet

Theora fallback without FFmpeg, a YUV to RGB shader, a `SurfaceAppearance3D` video texture and
Android/iOS backends. Not verified outside Linux: Windows DLL layout, macOS, Android, real audio.

<!-- book:nav -->
---
**Katsa book** · chapter 3, User interface · page 9 of 10

[← Independent worlds and ViewportFrame](viewportFrame.md) · [Contents](../../book/README.md) · [TileMap →](tileMap.md)
<!-- /book:nav -->
