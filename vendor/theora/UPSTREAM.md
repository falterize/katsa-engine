# Ogg Theora / Vorbis libraries

The built-in video decoder (`native/source/video/video.c`) and recorder (`writer.c`) use three Xiph
libraries, BSD-3-Clause (each folder keeps its `COPYING`). Only the files needed for decoding and
encoding are included.

| Folder | Upstream | Commit | Included |
| --- | --- | --- | --- |
| `vendor/ogg` | https://github.com/xiph/ogg | `06a5e0262cdc28aa4ae6797627a783b5010440f0` | `include/ogg/*.h`, `src/bitwise.c`, `src/framing.c`, `src/crctable.h` |
| `vendor/theora` | https://github.com/xiph/theora | `28fd5ec77f0ad0e07a371cef1047828116f6bd8a` | decoder and encoder sources of `lib/` and `include/theora/` (no assembly, no legacy API wrappers) |
| `vendor/vorbis` | https://github.com/xiph/vorbis | `1b75110b5a2754ba1931d82dd83cb822b266a21d` | `lib/` sources needed to link the decoder and the encoder (`vorbisenc.c` with its `modes/` and `books/` tables), `include/vorbis/codec.h` and `vorbisenc.h` |

Local changes: `vendor/ogg/include/ogg/config_types.h` is generated from `config_types.h.in`
(types come from `<stdint.h>`). No upstream file was edited.
