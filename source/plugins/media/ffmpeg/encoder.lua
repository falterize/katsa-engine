-- Media encoder on the FFmpeg binding: writes WebM, MP4, MKV and MOV (FFmpeg picks the container
-- from the file name), video from RGBA frames and sound from interleaved 16-bit PCM. It has the
-- interface of the engine's built-in encoder (source/engine/video/encoders/theora.lua) and no
-- engine dependency, so it runs in the recorder thread and in tests alike.
--
--   local encoder = Encoder.open(path, settings)    -- or nil, message
--   encoder:frame(rgbaPointer, stride, flip)
--   encoder:audio(pcmPointer, frames)
--   encoder:close()                                 -- true, or nil and a message
--
-- The codecs are the first the FFmpeg build has from the lists below (the plugin's Windows build
-- ships VP9 and Opus; a system FFmpeg usually has more). Settings tuned for recording a game while
-- it runs: fast presets, quality from `settings.quality` unless a bitrate is given.
local ffi = require('ffi')
local Libav = require('source.plugins.media.ffmpeg.binding.libav')

ffi.cdef('void* memmove(void* destination, const void* source, size_t size);')

local Encoder = {}
Encoder.__index = Encoder

local VP = { 'libvpx-vp9', 'libvpx', 'libsvtav1', 'libaom-av1' }
local H264 =
    { 'libx264', 'libopenh264', 'h264_mf', 'libsvtav1', 'libaom-av1', 'libvpx-vp9', 'mpeg4' }
local CODECS = {
    webm = { video = VP, audio = { 'libopus', 'libvorbis', 'opus', 'vorbis' } },
    mp4 = { video = H264, audio = { 'aac', 'libopus', 'opus' } },
    mkv = {
        video = { 'libx264', 'libvpx-vp9', 'libsvtav1', 'libopenh264', 'mpeg4' },
        audio = { 'libopus', 'aac', 'libvorbis', 'flac' },
    },
}
CODECS.mov = CODECS.mp4

-- Sample formats tried for a sound encoder, the most common first.
local SAMPLE_FORMATS =
    { Libav.SAMPLE_FMT_FLTP, Libav.SAMPLE_FMT_FLT, Libav.SAMPLE_FMT_S16, Libav.SAMPLE_FMT_S16P }

-- Constant-quality settings per encoder: quality 0..1 to its scale, plus a fast preset.
local TUNING = {
    ['libvpx-vp9'] = function(q)
        return {
            crf = math.floor(63 - q * 48 + 0.5),
            b = 0,
            deadline = 'realtime',
            ['cpu-used'] = 8,
            ['row-mt'] = 1,
        }
    end,
    libvpx = function(q)
        return {
            crf = math.floor(63 - q * 59 + 0.5),
            b = 50000000,
            deadline = 'realtime',
            ['cpu-used'] = 8,
        }
    end,
    libsvtav1 = function(q)
        return { crf = math.floor(63 - q * 48 + 0.5), preset = 10 }
    end,
    ['libaom-av1'] = function(q)
        return { crf = math.floor(63 - q * 48 + 0.5), b = 0, usage = 'realtime', ['cpu-used'] = 8 }
    end,
    libx264 = function(q)
        return { crf = math.floor(51 - q * 33 + 0.5), preset = 'veryfast' }
    end,
}

local function setOptions(lib, context, options)
    for name, value in pairs(options) do
        if type(value) == 'number' then
            lib.util.av_opt_set_int(context, name, value, Libav.SEARCH_CHILDREN)
        else
            lib.util.av_opt_set(context, name, tostring(value), Libav.SEARCH_CHILDREN)
        end
    end
end

local function freeContext(lib, context)
    lib.codec.avcodec_free_context(ffi.new('void*[1]', context))
end

-- A codec context of `codec` with the parameters a struct carries (type, id, format, size): the
-- context's own fields are not declared, AVOptions set the rest.
local function newContext(lib, codec, kind, format, width, height)
    local context = lib.codec.avcodec_alloc_context3(codec)
    local parameters = lib.codec.avcodec_parameters_alloc()
    local fields = ffi.cast(lib.parametersType, parameters)
    fields.codec_type, fields.codec_id = kind, ffi.cast('const AVCodecHead*', codec).id
    fields.format, fields.width, fields.height = format, width or 0, height or 0
    lib.codec.avcodec_parameters_to_context(context, parameters)
    lib.codec.avcodec_parameters_free(ffi.new('AVCodecParameters*[1]', parameters))
    return context
end

