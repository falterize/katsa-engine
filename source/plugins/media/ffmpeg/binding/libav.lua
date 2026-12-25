-- LuaJIT binding to the FFmpeg shared libraries (libavformat, libavcodec, libswscale,
-- libswresample, libavutil). The libraries are optional: `Libav.load(config)` returns nil and a message
-- when they are not installed, and the engine keeps running without video.
--
-- Supported: FFmpeg 5.1 or newer (libavcodec 59 and up). Only the leading fields of a few structs are
-- declared, the ones whose layout did not change between 5.1 and 8.x (AVPacket, AVStream,
-- the head of AVFormatContext up to `streams`, the first two fields of AVCodecParameters). AVCodecParameters (coded_side_data) and
-- AVFormatContext (stream groups, chapters) gained fields in front of the ones read here with
-- FFmpeg 7.0 (libavcodec/libavformat 61), and AVFrame differs from FFmpeg 8 on: all are declared twice. Everything else goes through function calls and AVOption getters.
-- The encoder writes two AVFrame fields far from the head (sample_rate, ch_layout); their offsets
-- per libavutil major version are in FRAME_AUDIO, measured from the FFmpeg headers of each
-- release (fields only move at a major version).
local ffi = require('ffi')

ffi.cdef([[
typedef struct AVRational { int num; int den; } AVRational;
typedef struct AVChannelLayout { int order; int nb_channels; uint64_t mask; void* opaque; } AVChannelLayout;
typedef struct AVPacket {
    void* buf; int64_t pts; int64_t dts; uint8_t* data; int size; int stream_index; int flags;
    void* side_data; int side_data_elems; int64_t duration;
} AVPacket;
typedef struct AVFrameOld {
    uint8_t* data[8]; int linesize[8]; uint8_t** extended_data; int width; int height;
    int nb_samples; int format; int key_frame; int pict_type; AVRational sample_aspect_ratio; int64_t pts;
} AVFrameOld;
typedef struct AVFrameNew {
    uint8_t* data[8]; int linesize[8]; uint8_t** extended_data; int width; int height;
    int nb_samples; int format; int pict_type; AVRational sample_aspect_ratio; int64_t pts;
} AVFrameNew;
typedef struct AVCodecParameters {
    int codec_type; int codec_id;
} AVCodecParameters;
typedef struct AVCodecParametersOld {
    int codec_type; int codec_id; uint32_t codec_tag; uint8_t* extradata; int extradata_size;
    int format; int64_t bit_rate; int bits_per_coded_sample; int bits_per_raw_sample; int profile;
    int level; int width; int height;
} AVCodecParametersOld;
typedef struct AVCodecParametersNew {
    int codec_type; int codec_id; uint32_t codec_tag; uint8_t* extradata; int extradata_size;
    void* coded_side_data; int nb_coded_side_data;
    int format; int64_t bit_rate; int bits_per_coded_sample; int bits_per_raw_sample; int profile;
    int level; int width; int height;
} AVCodecParametersNew;
typedef struct AVCodecHead {
    const char* name; const char* long_name; int type; int id; int capabilities;
} AVCodecHead;
typedef struct AVStream {
    void* av_class; int index; int id; AVCodecParameters* codecpar; void* priv_data;
    AVRational time_base; int64_t start_time; int64_t duration; int64_t nb_frames; int disposition;
} AVStream;
typedef struct AVFormatContext {
    void* av_class; void* iformat; void* oformat; void* priv_data; void* pb; int ctx_flags;
    unsigned nb_streams; AVStream** streams; char* url; int64_t start_time; int64_t duration;
} AVFormatContext;
typedef struct AVFormatContextOld {
    void* av_class; void* iformat; void* oformat; void* priv_data; void* pb; int ctx_flags;
    unsigned nb_streams; AVStream** streams; char* url; int64_t start_time; int64_t duration;
} AVFormatContextOld;
typedef struct AVFormatContextNew {
    void* av_class; void* iformat; void* oformat; void* priv_data; void* pb; int ctx_flags;
    unsigned nb_streams; AVStream** streams; unsigned nb_stream_groups; void** stream_groups;
    unsigned nb_chapters; void** chapters; char* url; int64_t start_time; int64_t duration;
} AVFormatContextNew;

unsigned avformat_version(void);
int avformat_open_input(AVFormatContext** ps, const char* url, void* fmt, void** options);
int avformat_find_stream_info(AVFormatContext* ic, void** options);
void avformat_close_input(AVFormatContext** s);
int av_read_frame(AVFormatContext* s, AVPacket* pkt);
int avformat_seek_file(AVFormatContext* s, int stream_index, int64_t min_ts, int64_t ts,
    int64_t max_ts, int flags);
int avformat_alloc_output_context2(AVFormatContext** ctx, void* oformat, const char* format_name,
    const char* filename);
AVStream* avformat_new_stream(AVFormatContext* s, const void* codec);
int avformat_write_header(AVFormatContext* s, void** options);
int av_interleaved_write_frame(AVFormatContext* s, AVPacket* pkt);
int av_write_trailer(AVFormatContext* s);
void avformat_free_context(AVFormatContext* s);
int avio_open(void** s, const char* url, int flags);
int avio_closep(void** s);

unsigned avcodec_version(void);
AVPacket* av_packet_alloc(void);
void av_packet_free(AVPacket** pkt);
void av_packet_unref(AVPacket* pkt);
const void* avcodec_find_decoder(int id);
void* avcodec_alloc_context3(const void* codec);
void avcodec_free_context(void** ctx);
int avcodec_parameters_to_context(void* ctx, const AVCodecParameters* par);
int avcodec_open2(void* ctx, const void* codec, void** options);
int avcodec_send_packet(void* ctx, const AVPacket* pkt);
int avcodec_receive_frame(void* ctx, void* frame);
void avcodec_flush_buffers(void* ctx);
AVCodecParameters* avcodec_parameters_alloc(void);
void avcodec_parameters_free(AVCodecParameters** par);
const void* avcodec_find_encoder_by_name(const char* name);
int avcodec_parameters_from_context(AVCodecParameters* par, const void* codec);
int avcodec_send_frame(void* ctx, const void* frame);
int avcodec_receive_packet(void* ctx, AVPacket* pkt);
void av_packet_rescale_ts(AVPacket* pkt, AVRational tb_src, AVRational tb_dst);

unsigned avutil_version(void);
void* av_frame_alloc(void);
void av_frame_free(void** frame);
void av_frame_unref(void* frame);
int av_frame_get_buffer(void* frame, int align);
int av_frame_make_writable(void* frame);
int av_opt_set(void* obj, const char* name, const char* val, int search_flags);
int av_opt_set_int(void* obj, const char* name, int64_t val, int search_flags);
int av_opt_set_q(void* obj, const char* name, AVRational val, int search_flags);
int av_opt_set_chlayout(void* obj, const char* name, const AVChannelLayout* layout, int search_flags);
int av_channel_layout_copy(AVChannelLayout* dst, const AVChannelLayout* src);
int av_opt_get_int(void* obj, const char* name, int flags, int64_t* out);
int av_opt_get_chlayout(void* obj, const char* name, int flags, AVChannelLayout* out);
void av_channel_layout_default(AVChannelLayout* layout, int nb_channels);
void av_channel_layout_uninit(AVChannelLayout* layout);
void av_log_set_level(int level);
int av_strerror(int errnum, char* buffer, size_t size);

typedef struct SwsContext SwsContext;
SwsContext* sws_getContext(int srcW, int srcH, int srcFormat, int dstW, int dstH, int dstFormat,
    int flags, void* srcFilter, void* dstFilter, const double* param);
int sws_scale(SwsContext* c, const uint8_t* const* srcSlice, const int* srcStride, int srcSliceY,
    int srcSliceH, uint8_t* const* dst, const int* dstStride);
void sws_freeContext(SwsContext* c);

typedef struct SwrContext SwrContext;
int swr_alloc_set_opts2(SwrContext** ps, const AVChannelLayout* out_ch_layout, int out_sample_fmt,
    int out_sample_rate, const AVChannelLayout* in_ch_layout, int in_sample_fmt, int in_sample_rate,
    int log_offset, void* log_ctx);
int swr_init(SwrContext* s);
int swr_convert(SwrContext* s, uint8_t** out, int out_count, const uint8_t** in, int in_count);
int64_t swr_get_delay(SwrContext* s, int64_t base);
void swr_free(SwrContext** s);
]])

