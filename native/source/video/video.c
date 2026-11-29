/*
 * katsa_native / video: Ogg Theora video with Vorbis sound (libogg, libtheora, libvorbis).
 *
 * This is the built-in video decoder: no external libraries, the same code on every platform.
 * The Lua side (source/engine/video/decoders/theora.lua) pulls frames one at a time:
 *
 *   katsa_ogv_open     parses the headers and reports size, frame rate, duration and sound format
 *   katsa_ogv_next     decodes up to the next picture (RGBA8) and returns its time in seconds
 *   katsa_ogv_audio    hands out the sound decoded on the way (interleaved int16)
 *   katsa_ogv_rewind   restarts from the beginning (seeking is rewind + skip, see the Lua side)
 *
 * Everything runs on the thread that calls it; a handle is not shared between threads.
 */
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include <ogg/ogg.h>
#include <theora/theoradec.h>
#include <vorbis/codec.h>

#include "common/export.h"
#include "common/file.h"

enum {
    READ_CHUNK = 8192,
    TAIL_SCAN = 256 * 1024, /* how much of the file's end is searched for the last granule */
    MAX_CHANNELS = 2,       /* wider sound is reduced to its first two channels */
};

typedef struct {
    int width, height;          /* picture size (the cropped area) */
    double fps;
    double duration;            /* seconds, 0 when unknown */
    int has_audio;
    int sample_rate, channels;
} KatsaOgvInfo;

typedef struct {
    FILE* file;
    char* path;
    ogg_sync_state sync;

    int has_theora, has_vorbis;
    ogg_stream_state theora_stream, vorbis_stream;
    th_info theora_info;
    th_comment theora_comment;
    th_setup_info* theora_setup;
    th_dec_ctx* theora_decoder;
    vorbis_info vorbis_info_;
    vorbis_comment vorbis_comment_;
    vorbis_dsp_state vorbis_dsp;
    vorbis_block vorbis_block_;

    /* Sound decoded but not yet taken by katsa_ogv_audio (interleaved int16). */
    int16_t* sound;
    int sound_frames, sound_capacity;
    int64_t sound_taken; /* frames handed out since the start: the time of the next chunk */

    double duration;
    int ended;
    int pending;         /* a decoded picture waits for katsa_ogv_next */
    double pending_time;
    int sound_off;       /* pictures are decoded without the sound (a second handle plays it) */
} Ogv;

/* ---------------------------------------------------------------------------------------------- */
/* Reading pages                                                                                  */
/* ---------------------------------------------------------------------------------------------- */

/* Next page of the file into `page`; 0 at the end of the file. */
static int next_page(Ogv* ogv, ogg_page* page) {
    while (ogg_sync_pageout(&ogv->sync, page) <= 0) {
        char* buffer = ogg_sync_buffer(&ogv->sync, READ_CHUNK);
        size_t got = fread(buffer, 1, READ_CHUNK, ogv->file);
        if (got == 0) {
            return 0;
        }
        ogg_sync_wrote(&ogv->sync, (long)got);
    }
    return 1;
}

/* ---------------------------------------------------------------------------------------------- */
/* Sound                                                                                          */
/* ---------------------------------------------------------------------------------------------- */

static void sound_reserve(Ogv* ogv, int extra) {
    int needed = ogv->sound_frames + extra;
    if (needed <= ogv->sound_capacity) {
        return;
    }
    int capacity = ogv->sound_capacity ? ogv->sound_capacity : 8192;
    while (capacity < needed) {
        capacity *= 2;
    }
    ogv->sound = (int16_t*)realloc(ogv->sound, (size_t)capacity * MAX_CHANNELS * sizeof(int16_t));
    ogv->sound_capacity = capacity;
}

