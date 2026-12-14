# VideoFrame

`VideoFrame` plays a video file inside UI. It is a normal `UINode`: layers, `clip`, `UICorner`,
transparency and uiStyler work unchanged, and it works on screen UI, `BillboardUI` and `SurfaceUI`.

```lua
local video = ui:create('VideoFrame', {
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
| `looped` | Restart at the end. Emits `restarted` instead of `finished`. |
| `volume` | 0..1. |
| `playbackSpeed` | 0.1..4. The sound pitch follows it. |
| `time` | Playback position in seconds (writable: seeks). |
| `duration`, `status` | Read only. `status` is `ready`, `playing`, `finished` or `error`. |
| `fitMode` | `Fit`, `Crop` or `Stretch`. |

A video that cannot be opened (or uses a codec the decoder lacks) draws the diagnostic checker and
logs the reason; it never raises from a render callback. A video that is not drawn (hidden, off screen, panel out of range) pauses.

## Formats and requirements

There are two decoders, chosen by the file:

| Decoder | Plays | Needs |
| --- | --- | --- |
| **Built in** (libtheora, libvorbis, libogg inside `katsa_video`) | **Ogg Theora + Vorbis (`.ogv`)** | nothing: the same code on Windows, Linux, macOS and Android |
| **`ffmpeg` plugin** (optional) | WebM (VP8/VP9/AV1), MKV, MP4, AVI, ... | `plugins = { ffmpeg = true }` and the FFmpeg binaries, below |

> **Platform support.** Read this before choosing a format.
>
> | | Windows | Linux | macOS | Android |
> | --- | --- | --- | --- | --- |
> | `.ogv` (built in) | yes, same binary | yes | yes | yes |
> | `ffmpeg` plugin | yes, with the bundled `ffmpeg_merged.dll` | only with FFmpeg 5.1+ installed on the machine | only with FFmpeg 5.1+ installed | **no** (no binary, no build yet) |
>
> The plugin ships no FFmpeg for Linux, macOS or Android, so a game that must play on those
> systems has to use `.ogv`. The Windows DLL and the `.ogv` path are tested on Linux in CI and by
> hand on Windows; macOS and Android playback has not been run.

**Use `.ogv` for video that must play everywhere** (it is also the only format Godot's built-in player reads). Encode with
`ffmpeg -i in.mp4 -c:v libtheora -q:v 7 -c:a libvorbis -q:a 4 out.ogv`. Theora and Vorbis are
royalty-free. Pictures are decoded at their own size (`maxHeight` is ignored), and seeking restarts
the file and skips to the time, which is instant for short clips.

FFmpeg is **not part of the core**: it is the `ffmpeg` plugin (`source/plugins/media/ffmpeg`). Enable it in
`conf.lua` (`plugins = { ffmpeg = true }`) or per scene; activation adds its decoder to the player's
`videoDecoder` extension point, so a game that only uses `.ogv` ships no FFmpeg at all.
Without the plugin, other formats draw the checker and the console prints
`VideoFrame: Only Ogg Theora .ogv plays without a video decoder plugin ...` once.
With the plugin but no binaries, the message says which library is missing.

The binaries live in the plugin, like ImGui's: on Windows one file,
`source/plugins/media/ffmpeg/native/win-x64/ffmpeg_merged.dll` (a small LGPL build with avformat, avcodec,
swscale, swresample and avutil merged), committed to the repository and copied to a cache in the save directory at the first use.
`tools/native/build.py` does not build it. To rebuild it, run
`python source/plugins/media/ffmpeg/build/buildNative.py` (`--patented` adds the patent-encumbered
decoders) in a Linux or WSL shell; the recipe is `build/build.sh`, which the `ffmpeg` GitHub
workflow also runs. A build for another platform goes into `native/<os>-<arch>/`
(`libffmpeg_merged.so`, `libffmpeg_merged.dylib`); when the plugin has none, Linux and macOS use the
system libraries (`libavformat`, `libavcodec`, `libswscale`, `libswresample`, FFmpeg 5.1 or newer).

Another decoder can be added the same way: a plugin manifest adds an entry to the `videoDecoder` extension point (see
`docs/guides/development/plugins.md`).

The committed `ffmpeg_merged.dll` is **royalty-free**: WebM/MKV/OGG/MP4 containers
with VP8, VP9, AV1 (dav1d), Theora video and Vorbis, Opus, FLAC, MP3 audio. H.264, H.265, MPEG-4
and AAC are patent-encumbered (a commercial release may owe royalties); `--patented` adds
their decoders. FFmpeg is LGPL: ship its license text. Files inside archives are copied to
`video-cache/` first.

Decoding runs on a worker thread into a ring buffer; audio goes through an OpenAL queue and its
played time is the master clock (wall clock when there is no audio device). The Ogg sound is read
on its own file handle, kept about 1.5 s ahead of the pictures.

### Sound

The sound of a video plays through a `Sound` node that the `sound` property points to (an ordinary
node reference: pick it in the inspector or pass the node when creating the video). **Without a
`sound` the video is silent.** The Sound gives the video everything a Sound has: `volume`,
`playbackSpeed`, `group` (`SoundGroup` ancestors and the master volume apply), `SoundEffect`
children and `spatial` with its distance settings. A Sound is a Node3D, so it can sit at the TV
model or a speaker and be heard from there; a non-spatial Sound is heard the same everywhere.
Several videos may share one Sound, but only one plays through it at a time, so give each its own.

The video and its Sound are **linked**, so they behave as one:
- `source`, `looped`, `volume` and `playbackSpeed` are shared: change either side and the other follows
  (when a Sound is first linked it takes the video's `source` and `looped` and gives its own `volume`
  and `playbackSpeed`);
- `playing`, `stop`, `time` and seeking act on both: `sound:play()`, `sound:pause()` and
  `sound:stop()` play, pause and stop the video, `sound.time = 5` seeks it, and the video's own
  `play`/`pause`/`stop`/`time` show on the Sound (`playing`, `time` and `duration` are the video's).

A linked Sound plays only what the video decodes: if the file has no audio track, or the video fails
to load, the Sound stays silent (`sound:play()` just plays the video). A video that cannot load
(missing file, unsupported format, no decoder plugin) shows the engine's black and purple diagnostic
checker, like a missing image or model, and logs the reason once.

The Sound's own queue is owned by the link: stopping the Sound does not break the video's audio.
The engine's pause and a World3D time scale of 0 hold the sound and the picture together. The sound
is not muted at other speeds: its pitch follows the speed and the picture follows the sound. Changing
`sound` moves the audio to the other Sound without a restart of the video.

`VideoFrame` and `Sound` share one set of playback properties with the same names
and meaning: `playing`, `looped`, `volume`, `playbackSpeed`, `time` (seconds, assignable),
`duration` (read-only) and `status`.

## Not done yet

a YUV to RGB shader, a `SurfaceAppearance3D` video texture and
Android/iOS backends. Not verified outside Linux: Windows DLL layout, macOS, Android, real audio.

<!-- book:nav -->
---
**Katsa book** · chapter 3, User interface · page 8 of 11

[← TileMap](tileMap.md) · [Contents](../../book/README.md) · [Independent worlds and ViewportFrame →](viewportFrame.md)
<!-- /book:nav -->
