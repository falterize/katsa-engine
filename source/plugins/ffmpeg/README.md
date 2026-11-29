# ffmpeg plugin

Video formats beyond Ogg Theora for `VideoFrame` (WebM, MKV, MP4 ...). Guide: `docs/guides/ui/video.md`.

- `plugin.lua` adds the decoder to the `videoDecoder` extension point, `decoder.lua` decodes, `libav.lua` binds FFmpeg,
  `library.lua` finds the binaries.
- Binaries: `native/<os>-<arch>/` (Windows: `katsa_video.dll`, built by `tools/native/video/build.sh`,
  `python tools/native/build.py windows`), otherwise the system's FFmpeg 5.1 or newer.
- FFmpeg is LGPL: ship `COPYING.LGPLv2.1` (kept next to the DLL) with a build.