/* Decodes the Vorbis packets that are ready and appends their PCM to the sound buffer. */
static void decode_sound(Ogv* ogv) {
    ogg_packet packet;
    while (ogg_stream_packetout(&ogv->vorbis_stream, &packet) > 0) {
        if (vorbis_synthesis(&ogv->vorbis_block_, &packet) != 0) {
            continue;
        }
        vorbis_synthesis_blockin(&ogv->vorbis_dsp, &ogv->vorbis_block_);
        float** pcm;
        int frames;
        while ((frames = vorbis_synthesis_pcmout(&ogv->vorbis_dsp, &pcm)) > 0) {
            int channels = ogv->vorbis_info_.channels;
            int out_channels = channels > 1 ? MAX_CHANNELS : 1;
            sound_reserve(ogv, frames);
            int16_t* out = ogv->sound + (size_t)ogv->sound_frames * out_channels;
            for (int c = 0; c < out_channels; c++) {
                for (int i = 0; i < frames; i++) {
                    float value = pcm[c][i] * 32767.0f;
                    value = value > 32767.0f ? 32767.0f : (value < -32768.0f ? -32768.0f : value);
                    out[(size_t)i * out_channels + c] = (int16_t)lrintf(value);
                }
            }
            ogv->sound_frames += frames;
            vorbis_synthesis_read(&ogv->vorbis_dsp, frames);
        }
    }
}

/* ---------------------------------------------------------------------------------------------- */
/* Picture conversion                                                                             */
/* ---------------------------------------------------------------------------------------------- */

static uint8_t clamp8(int value) {
    return (uint8_t)(value < 0 ? 0 : (value > 255 ? 255 : value));
}

/* Y'CbCr (BT.601, limited range) of the cropped picture area to RGBA8. */
static void to_rgba(const Ogv* ogv, th_ycbcr_buffer planes, uint8_t* rgba) {
    const th_info* info = &ogv->theora_info;
    int shift_x = info->pixel_fmt != TH_PF_444;
    int shift_y = info->pixel_fmt == TH_PF_420;
    for (int y = 0; y < (int)info->pic_height; y++) {
        int row = y + (int)info->pic_y;
        const uint8_t* luma = planes[0].data + (size_t)row * planes[0].stride;
        const uint8_t* blue = planes[1].data + (size_t)(row >> shift_y) * planes[1].stride;
        const uint8_t* red = planes[2].data + (size_t)(row >> shift_y) * planes[2].stride;
        uint8_t* out = rgba + (size_t)y * info->pic_width * 4;
        for (int x = 0; x < (int)info->pic_width; x++) {
            int column = x + (int)info->pic_x;
            int c = (luma[column] - 16) * 298;
            int d = blue[column >> shift_x] - 128;
            int e = red[column >> shift_x] - 128;
            out[0] = clamp8((c + 409 * e + 128) >> 8);
            out[1] = clamp8((c - 100 * d - 208 * e + 128) >> 8);
            out[2] = clamp8((c + 516 * d + 128) >> 8);
            out[3] = 255;
            out += 4;
        }
    }
}

/* ---------------------------------------------------------------------------------------------- */
/* Open, rewind, close                                                                            */
/* ---------------------------------------------------------------------------------------------- */

static void release_streams(Ogv* ogv) {
    if (ogv->has_theora) {
        ogg_stream_clear(&ogv->theora_stream);
        th_decode_free(ogv->theora_decoder);
        th_setup_free(ogv->theora_setup);
        th_comment_clear(&ogv->theora_comment);
        th_info_clear(&ogv->theora_info);
    }
    if (ogv->has_vorbis) {
        ogg_stream_clear(&ogv->vorbis_stream);
        vorbis_block_clear(&ogv->vorbis_block_);
        vorbis_dsp_clear(&ogv->vorbis_dsp);
        vorbis_comment_clear(&ogv->vorbis_comment_);
        vorbis_info_clear(&ogv->vorbis_info_);
    }
    ogv->has_theora = ogv->has_vorbis = 0;
    ogv->theora_decoder = NULL;
    ogv->theora_setup = NULL;
    ogg_sync_clear(&ogv->sync);
}

/* Reads the stream headers from the start of the file and prepares both decoders. Returns 0 when
 * there is no Theora picture to play. */
