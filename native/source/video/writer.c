/*
 * katsa_video / writer: records Ogg Theora video with Vorbis sound (libogg, libtheora's encoder,
 * libvorbisenc). The counterpart of video.c, with the same libraries on every platform.
 * The Lua side (source/engine/video/encoders/theora.lua) pushes frames and sound one at a time:
 *
 *   katsa_ogv_writer_open    creates the file and writes the stream headers
 *   katsa_ogv_writer_frame   encodes one RGBA8 picture (shown for 1 / fps seconds)
 *   katsa_ogv_writer_audio   encodes interleaved int16 sound
 *   katsa_ogv_writer_close   flushes both streams and closes the file (0 when a write failed)
 *
 * Pages of the two streams are written in time order, so players can stream the file. Everything
 * runs on the thread that calls it; a handle is not shared between threads.
 */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#include <ogg/ogg.h>
#include <theora/theoraenc.h>
#include <vorbis/vorbisenc.h>

#include "common/export.h"
#include "common/file.h"

enum { VIDEO = 0, AUDIO = 1 };

typedef struct {
    int width, height;     /* picture size, any (the coded frame is padded to multiples of 16) */
    int fps_numerator, fps_denominator;
    int quality;           /* Theora quality 0..63 (0 with a bitrate) */
    int bitrate;           /* bits per second; 0 picks by quality */
    int keyframe_interval; /* the most frames between key frames */
    int sample_rate;       /* 0 records no sound */
    int channels;          /* 1 or 2 */
    float audio_quality;   /* Vorbis quality -0.1..1 */
} KatsaOgvWriterInfo;

/* One page of a stream copied out of libogg (the next packet would overwrite it), with the time
 * at which it ends. */
typedef struct {
    unsigned char* data;
    long size, capacity;
    double time;
    int ready;
} Page;

typedef struct {
    FILE* file;
    int failed;

    th_info theora_info;
    th_enc_ctx* theora;
    th_ycbcr_buffer planes;
    unsigned char* plane_memory;
    int held; /* `planes` hold a picture not yet encoded (the last one ends the stream) */

    int has_audio, channels;
    vorbis_info vorbis_info_;
    vorbis_comment vorbis_comment_;
    vorbis_dsp_state vorbis_dsp;
    vorbis_block vorbis_block_;

    ogg_stream_state streams[2];
    Page pages[2];
    double last_time[2]; /* time of the last page of each stream (pages may end no packet) */
} Writer;

/* ---------------------------------------------------------------------------------------------- */
/* Pages                                                                                          */
/* ---------------------------------------------------------------------------------------------- */

static void write_bytes(Writer* w, const unsigned char* data, long size) {
    if (!w->failed && fwrite(data, 1, (size_t)size, w->file) != (size_t)size) {
        w->failed = 1;
    }
}

static void write_page(Writer* w, const ogg_page* page) {
    write_bytes(w, page->header, page->header_len);
    write_bytes(w, page->body, page->body_len);
}

static double page_time(Writer* w, int stream, const ogg_page* page) {
    ogg_int64_t granule = ogg_page_granulepos(page);
    if (granule >= 0) {
        w->last_time[stream] = stream == VIDEO ? th_granule_time(w->theora, granule)
                                               : vorbis_granule_time(&w->vorbis_dsp, granule);
    }
    return w->last_time[stream];
}

/* Takes the next finished page of `stream` into its slot; with `flush` a partial one too. */
static int take_page(Writer* w, int stream, int flush) {
    Page* slot = &w->pages[stream];
    ogg_page page;
    if (slot->ready) {
        return 1;
    }
    if (!(flush ? ogg_stream_flush(&w->streams[stream], &page)
                : ogg_stream_pageout(&w->streams[stream], &page))) {
        return 0;
    }
    long size = page.header_len + page.body_len;
    if (size > slot->capacity) {
        unsigned char* grown = realloc(slot->data, (size_t)size);
        if (!grown) {
            w->failed = 1;
            return 0;
        }
        slot->data = grown;
        slot->capacity = size;
    }
    memcpy(slot->data, page.header, (size_t)page.header_len);
    memcpy(slot->data + page.header_len, page.body, (size_t)page.body_len);
    slot->size = size;
    slot->time = page_time(w, stream, &page);
    slot->ready = 1;
    return 1;
}

