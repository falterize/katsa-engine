# ffmpeg plugin

Video formats beyond Ogg Theora for `VideoFrame` (WebM, MKV, MP4 ...). Guide: `docs/manual/user-interface/11-video.md`.

> **Platforms.** Ships a binary for Windows only. Linux and macOS work when FFmpeg 5.1+ is
> installed on the machine; Android is not supported (use Ogg Theora `.ogv`, which needs no plugin).

- `plugin.lua` adds the decoder to the `videoDecoder` extension point; `decoder.lua` decodes.
- `binding/` is the FFmpeg side, laid out like the ImGui plugin's: `libav.lua` (FFI declarations and
  loading in the decoder thread), `library.lua` (finds the binaries on the main thread).
- `build/buildNative.py` builds the Windows DLL (recipe `build.sh`, export list `exports.py`; the
  `ffmpeg` workflow runs the recipe too). `UPSTREAM.md` pins FFmpeg and dav1d.
- `native/<os>-<arch>/`: compiled libraries (Windows x64 `ffmpeg_merged.dll` is committed; add the
  others with the build script); without one for the platform the system's FFmpeg 5.1+ is used.
  `tools/native/build.py` does not build this library, as with ImGui's.
- FFmpeg is LGPL: ship `COPYING.LGPLv2.1` (kept next to the DLL) with a build.
