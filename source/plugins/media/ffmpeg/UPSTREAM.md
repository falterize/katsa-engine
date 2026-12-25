# Upstream of the ffmpeg plugin

Nothing is vendored: `build/build.sh` downloads the pinned releases and links them into one DLL.

| Library | Version | License | Used for |
| --- | --- | --- | --- |
| FFmpeg | `FFMPEG_VERSION` in `build/build.sh` (8.0) | LGPL 2.1+ (no GPL or nonfree parts) | demuxers, decoders, muxers and encoders |
| dav1d | `DAV1D_VERSION` in `build/build.sh` (1.5.1) | BSD-2-Clause | AV1 |
| libvpx | `VPX_VERSION` in `build/build.sh` (1.15.0) | BSD-3-Clause | VP9 encoding (recording) |
| Opus | `OPUS_VERSION` in `build/build.sh` (1.5.2) | BSD-3-Clause | Opus encoding (recording) |

The committed `native/win-x64/ffmpeg_merged.dll` is the royalty-free build. FFmpeg is LGPL:
`native/win-x64/COPYING.LGPLv2.1` ships next to it; the sources are the releases above. No local
patches.