/* Writes the pages that are due, earliest first. A page waits until the other stream has one
 * too (or, with `flush`, has nothing left), so both streams stay interleaved by time. */
static void write_due(Writer* w, int flush) {
    for (;;) {
        int video = take_page(w, VIDEO, flush);
        int audio = w->has_audio && take_page(w, AUDIO, flush);
        int pick;
        if (video && audio) {
            pick = w->pages[AUDIO].time < w->pages[VIDEO].time ? AUDIO : VIDEO;
        } else if (video && (flush || !w->has_audio)) {
            pick = VIDEO;
        } else if (audio && flush) {
            pick = AUDIO;
        } else {
            return;
        }
        write_bytes(w, w->pages[pick].data, w->pages[pick].size);
        w->pages[pick].ready = 0;
    }
}

/* ---------------------------------------------------------------------------------------------- */
/* Headers                                                                                        */
/* ---------------------------------------------------------------------------------------------- */

static int start_theora(Writer* w, const KatsaOgvWriterInfo* info) {
    th_info* t = &w->theora_info;
    th_info_init(t);
    t->frame_width = (ogg_uint32_t)((info->width + 15) & ~15);
    t->frame_height = (ogg_uint32_t)((info->height + 15) & ~15);
    t->pic_width = (ogg_uint32_t)info->width;
    t->pic_height = (ogg_uint32_t)info->height;
    t->pic_x = t->pic_y = 0;
    t->fps_numerator = (ogg_uint32_t)info->fps_numerator;
    t->fps_denominator = (ogg_uint32_t)info->fps_denominator;
    t->aspect_numerator = t->aspect_denominator = 1;
    t->colorspace = TH_CS_UNSPECIFIED;
    t->pixel_fmt = TH_PF_420;
    t->target_bitrate = info->bitrate;
    t->quality = info->bitrate > 0 ? 0 : info->quality;
    w->theora = th_encode_alloc(t);
    if (!w->theora) {
        return 0;
    }
    if (info->keyframe_interval > 0) {
        ogg_uint32_t interval = (ogg_uint32_t)info->keyframe_interval;
        th_encode_ctl(w->theora, TH_ENCCTL_SET_KEYFRAME_FREQUENCY_FORCE, &interval,
                      sizeof(interval));
    }

    /* Y plane at the coded size, Cb and Cr at half size (4:2:0). */
    size_t luma = (size_t)t->frame_width * t->frame_height;
    w->plane_memory = malloc(luma + luma / 2);
    if (!w->plane_memory) {
        return 0;
    }
    w->planes[0].width = (int)t->frame_width;
    w->planes[0].height = (int)t->frame_height;
    w->planes[0].stride = (int)t->frame_width;
    w->planes[0].data = w->plane_memory;
    for (int i = 1; i < 3; i++) {
        w->planes[i].width = (int)t->frame_width / 2;
        w->planes[i].height = (int)t->frame_height / 2;
        w->planes[i].stride = (int)t->frame_width / 2;
        w->planes[i].data = w->plane_memory + luma + (size_t)(i - 1) * luma / 4;
    }
    /* Neutral grey in the padding a picture never fills. */
    memset(w->plane_memory, 16, luma);
    memset(w->plane_memory + luma, 128, luma / 2);
    return 1;
}

static int start_vorbis(Writer* w, const KatsaOgvWriterInfo* info) {
    vorbis_info_init(&w->vorbis_info_);
    if (vorbis_encode_init_vbr(&w->vorbis_info_, info->channels, info->sample_rate,
                               info->audio_quality) != 0) {
        vorbis_info_clear(&w->vorbis_info_);
        return 0;
    }
    vorbis_comment_init(&w->vorbis_comment_);
    vorbis_analysis_init(&w->vorbis_dsp, &w->vorbis_info_);
    vorbis_block_init(&w->vorbis_dsp, &w->vorbis_block_);
    w->has_audio = 1;
    w->channels = info->channels;
    return 1;
}

/* The first header packet of each stream goes on a page of its own (the stream's BOS page), all
 * BOS pages first; the other headers follow, flushed so that data starts on a fresh page. */
