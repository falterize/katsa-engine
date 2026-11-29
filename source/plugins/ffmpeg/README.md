# ffmpeg plugin

Video formats beyond Ogg Theora for `VideoFrame` (WebM, MKV, MP4 ...). Guide: `docs/guides/ui/video.md`.

> **Platforms.** Ships a binary for Windows only. Linux and macOS work when FFmpeg 5.1+ is
> installed on the machine; Android is not supported (use Ogg Theora `.ogv`, which needs no plugin).

- `plugin.lua` adds the decoder to the `videoDecoder` extension point; `decoder.lua` decodes.
- `binding/` is the FFmpeg side, laid out like the ImGui plugin's: `libav.lua` (FFI declarations and
  loading in the decoder thread), `library.lua` (finds the binaries on the main thread).
- `build/` is the recipe for the Windows DLL (`build.sh`, `exports.py`; the `ffmpeg` workflow runs it).
- `native/<os>-<arch>/` holds the binaries (Windows: `katsa_ffmpeg.dll`, built by
  `source/plugins/ffmpeg/build/build.sh`, `python tools/native/build.py windows`); otherwise the system's
  FFmpeg 5.1 or newer is used.
- FFmpeg is LGPL: ship `COPYING.LGPLv2.1` (kept next to the DLL) with a build.
