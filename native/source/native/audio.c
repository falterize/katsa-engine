/*
 * katsa_native / audio: the Ogg Vorbis decoder (stb_vorbis) behind katsa_audio_open
 * (audioStream.c).
 *
 * stb_vorbis.c is a whole implementation in one file and defines short macros (L, C, R ...);
 * it is compiled only in this translation unit so they cannot leak into other files.
 */
#define STB_VORBIS_NO_STDIO
#include "stb_vorbis.c"