-- The first video encoder of `names` that opens with these settings: context, codec name.
local function openVideo(lib, names, s)
    for _, name in ipairs(names) do
        local codec = lib.codec.avcodec_find_encoder_by_name(name)
        if codec ~= nil then
            local context =
                newContext(lib, codec, Libav.VIDEO, Libav.PIX_FMT_YUV420P, s.width, s.height)
            lib.util.av_opt_set_q(
                context,
                'time_base',
                ffi.new('AVRational', s.fpsDen, s.fpsNum),
                0
            )
            lib.util.av_opt_set_q(
                context,
                'framerate',
                ffi.new('AVRational', s.fpsNum, s.fpsDen),
                0
            )
            lib.util.av_opt_set_int(context, 'g', s.keyframeInterval or math.ceil(s.fps * 2), 0)
            lib.util.av_opt_set(context, 'flags', '+global_header', 0)
            if s.bitrate then
                lib.util.av_opt_set_int(context, 'b', s.bitrate, 0)
            elseif TUNING[name] then
                setOptions(lib, context, TUNING[name](s.quality or 0.75))
            else
                -- No quality scale known: bits per pixel from the quality.
                local bits = s.width * s.height * s.fps * (0.05 + (s.quality or 0.75) * 0.15)
                lib.util.av_opt_set_int(context, 'b', math.floor(bits), 0)
            end
            if lib.codec.avcodec_open2(context, codec, nil) >= 0 then
                return context, name
            end
            freeContext(lib, context)
        end
    end
end

-- The first sound encoder of `names` that opens: context, codec name, sample format, frame size.
local function openAudio(lib, names, audio)
    local layout = ffi.new('AVChannelLayout')
    lib.util.av_channel_layout_default(layout, audio.channels)
    for _, name in ipairs(names) do
        local codec = lib.codec.avcodec_find_encoder_by_name(name)
        for _, format in ipairs(codec ~= nil and SAMPLE_FORMATS or {}) do
            local context = newContext(lib, codec, Libav.AUDIO, format)
            lib.util.av_opt_set_int(context, 'ar', audio.rate, 0)
            lib.util.av_opt_set_chlayout(context, 'ch_layout', layout, 0)
            lib.util.av_opt_set_q(context, 'time_base', ffi.new('AVRational', 1, audio.rate), 0)
            lib.util.av_opt_set_int(
                context,
                'b',
                math.floor(48000 + (audio.quality or 0.4) * 160000) * audio.channels / 2,
                0
            )
            lib.util.av_opt_set(context, 'flags', '+global_header', 0)
            lib.util.av_opt_set(context, 'strict', 'experimental', 0)
            if lib.codec.avcodec_open2(context, codec, nil) >= 0 then
                local size = ffi.new('int64_t[1]')
                lib.util.av_opt_get_int(context, 'frame_size', 0, size)
                local variable = require('bit').band(
                    ffi.cast('const AVCodecHead*', codec).capabilities,
                    Libav.CAP_VARIABLE_FRAME_SIZE
                ) ~= 0
                local frames = tonumber(size[0])
                return context,
                    name,
                    format,
                    (frames > 0 and not variable) and frames or 1024,
                    layout
            end
            freeContext(lib, context)
        end
    end
end

local function addStream(lib, format, context)
    local stream = lib.format.avformat_new_stream(format, nil)
    lib.codec.avcodec_parameters_from_context(stream.codecpar, context)
    return stream
end

