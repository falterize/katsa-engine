/*
 * katsa_native / audio stream: one pull decoder for every sound format katsa.audio reads (Ogg
 * Vorbis, MP3, FLAC, WAV). A whole-file decode (SoundData) and a streaming Source both use it:
 *
 *   katsa_audio_open    recognises the format by its first bytes; reports channels, rate, length
 *   katsa_audio_read    decodes the next frames as interleaved int16 (0 at the end)
 *   katsa_audio_seek    moves to a frame
 *   katsa_audio_close   frees the decoder
 *
 * The decoder reads from the caller's memory, which must stay alive until close. Sound with more
 * than two channels keeps its first two (OpenAL plays mono or stereo). The decoders themselves
 * are compiled in audio.c (stb_vorbis) and audioFormats.c (dr_mp3, dr_flac, dr_wav); only their
 * declarations are included here, so their macros stay in those files.
 */
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

#include "common/export.h"

#define STB_VORBIS_HEADER_ONLY
#define STB_VORBIS_NO_STDIO
#include "stb_vorbis.c"

#define DR_MP3_NO_STDIO
#include "dr_mp3.h"
#define DR_FLAC_NO_STDIO
#include "dr_flac.h"
#define DR_WAV_NO_STDIO
#include "dr_wav.h"

enum { FORMAT_VORBIS = 1, FORMAT_MP3, FORMAT_FLAC, FORMAT_WAV };
enum { MAX_CHANNELS = 2, SCRATCH_FRAMES = 1024 };

typedef struct KatsaAudio {
    int format;
    int channels;      /* channels handed out (1 or 2) */
    int fileChannels;  /* channels of the file */
    int rate;
    int64_t frames;    /* length in frames, -1 when unknown */
    stb_vorbis* vorbis;
    drflac* flac;
    drmp3 mp3;
    drwav wav;
    int16_t* scratch;  /* file frames before the extra channels are dropped */
    int opened;        /* the decoder is initialised and needs closing */
} KatsaAudio;

static int starts(const uint8_t* data, int size, const char* magic, int at) {
    int length = (int)strlen(magic);
    return size >= at + length && memcmp(data + at, magic, (size_t)length) == 0;
}

static int recognise(const uint8_t* data, int size) {
    if (starts(data, size, "OggS", 0)) {
        return FORMAT_VORBIS;
    }
    if (starts(data, size, "fLaC", 0)) {
        return FORMAT_FLAC;
    }
    if ((starts(data, size, "RIFF", 0) || starts(data, size, "RF64", 0))
        && starts(data, size, "WAVE", 8)) {
        return FORMAT_WAV;
    }
    if (starts(data, size, "ID3", 0) || (size >= 2 && data[0] == 0xFF && (data[1] & 0xE0) == 0xE0)) {
        return FORMAT_MP3;
    }
    return 0;
}

static int openDecoder(KatsaAudio* audio, const uint8_t* data, int size) {
    switch (audio->format) {
    case FORMAT_VORBIS: {
        int error = 0;
        audio->vorbis = stb_vorbis_open_memory(data, size, &error, NULL);
        if (!audio->vorbis) {
            return 0;
        }
        stb_vorbis_info info = stb_vorbis_get_info(audio->vorbis);
        audio->fileChannels = info.channels;
        audio->rate = (int)info.sample_rate;
        audio->frames = (int64_t)stb_vorbis_stream_length_in_samples(audio->vorbis);
        return 1;
    }
    case FORMAT_MP3:
        if (!drmp3_init_memory(&audio->mp3, data, (size_t)size, NULL)) {
            return 0;
        }
        audio->fileChannels = (int)audio->mp3.channels;
        audio->rate = (int)audio->mp3.sampleRate;
        audio->frames = (int64_t)drmp3_get_pcm_frame_count(&audio->mp3);
        drmp3_seek_to_pcm_frame(&audio->mp3, 0);
        return 1;
    case FORMAT_FLAC:
        audio->flac = drflac_open_memory(data, (size_t)size, NULL);
        if (!audio->flac) {
            return 0;
        }
        audio->fileChannels = (int)audio->flac->channels;
        audio->rate = (int)audio->flac->sampleRate;
        audio->frames = (int64_t)audio->flac->totalPCMFrameCount;
        return 1;
    case FORMAT_WAV:
        if (!drwav_init_memory(&audio->wav, data, (size_t)size, NULL)) {
            return 0;
        }
        audio->fileChannels = (int)audio->wav.channels;
        audio->rate = (int)audio->wav.sampleRate;
        audio->frames = (int64_t)audio->wav.totalPCMFrameCount;
        return 1;
    }
    return 0;
}