local Libav = {
    -- AVMediaType and a few enum values the decoder passes around.
    VIDEO = 0,
    AUDIO = 1,
    PIX_FMT_RGBA = 26,
    PIX_FMT_YUV420P = 0,
    SAMPLE_FMT_S16 = 1,
    SAMPLE_FMT_FLT = 3,
    SAMPLE_FMT_S16P = 6,
    SAMPLE_FMT_FLTP = 8,
    SEARCH_CHILDREN = 1, -- AV_OPT_SEARCH_CHILDREN: codec private options too
    AVIO_WRITE = 2,
    CAP_VARIABLE_FRAME_SIZE = 0x10000,
    NOPTS = ffi.cast('int64_t', 0x8000000000000000ULL),
    SEEK_BACKWARD = 1,
    AGAIN = -11, -- AVERROR(EAGAIN) on every supported platform
    EOF = -541478725, -- AVERROR_EOF: -MKTAG('E','O','F',' ')
}

-- Byte offsets of AVFrame.sample_rate and AVFrame.ch_layout by libavutil major version
-- (FFmpeg 5.1 and 6.x, 7.x, 8.x).
local FRAME_AUDIO = {
    [57] = { sampleRate = 208, layout = 448 },
    [58] = { sampleRate = 208, layout = 448 },
    [59] = { sampleRate = 192, layout = 408 },
    [60] = { sampleRate = 180, layout = 384 },
}

