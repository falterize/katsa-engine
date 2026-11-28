# VideoFrame

`VideoFrame` plays a video file inside UI. It is a normal `UINode`: layers, `clip`, `UICorner`,
transparency and uiStyler work unchanged, and it works on screen UI, `BillboardUI` and `SurfaceUI`.

```lua
local video = ui:video({
    name = 'Intro',
    source = 'scene://video/intro.webm',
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

A video that cannot be opened (or uses a codec the DLL lacks) draws the diagnostic checker and logs the reason; it never raises
from a render callback. A video that is not drawn (hidden, off screen, panel out of range) pauses.

## Formats and requirements

FFmpeg is **not bundled**. Without it a VideoFrame draws the checker and the console prints
`VideoFrame: Cannot load Video from [folders]; first error: ...` once (it lists the searched
folders and the reason Windows gave).

On Windows the engine needs one file, `katsa_video.dll`: a small LGPL FFmpeg with avformat, avcodec,
swscale, swresample and avutil merged. `python tools\native\build.py windows` copies it into `native\build\windows` together with the other
DLLs (it comes from the `ffmpeg-windows` branch, which the `ffmpeg` GitHub workflow
(`.github/workflows/ffmpeg.yml`, run by hand, the `version` input picks the FFmpeg release) keeps
up to date). Put the DLL next to `luajit.exe` or the game `.exe`, in its `lib` folder, or in the folder named
by the `KATSA_LIB_DIR` environment variable. On Linux and macOS the system libraries are used
(`libavformat`, `libavcodec`, `libswscale`, `libswresample`).

Decoding uses FFmpeg (libavformat, libavcodec, libswscale, libswresample, libavutil, 5.1 or newer)
loaded through FFI. The Windows `katsa_video.dll` that the workflow builds is **royalty-free by
default**: WebM/MKV/OGG/MP4 containers with VP8, VP9, AV1 (dav1d), Theora video and Vorbis, Opus,
FLAC, MP3 audio. **Use WebM (VP9 + Opus) for game videos.** H.264, H.265, MPEG-4 and AAC are
patent-encumbered (a commercial release may owe royalties); run the workflow with the `patented`
input to add their decoders, or use a system FFmpeg elsewhere. Use LGPL builds and ship the license
text. Files inside archives are copied to `video-cache/` first.

Decoding runs on a worker thread into a ring buffer; audio goes through an OpenAL queue and its
played time is the master clock (wall clock when there is no audio device).

## Not done yet

Theora fallback without FFmpeg, a YUV to RGB shader, a `SurfaceAppearance3D` video texture and
Android/iOS backends. Not verified outside Linux: Windows DLL layout, macOS, Android, real audio.