KATSA_EXPORT void katsa_audio_close(KatsaAudio* audio) {
    if (!audio) {
        return;
    }
    if (audio->vorbis) {
        stb_vorbis_close(audio->vorbis);
    }
    if (audio->flac) {
        drflac_close(audio->flac);
    }
    if (audio->opened && audio->format == FORMAT_MP3) {
        drmp3_uninit(&audio->mp3);
    }
    if (audio->opened && audio->format == FORMAT_WAV) {
        drwav_uninit(&audio->wav);
    }
    free(audio->scratch);
    free(audio);
}

/*
 * Returns a decoder, or NULL with *format set to 0 for data of no known format and to the
 * format number for a file of that format that cannot be decoded. Sets *channels (1 or 2),
 * *rate (Hz) and *frames (-1 when the length is unknown).
 */
KATSA_EXPORT KatsaAudio* katsa_audio_open(const uint8_t* data, int size, int* format,
                                          int* channels, int* rate, int64_t* frames) {
    *format = recognise(data, size);
    if (!*format) {
        return NULL;
    }
    KatsaAudio* audio = (KatsaAudio*)calloc(1, sizeof(KatsaAudio));
    if (!audio) {
        return NULL;
    }
    audio->format = *format;
    audio->opened = openDecoder(audio, data, size);
    if (!audio->opened || audio->fileChannels < 1 || audio->rate < 1) {
        katsa_audio_close(audio);
        return NULL;
    }
    audio->channels = audio->fileChannels < MAX_CHANNELS ? audio->fileChannels : MAX_CHANNELS;
    if (audio->fileChannels > MAX_CHANNELS) {
        audio->scratch =
            (int16_t*)malloc(sizeof(int16_t) * (size_t)SCRATCH_FRAMES * (size_t)audio->fileChannels);
        if (!audio->scratch) {
            katsa_audio_close(audio);
            return NULL;
        }
    }
    *channels = audio->channels;
    *rate = audio->rate;
    *frames = audio->frames;
    return audio;
}

/* Decodes up to `count` frames of all file channels into `out`. */
static int readFile(KatsaAudio* audio, int16_t* out, int count) {
    switch (audio->format) {
    case FORMAT_VORBIS:
        return stb_vorbis_get_samples_short_interleaved(audio->vorbis, audio->fileChannels, out,
                                                        count * audio->fileChannels);
    case FORMAT_MP3:
        return (int)drmp3_read_pcm_frames_s16(&audio->mp3, (drmp3_uint64)count, out);
    case FORMAT_FLAC:
        return (int)drflac_read_pcm_frames_s16(audio->flac, (drflac_uint64)count, out);
    case FORMAT_WAV:
        return (int)drwav_read_pcm_frames_s16(&audio->wav, (drwav_uint64)count, out);
    }
    return 0;
}

/* Decodes up to `count` frames (interleaved, `channels` per frame) into `out`; 0 at the end. */
KATSA_EXPORT int katsa_audio_read(KatsaAudio* audio, int16_t* out, int count) {
    if (!audio->scratch) {
        return count > 0 ? readFile(audio, out, count) : 0;
    }
    int done = 0;
    while (done < count) {
        int want = count - done < SCRATCH_FRAMES ? count - done : SCRATCH_FRAMES;
        int got = readFile(audio, audio->scratch, want);
        for (int frame = 0; frame < got; frame++) {
            out[(done + frame) * 2] = audio->scratch[frame * audio->fileChannels];
            out[(done + frame) * 2 + 1] = audio->scratch[frame * audio->fileChannels + 1];
        }
        done += got;
        if (got < want) {
            break;
        }
    }
    return done;
}

/* Moves to `frame` (clamped to the start); returns 1 on success. */
KATSA_EXPORT int katsa_audio_seek(KatsaAudio* audio, int64_t frame) {
    if (frame < 0) {
        frame = 0;
    }
    switch (audio->format) {
    case FORMAT_VORBIS:
        return stb_vorbis_seek(audio->vorbis, (unsigned int)frame) != 0;
    case FORMAT_MP3:
        return drmp3_seek_to_pcm_frame(&audio->mp3, (drmp3_uint64)frame) != 0;
    case FORMAT_FLAC:
        return drflac_seek_to_pcm_frame(audio->flac, (drflac_uint64)frame) != 0;
    case FORMAT_WAV:
        return drwav_seek_to_pcm_frame(&audio->wav, (drwav_uint64)frame) != 0;
    }
    return 0;
}
