/*
 * katsa_native / audio formats: the MP3, FLAC and WAV decoders (dr_mp3, dr_flac, dr_wav) behind
 * katsa_audio_open (audioStream.c).
 *
 * Each dr_* header is a whole implementation; they are compiled only in this translation unit,
 * apart from stb_vorbis (audio.c), so their macros cannot leak into other files.
 */
#define DR_MP3_IMPLEMENTATION
#define DR_MP3_NO_STDIO
#include "dr_mp3.h"

#define DR_FLAC_IMPLEMENTATION
#define DR_FLAC_NO_STDIO
#include "dr_flac.h"

#define DR_WAV_IMPLEMENTATION
#define DR_WAV_NO_STDIO
#include "dr_wav.h"