-- settings: width, height, fps (also as fpsNumerator / fpsDenominator), quality (0..1), bitrate,
-- keyframeInterval, audio = { rate, channels, quality } or nil, library (binding/library.lua
-- `locate`).
function Encoder.open(path, settings)
    local lib, message = Libav.load(settings.library)
    if not lib then
        return nil, message
    end
    -- A library built for playback only (an older ffmpeg_merged.dll) exports no encoder.
    if
        not pcall(function()
            return lib.format.avformat_alloc_output_context2 and lib.codec.avcodec_send_frame
        end)
    then
        return nil,
            "This FFmpeg library has no encoders (rebuild it with the plugin's build/build.sh)"
    end
    local extension = (path:match('%.([%w]+)$') or ''):lower()
    local codecs = CODECS[extension]
    if not codecs then
        return nil,
            'FFmpeg recording writes ' .. '.webm, .mp4, .mkv and .mov' .. ', not .' .. extension
    end
    if settings.audio and not lib.frameAudio then
        return nil, 'This FFmpeg is newer than the plugin knows: record without sound'
    end
    local s = setmetatable({}, { __index = settings })
    -- 4:2:0 pictures have even sizes: an odd last row or column is cut.
    s.width, s.height = settings.width - settings.width % 2, settings.height - settings.height % 2
    s.fpsNum, s.fpsDen = settings.fpsNumerator, settings.fpsDenominator
    local holder = ffi.new('AVFormatContext*[1]')
    if lib.format.avformat_alloc_output_context2(holder, nil, nil, path) < 0 then
        return nil, 'FFmpeg has no muxer for ' .. path
    end
    local self = setmetatable({
        lib = lib,
        path = path,
        format = holder[0],
        packet = lib.codec.av_packet_alloc(),
        frames = 0,
        sourceWidth = settings.width,
        sourceHeight = settings.height,
    }, Encoder)
    local video, videoName = openVideo(lib, codecs.video, s)
    if not video then
        self:release()
        return nil,
            'No video encoder for .' .. extension .. ' in this FFmpeg (tried ' .. table.concat(
                codecs.video,
                ', '
            ) .. ')'
    end
    self.picture = {
        context = video,
        stream = addStream(lib, self.format, video),
        base = ffi.new('AVRational', s.fpsDen, s.fpsNum),
        name = videoName,
    }
    if settings.audio then
        local audio, audioName, sampleFormat, frameSize, layout =
            openAudio(lib, codecs.audio, settings.audio)
        if not audio then
            self:release()
            return nil,
                'No sound encoder for .' .. extension .. ' in this FFmpeg (tried ' .. table.concat(
                    codecs.audio,
                    ', '
                ) .. ')'
        end
        self.sound = {
            context = audio,
            stream = addStream(lib, self.format, audio),
            base = ffi.new('AVRational', 1, settings.audio.rate),
            name = audioName,
            channels = settings.audio.channels,
            frameSize = frameSize,
            pts = 0,
            pending = 0,
            buffer = ffi.new('int16_t[?]', frameSize * settings.audio.channels * 4),
            capacity = frameSize * 4,
        }
        self:startAudio(sampleFormat, layout, settings.audio.rate)
    end
    for _, track in ipairs({ self.picture, self.sound }) do
        track.stream.time_base = track.base
    end
    self:startVideo(s.width, s.height)
    local pb = ffi.cast(
        'void**',
        ffi.cast('uint8_t*', self.format) + ffi.offsetof('AVFormatContextOld', 'pb')
    )
    local code = lib.format.avio_open(pb, path, Libav.AVIO_WRITE)
    if code < 0 then
        self:release()
        return nil, ('Cannot create %s: %s'):format(path, Libav.describe(code))
    end
    self.pb = pb
    code = lib.format.avformat_write_header(self.format, nil)
    if code < 0 then
        self:release()
        return nil, ('Cannot start %s: %s'):format(path, Libav.describe(code))
    end
    self.started = true
    return self
end

function Encoder:startVideo(width, height)
    local lib = self.lib
    local frame = lib.util.av_frame_alloc()
    local fields = ffi.cast(lib.frameType, frame)
    fields.width, fields.height, fields.format = width, height, Libav.PIX_FMT_YUV420P
    lib.util.av_frame_get_buffer(frame, 0)
    self.picture.frame, self.picture.fields = frame, fields
    self.scaler = lib.scale.sws_getContext(
        self.sourceWidth,
        self.sourceHeight,
        Libav.PIX_FMT_RGBA,
        width,
        height,
        Libav.PIX_FMT_YUV420P,
        2,
        nil,
        nil,
        nil
    ) -- SWS_BILINEAR
    self.source, self.stride = ffi.new('const uint8_t*[1]'), ffi.new('int[1]')
end

-- The sound frame: its channel layout and rate sit past the declared head of AVFrame, written at
-- the offsets binding/libav.lua knows for this FFmpeg.
function Encoder:startAudio(sampleFormat, layout, rate)
    local lib, audio = self.lib, self.sound
    local frame = lib.util.av_frame_alloc()
    local fields = ffi.cast(lib.frameType, frame)
    fields.nb_samples, fields.format = audio.frameSize, sampleFormat
    local base = ffi.cast('uint8_t*', frame)
    ffi.cast('int*', base + lib.frameAudio.sampleRate)[0] = rate
    lib.util.av_channel_layout_copy(
        ffi.cast('AVChannelLayout*', base + lib.frameAudio.layout),
        layout
    )
    lib.util.av_frame_get_buffer(frame, 0)
    audio.frame, audio.fields = frame, fields
    local holder = ffi.new('SwrContext*[1]')
    lib.resample.swr_alloc_set_opts2(
        holder,
        layout,
        sampleFormat,
        rate,
        layout,
        Libav.SAMPLE_FMT_S16,
        rate,
        0,
        nil
    )
    lib.resample.swr_init(holder[0])
    audio.resampler, audio.input = holder[0], ffi.new('const uint8_t*[1]')