local libraries, failure

-- Loads the first library of `names` (full file paths or bare names); nil plus the first error.
local function first(names)
    local reason
    for _, name in ipairs(names) do
        local ok, library = pcall(ffi.load, name)
        if ok then
            return library
        end
        reason = reason or tostring(library):match('[^\r\n]*')
    end
    return nil, reason or 'no candidates'
end

-- `config` comes from library.lua (the main thread resolves files; a decoder thread cannot):
-- { merged = '<path to the one-file build>' } or { system = { util = { names }, codec = ... } }.
-- Returns { format, codec, util, scale, resample, frameType, ... } or nil plus the reason.
function Libav.load(config)
    if libraries ~= nil then
        return libraries or nil, failure
    end
    if not config then
        return nil, 'FFmpeg library location is unknown (enable the ffmpeg plugin)'
    end
    local loaded = {}
    if config.merged then
        -- One library answers for all five names.
        local merged, message = first({ config.merged })
        if not merged then
            libraries, failure = false, message
            return nil, message
        end
        for _, key in ipairs({ 'util', 'resample', 'codec', 'scale', 'format' }) do
            loaded[key] = merged
        end
    else
        -- util first: the other libraries depend on it.
        for _, key in ipairs({ 'util', 'resample', 'codec', 'scale', 'format' }) do
            local library, message = first(config.system[key] or {})
            if not library then
                libraries, failure = false, ('Cannot load FFmpeg (%s): %s'):format(key, message)
                return nil, failure
            end
            loaded[key] = library
        end
    end
    local major = loaded.codec.avcodec_version() / 65536
    if major < 59 then
        libraries = false
        failure = ('FFmpeg is too old (libavcodec %d); 5.1 or newer is needed'):format(major)
        return nil, failure
    end
    local formatMajor = loaded.format.avformat_version() / 65536
    loaded.formatType = formatMajor >= 61 and 'AVFormatContextNew*' or 'AVFormatContextOld*'
    loaded.parametersType = major >= 61 and 'AVCodecParametersNew*' or 'AVCodecParametersOld*'
    -- FFmpeg 8 (avutil 60) dropped AVFrame.key_frame, which moved pts.
    local utilMajor = math.floor(loaded.util.avutil_version() / 65536)
    loaded.frameType = utilMajor >= 60 and 'AVFrameNew*' or 'AVFrameOld*'
    loaded.frameAudio = FRAME_AUDIO[utilMajor] -- nil on a newer FFmpeg: no sound is encoded
    loaded.util.av_log_set_level(-8) -- quiet: no per-file chatter on stderr
    libraries = loaded
    return loaded
end

-- Message for a negative AVERROR code.
function Libav.describe(code)
    local lib = assert(libraries, 'FFmpeg is not loaded')
    local buffer = ffi.new('char[128]')
    lib.util.av_strerror(code, buffer, 128)
    return ffi.string(buffer)
end

return Libav