static int start(Ogv* ogv) {
    ogg_page page;
    ogg_packet packet;
    int theora_headers = 0, vorbis_headers = 0;

    ogg_sync_init(&ogv->sync);
    th_info_init(&ogv->theora_info);
    th_comment_init(&ogv->theora_comment);
    vorbis_info_init(&ogv->vorbis_info_);
    vorbis_comment_init(&ogv->vorbis_comment_);
    ogv->has_theora = ogv->has_vorbis = 0;
    ogv->sound_frames = 0;
    ogv->sound_taken = 0;
    ogv->ended = 0;
    ogv->pending = 0;

    /* The first page of every stream (BOS) announces it; later header packets follow. */
    while (next_page(ogv, &page)) {
        if (!ogg_page_bos(&page)) {
            /* All streams are announced: keep this page for the header packets below. */
            if (ogv->has_theora) {
                ogg_stream_pagein(&ogv->theora_stream, &page);
            }
            if (ogv->has_vorbis) {
                ogg_stream_pagein(&ogv->vorbis_stream, &page);
            }
            break;
        }
        ogg_stream_state probe;
        ogg_stream_init(&probe, ogg_page_serialno(&page));
        ogg_stream_pagein(&probe, &page);
        if (ogg_stream_packetpeek(&probe, &packet) > 0) {
            if (!ogv->has_theora
                && th_decode_headerin(&ogv->theora_info, &ogv->theora_comment, &ogv->theora_setup,
                                      &packet) >= 0) {
                ogv->theora_stream = probe;
                ogv->has_theora = 1;
                ogg_stream_packetout(&ogv->theora_stream, NULL);
                theora_headers = 1;
                continue;
            }
            if (!ogv->has_vorbis
                && vorbis_synthesis_headerin(&ogv->vorbis_info_, &ogv->vorbis_comment_, &packet)
                       >= 0) {
                ogv->vorbis_stream = probe;
                ogv->has_vorbis = 1;
                ogg_stream_packetout(&ogv->vorbis_stream, NULL);
                vorbis_headers = 1;
                continue;
            }
        }
        ogg_stream_clear(&probe); /* a stream we do not play */
    }
    
    /* Remaining header packets: Theora has 3 in all, Vorbis 3 in all. */
    while ((ogv->has_theora && theora_headers < 3) || (ogv->has_vorbis && vorbis_headers < 3)) {
        int progressed = 0;
        while (ogv->has_theora && theora_headers < 3
               && ogg_stream_packetpeek(&ogv->theora_stream, &packet) > 0) {
            if (th_decode_headerin(&ogv->theora_info, &ogv->theora_comment, &ogv->theora_setup,
                                   &packet) < 0) {
                release_streams(ogv);
                return 0;
            }
            ogg_stream_packetout(&ogv->theora_stream, NULL);
            theora_headers++;
            progressed = 1;
        }
        while (ogv->has_vorbis && vorbis_headers < 3
               && ogg_stream_packetpeek(&ogv->vorbis_stream, &packet) > 0) {
            if (vorbis_synthesis_headerin(&ogv->vorbis_info_, &ogv->vorbis_comment_, &packet)
                < 0) {
                release_streams(ogv);
                return 0;
            }
            ogg_stream_packetout(&ogv->vorbis_stream, NULL);
            vorbis_headers++;
            progressed = 1;
        }
        if (progressed) {
            continue;
        }
        if (!next_page(ogv, &page)) {
            break;
        }
        if (ogv->has_theora) {
            ogg_stream_pagein(&ogv->theora_stream, &page);
        }
        if (ogv->has_vorbis) {
            ogg_stream_pagein(&ogv->vorbis_stream, &page);
        }
    }
    if (!ogv->has_theora || theora_headers < 3) {
        release_streams(ogv);
        return 0;
    }
    ogv->theora_decoder = th_decode_alloc(&ogv->theora_info, ogv->theora_setup);
    if (ogv->has_vorbis && vorbis_headers == 3) {
        vorbis_synthesis_init(&ogv->vorbis_dsp, &ogv->vorbis_info_);
        vorbis_block_init(&ogv->vorbis_dsp, &ogv->vorbis_block_);
    } else if (ogv->has_vorbis) {
        ogg_stream_clear(&ogv->vorbis_stream);
        vorbis_comment_clear(&ogv->vorbis_comment_);
        vorbis_info_clear(&ogv->vorbis_info_);
        ogv->has_vorbis = 0;
    }
    return 1;
}