static void write_headers(Writer* w) {
    th_comment comment;
    ogg_packet packet;
    th_comment_init(&comment);
    th_encode_flushheader(w->theora, &comment, &packet);
    ogg_stream_packetin(&w->streams[VIDEO], &packet);
    ogg_page page;
    while (ogg_stream_flush(&w->streams[VIDEO], &page)) {
        write_page(w, &page);
    }
    ogg_packet identification, comments, codebooks;
    if (w->has_audio) {
        vorbis_analysis_headerout(&w->vorbis_dsp, &w->vorbis_comment_, &identification, &comments,
                                  &codebooks);
        ogg_stream_packetin(&w->streams[AUDIO], &identification);
        while (ogg_stream_flush(&w->streams[AUDIO], &page)) {
            write_page(w, &page);
        }
    }
    while (th_encode_flushheader(w->theora, &comment, &packet) > 0) {
        ogg_stream_packetin(&w->streams[VIDEO], &packet);
    }
    while (ogg_stream_flush(&w->streams[VIDEO], &page)) {
        write_page(w, &page);
    }
    if (w->has_audio) {
        ogg_stream_packetin(&w->streams[AUDIO], &comments);
        ogg_stream_packetin(&w->streams[AUDIO], &codebooks);
        while (ogg_stream_flush(&w->streams[AUDIO], &page)) {
            write_page(w, &page);
        }
    }
    th_comment_clear(&comment);
}

/* ---------------------------------------------------------------------------------------------- */
/* Encoding                                                                                       */
/* ---------------------------------------------------------------------------------------------- */

static uint8_t clamp8(int value) {
    return (uint8_t)(value < 0 ? 0 : (value > 255 ? 255 : value));
}

/* RGBA8 rows (top to bottom, or bottom to top with `flip`) to Y'CbCr 4:2:0, BT.601 limited
 * range: the inverse of video.c's to_rgba. Chroma is the average of each 2x2 block. */
static void to_ycbcr(Writer* w, const uint8_t* rgba, int stride, int flip) {
    int width = (int)w->theora_info.pic_width, height = (int)w->theora_info.pic_height;
    th_ycbcr_buffer* p = &w->planes;
    for (int y = 0; y < height; y += 2) {
        for (int x = 0; x < width; x += 2) {
            int blue = 0, red = 0, count = 0;
            for (int dy = 0; dy < 2 && y + dy < height; dy++) {
                int row = flip ? height - 1 - (y + dy) : y + dy;
                const uint8_t* line = rgba + (size_t)row * stride;
                uint8_t* luma = (*p)[0].data + (size_t)(y + dy) * (*p)[0].stride;
                for (int dx = 0; dx < 2 && x + dx < width; dx++) {
                    const uint8_t* px = line + (size_t)(x + dx) * 4;
                    int r = px[0], g = px[1], b = px[2];
                    luma[x + dx] = clamp8(((66 * r + 129 * g + 25 * b + 128) >> 8) + 16);
                    blue += ((-38 * r - 74 * g + 112 * b + 128) >> 8) + 128;
                    red += ((112 * r - 94 * g - 18 * b + 128) >> 8) + 128;
                    count++;
                }
            }
            size_t at = (size_t)(y / 2) * (*p)[1].stride + (size_t)(x / 2);
            (*p)[1].data[at] = clamp8(blue / count);
            (*p)[2].data[at] = clamp8(red / count);
        }
    }
}

/* Encodes the held picture; `last` marks the end of the video stream. */
static int encode_held(Writer* w, int last) {
    ogg_packet packet;
    if (!w->held) {
        return 1;
    }
    w->held = 0;
    if (th_encode_ycbcr_in(w->theora, w->planes) != 0) {
        return 0;
    }
    while (th_encode_packetout(w->theora, last, &packet) > 0) {
        ogg_stream_packetin(&w->streams[VIDEO], &packet);
    }
    return 1;
}

/* Moves finished Vorbis packets into the audio stream. */
static void drain_vorbis(Writer* w) {
    ogg_packet packet;
    while (vorbis_analysis_blockout(&w->vorbis_dsp, &w->vorbis_block_) == 1) {
        vorbis_analysis(&w->vorbis_block_, NULL);
        vorbis_bitrate_addblock(&w->vorbis_block_);
        while (vorbis_bitrate_flushpacket(&w->vorbis_dsp, &packet)) {
            ogg_stream_packetin(&w->streams[AUDIO], &packet);
        }
    }
}