end

-- Moves the packets `track`'s encoder has ready into the file.
function Encoder:drain(track)
    local lib, packet = self.lib, self.packet
    while lib.codec.avcodec_receive_packet(track.context, packet) >= 0 do
        packet.stream_index = track.stream.index
        -- A picture lasts one frame; MP4 cuts the last one off its edit list without a duration.
        if packet.duration == 0 and track == self.picture then
            packet.duration = 1
        end
        lib.codec.av_packet_rescale_ts(packet, track.base, track.stream.time_base)
        if lib.format.av_interleaved_write_frame(self.format, packet) < 0 then
            self.failed = true
        end
    end
end

function Encoder:send(track, frame)
    if self.lib.codec.avcodec_send_frame(track.context, frame) < 0 then
        self.failed = true
    end
    self:drain(track)
end

function Encoder:frame(rgba, stride, flip)
    local lib, video = self.lib, self.picture
    lib.util.av_frame_make_writable(video.frame)
    if flip then
        self.source[0], self.stride[0] = rgba + (self.sourceHeight - 1) * stride, -stride
    else
        self.source[0], self.stride[0] = rgba, stride
    end
    lib.scale.sws_scale(
        self.scaler,
        self.source,
        self.stride,
        0,
        self.sourceHeight,
        video.fields.data,
        video.fields.linesize
    )
    video.fields.pts = self.frames
    self.frames = self.frames + 1
    self:send(video, video.frame)
end

-- Encodes the pending sound a frame at a time; `last` pads the rest with silence.
function Encoder:encodeAudio(last)
    local lib, audio = self.lib, self.sound
    local size, channels = audio.frameSize, audio.channels
    while audio.pending >= size or (last and audio.pending > 0) do
        if audio.pending < size then
            ffi.fill(audio.buffer + audio.pending * channels, (size - audio.pending) * channels * 2)
            audio.pending = size
        end
        lib.util.av_frame_make_writable(audio.frame)
        audio.input[0] = ffi.cast('const uint8_t*', audio.buffer)
        lib.resample.swr_convert(
            audio.resampler,
            audio.fields.extended_data,
            size,
            audio.input,
            size
        )
        audio.fields.pts = audio.pts
        audio.pts = audio.pts + size
        self:send(audio, audio.frame)
        audio.pending = audio.pending - size
        ffi.C.memmove(audio.buffer, audio.buffer + size * channels, audio.pending * channels * 2)
    end
end

function Encoder:audio(pcm, frames)
    local audio = self.sound
    if not audio then
        return
    end
    local channels, offset = audio.channels, 0
    while offset < frames do
        local take = math.min(frames - offset, audio.capacity - audio.pending)
        ffi.copy(
            audio.buffer + audio.pending * channels,
            pcm + offset * channels,
            take * channels * 2
        )
        audio.pending, offset = audio.pending + take, offset + take
        self:encodeAudio(false)
    end
end

-- Frees everything; the file is left as it is.
function Encoder:release()
    local lib = self.lib
    for _, track in ipairs({ self.picture or false, self.sound or false }) do
        if track then
            freeContext(lib, track.context)
            if track.frame then
                lib.util.av_frame_free(ffi.new('void*[1]', track.frame))
            end
        end
    end
    if self.sound and self.sound.resampler then
        lib.resample.swr_free(ffi.new('SwrContext*[1]', self.sound.resampler))
    end
    if self.scaler then
        lib.scale.sws_freeContext(self.scaler)
    end
    if self.pb then
        lib.format.avio_closep(self.pb)
    end
    lib.codec.av_packet_free(ffi.new('AVPacket*[1]', self.packet))
    lib.format.avformat_free_context(self.format)
    self.picture, self.sound, self.scaler, self.pb = nil, nil, nil, nil
end

-- Flushes both encoders, finishes the file and closes it.
function Encoder:close()
    if not self.format then
        return true
    end
    if self.sound then
        self:encodeAudio(true)
        self:send(self.sound, nil)
    end
    self:send(self.picture, nil)
    if self.started and self.lib.format.av_write_trailer(self.format) < 0 then
        self.failed = true
    end
    self:release()
    self.format = nil
    if self.failed then
        return nil, 'FFmpeg could not write the video: ' .. self.path
    end
    return true
end

return Encoder