/* Time of the last picture, from the last Theora page near the end of the file; 0 when unknown. */
static double find_duration(Ogv* ogv) {
    FILE* file = ogv->file;
    if (fseek(file, 0, SEEK_END) != 0) {
        return 0;
    }
    long size = ftell(file);
    long from = size > TAIL_SCAN ? size - TAIL_SCAN : 0;
    if (size <= 0 || fseek(file, from, SEEK_SET) != 0) {
        return 0;
    }
    ogg_sync_state sync;
    ogg_sync_init(&sync);
    ogg_page page;
    int64_t granule = -1;
    int serial = ogg_stream_check(&ogv->theora_stream) == 0 ? ogv->theora_stream.serialno : 0;
    int reading = 1;
    while (reading) {
        int result = ogg_sync_pageout(&sync, &page);
        if (result > 0) {
            if (ogg_page_serialno(&page) == serial && ogg_page_granulepos(&page) >= 0) {
                granule = ogg_page_granulepos(&page);
            }
        } else {
            char* buffer = ogg_sync_buffer(&sync, READ_CHUNK);
            size_t got = fread(buffer, 1, READ_CHUNK, file);
            if (got == 0) {
                reading = 0;
            } else {
                ogg_sync_wrote(&sync, (long)got);
            }
        }
    }
    ogg_sync_clear(&sync);
    double seconds = granule >= 0 ? th_granule_time(ogv->theora_decoder, granule) : 0;
    return seconds > 0 ? seconds : 0;
}

KATSA_EXPORT void* katsa_ogv_open(const char* path, KatsaOgvInfo* info) {
    Ogv* ogv = (Ogv*)calloc(1, sizeof(Ogv));
    if (!ogv) {
        return NULL;
    }
    ogv->file = katsa_open_file(path, "rb");
    ogv->path = strdup(path);
    if (!ogv->file || !ogv->path || !start(ogv)) {
        if (ogv->file) {
            fclose(ogv->file);
        }
        free(ogv->path);
        free(ogv);
        return NULL;
    }
    ogv->duration = find_duration(ogv);
    /* find_duration moved the file position: read from the start again. */
    release_streams(ogv);
    fseek(ogv->file, 0, SEEK_SET);
    if (!start(ogv)) {
        fclose(ogv->file);
        free(ogv->path);
        free(ogv);
        return NULL;
    }
    const th_info* theora = &ogv->theora_info;
    info->width = (int)theora->pic_width;
    info->height = (int)theora->pic_height;
    info->fps = theora->fps_denominator > 0
                    ? (double)theora->fps_numerator / (double)theora->fps_denominator
                    : 30.0;
    info->duration = ogv->duration;
    info->has_audio = ogv->has_vorbis;
    info->sample_rate = ogv->has_vorbis ? (int)ogv->vorbis_info_.rate : 0;
    info->channels = ogv->has_vorbis ? (ogv->vorbis_info_.channels > 1 ? MAX_CHANNELS : 1) : 0;
    return ogv;
}

KATSA_EXPORT void katsa_ogv_close(void* handle) {
    Ogv* ogv = (Ogv*)handle;
    if (!ogv) {
        return;
    }
    release_streams(ogv);
    fclose(ogv->file);
    free(ogv->sound);
    free(ogv->path);
    free(ogv);
}

KATSA_EXPORT int katsa_ogv_rewind(void* handle) {
    Ogv* ogv = (Ogv*)handle;
    release_streams(ogv);
    if (fseek(ogv->file, 0, SEEK_SET) != 0) {
        return 0;
    }
    return start(ogv);
}

/* ---------------------------------------------------------------------------------------------- */
/* Decoding                                                                                       */
/* ---------------------------------------------------------------------------------------------- */

/* Decodes packets until a picture is ready (it stays in the decoder). Returns 1 and sets `time`
 * (seconds), or 0 at the end of the file. */