static void release(Writer* w) {
    if (w->theora) {
        th_encode_free(w->theora);
        ogg_stream_clear(&w->streams[VIDEO]);
    }
    th_info_clear(&w->theora_info);
    if (w->has_audio) {
        vorbis_block_clear(&w->vorbis_block_);
        vorbis_dsp_clear(&w->vorbis_dsp);
        vorbis_comment_clear(&w->vorbis_comment_);
        vorbis_info_clear(&w->vorbis_info_);
        ogg_stream_clear(&w->streams[AUDIO]);
    }
    free(w->pages[VIDEO].data);
    free(w->pages[AUDIO].data);
    free(w->plane_memory);
    if (w->file) {
        fclose(w->file);
    }
    free(w);
}

/* ---------------------------------------------------------------------------------------------- */
/* API                                                                                            */
/* ---------------------------------------------------------------------------------------------- */

/* Creates `path` and writes the headers. NULL when the file cannot be created or a setting is
 * out of range (`error` gets the reason, up to `error_size` bytes). */
KATSA_EXPORT void* katsa_ogv_writer_open(const char* path, const KatsaOgvWriterInfo* info,
                                         char* error, int error_size) {
    const char* problem = NULL;
    Writer* w = calloc(1, sizeof(Writer));
    if (!w) {
        problem = "out of memory";
    } else if (info->width <= 0 || info->height <= 0 || info->width > 16384 ||
               info->height > 16384 || info->fps_numerator <= 0 || info->fps_denominator <= 0) {
        problem = "invalid picture size or frame rate";
    } else if (!start_theora(w, info)) {
        problem = "the Theora encoder rejected the settings";
    } else if (info->sample_rate > 0 && !start_vorbis(w, info)) {
        problem = "the Vorbis encoder rejected the sound settings";
    } else if (!(w->file = katsa_open_file(path, "wb"))) {
        problem = "cannot create the file";
    }
    if (problem) {
        snprintf(error, (size_t)error_size, "%s", problem);
        if (w) {
            release(w);
        }
        return NULL;
    }
    /* Stream serial numbers must differ within the file. */
    int serial = (int)time(NULL) ^ (int)(intptr_t)w;
    ogg_stream_init(&w->streams[VIDEO], serial);
    if (w->has_audio) {
        ogg_stream_init(&w->streams[AUDIO], serial + 1);
    }
    write_headers(w);
    return w;
}

/* Adds one picture: `rgba` rows of `stride` bytes, top row first unless `flip`. It is encoded
 * when the next one arrives (or at close, as the last of the stream). */
KATSA_EXPORT int katsa_ogv_writer_frame(void* handle, const uint8_t* rgba, int stride, int flip) {
    Writer* w = handle;
    if (!encode_held(w, 0)) {
        return 0;
    }
    to_ycbcr(w, rgba, stride, flip);
    w->held = 1;
    write_due(w, 0);
    return !w->failed;
}

/* Encodes `frames` frames of interleaved int16 sound (the channel count given at open). */
KATSA_EXPORT int katsa_ogv_writer_audio(void* handle, const int16_t* pcm, int frames) {
    Writer* w = handle;
    if (!w->has_audio || frames <= 0) {
        return !w->failed;
    }
    float** buffer = vorbis_analysis_buffer(&w->vorbis_dsp, frames);
    for (int i = 0; i < frames; i++) {
        for (int c = 0; c < w->channels; c++) {
            buffer[c][i] = pcm[i * w->channels + c] / 32768.0f;
        }
    }
    vorbis_analysis_wrote(&w->vorbis_dsp, frames);
    drain_vorbis(w);
    write_due(w, 0);
    return !w->failed;
}

/* Ends both streams, writes what is left and closes the file. Returns 0 when a write failed
 * (the disk is full, for example). The handle is freed either way. */
KATSA_EXPORT int katsa_ogv_writer_close(void* handle) {
    Writer* w = handle;
    if (!encode_held(w, 1)) {
        w->failed = 1;
    }
    if (w->has_audio) {
        vorbis_analysis_wrote(&w->vorbis_dsp, 0);
        drain_vorbis(w);
    }
    write_due(w, 1);
    int ok = !w->failed && fflush(w->file) == 0;
    release(w);
    return ok;
}