static int decode_picture(Ogv* ogv, double* time) {
    ogg_packet packet;
    ogg_page page;
    while (!ogv->ended) {
        if (ogg_stream_packetout(&ogv->theora_stream, &packet) > 0) {
            ogg_int64_t granule = -1;
            int result = th_decode_packetin(ogv->theora_decoder, &packet, &granule);
            if (result == 0 || result == TH_DUPFRAME) {
                *time = th_granule_time(ogv->theora_decoder, granule);
                return 1;
            }
            continue; /* a damaged packet: wait for the next picture */
        }
        if (!next_page(ogv, &page)) {
            ogv->ended = 1;
            break;
        }
        ogg_stream_pagein(&ogv->theora_stream, &page);
        if (ogv->has_vorbis && !ogv->sound_off) {
            ogg_stream_pagein(&ogv->vorbis_stream, &page);
            decode_sound(ogv);
        }
    }
    return 0;
}

/* Decodes up to the next picture and converts it to `rgba` (width * height * 4 bytes). Returns 1
 * and sets `time` (seconds), or 0 at the end of the file. */
KATSA_EXPORT int katsa_ogv_next(void* handle, uint8_t* rgba, double* time) {
    Ogv* ogv = (Ogv*)handle;
    if (!ogv->pending && !decode_picture(ogv, &ogv->pending_time)) {
        return 0;
    }
    ogv->pending = 0;
    th_ycbcr_buffer planes;
    th_decode_ycbcr_out(ogv->theora_decoder, planes);
    to_rgba(ogv, planes, rgba);
    *time = ogv->pending_time;
    return 1;
}

/* Fast-forwards without colour conversion to the first picture at or after `target` seconds; the
 * next katsa_ogv_next returns that picture. Sound decoded on the way is dropped. Returns 0 when
 * the file ends first. */
KATSA_EXPORT int katsa_ogv_skip_to(void* handle, double target) {
    Ogv* ogv = (Ogv*)handle;
    double time = 0;
    while (decode_picture(ogv, &time)) {
        if (time >= target) {
            ogv->pending = 1;
            ogv->pending_time = time;
            return 1;
        }
    }
    return 0;
}

/* Copies up to `capacity` decoded sound frames into `out`; returns how many. `time` is the time of
 * the first frame handed out, counted from the start of the stream. */
KATSA_EXPORT int katsa_ogv_audio(void* handle, int16_t* out, int capacity, double* time) {
    Ogv* ogv = (Ogv*)handle;
    if (!ogv->has_vorbis || ogv->sound_frames == 0) {
        return 0;
    }
    int channels = ogv->vorbis_info_.channels > 1 ? MAX_CHANNELS : 1;
    int frames = ogv->sound_frames < capacity ? ogv->sound_frames : capacity;
    memcpy(out, ogv->sound, (size_t)frames * channels * sizeof(int16_t));
    memmove(ogv->sound, ogv->sound + (size_t)frames * channels,
            (size_t)(ogv->sound_frames - frames) * channels * sizeof(int16_t));
    *time = (double)ogv->sound_taken / (double)ogv->vorbis_info_.rate;
    ogv->sound_frames -= frames;
    ogv->sound_taken += frames;
    return frames;
}

/* Stops the picture decoding of this handle from collecting sound: another handle on the same file
 * supplies it through katsa_ogv_pump_audio, so the sound is not tied to how far pictures are read. */
KATSA_EXPORT void katsa_ogv_set_sound(void* handle, int enabled) {
    ((Ogv*)handle)->sound_off = !enabled;
}

/* Reads only the Vorbis stream (pictures are skipped without decoding) until at least
 * `min_frames` sound frames wait in the buffer. Returns the number of buffered frames; 0 means the
 * end of the file with nothing left. */
KATSA_EXPORT int katsa_ogv_pump_audio(void* handle, int min_frames) {
    Ogv* ogv = (Ogv*)handle;
    ogg_page page;
    while (ogv->has_vorbis && !ogv->ended && ogv->sound_frames < min_frames) {
        if (!next_page(ogv, &page)) {
            ogv->ended = 1;
            break;
        }
        if (ogg_page_serialno(&page) == ogv->vorbis_stream.serialno) {
            ogg_stream_pagein(&ogv->vorbis_stream, &page);
            decode_sound(ogv);
        }
    }
    return ogv->sound_frames;
}
