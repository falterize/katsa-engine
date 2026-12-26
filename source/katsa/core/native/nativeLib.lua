-- LuaJIT binding to katsa_native (filesystem, image codecs, sound decoding, fonts).
local ffi = require('ffi')
local Native = require('source.katsa.core.native.native')

ffi.cdef([[
int katsa_version(void);
void katsa_free(void* pointer);
int katsa_fs_stat(const char* path, int64_t* size, int64_t* modified);
int katsa_fs_mkdir(const char* path);
int katsa_fs_remove(const char* path);
int64_t katsa_fs_list(const char* path, char* buffer, int64_t capacity);
uint8_t* katsa_fs_read(const char* path, int64_t* size);
int64_t katsa_fs_read_range(const char* path, int64_t offset, uint8_t* buffer, int64_t length);
int katsa_fs_write(const char* path, const uint8_t* data, int64_t size, int append);
int katsa_exe_path(char* buffer, int capacity);
uint8_t* katsa_image_decode(const uint8_t* data, int size, int* width, int* height);
const char* katsa_image_error(void);
uint8_t* katsa_image_encode_png(const uint8_t* rgba, int width, int height, int* size);
void* katsa_font_load(const uint8_t* data, int size);
void katsa_font_free(void* font);
float katsa_font_scale(void* font, float em_pixels);
void katsa_font_vmetrics(void* font, int* ascent, int* descent, int* line_gap);
int katsa_font_glyph_index(void* font, int codepoint);
void katsa_font_hmetrics(void* font, int codepoint, int* advance, int* lsb);
int katsa_font_kern(void* font, int cp1, int cp2);
uint8_t* katsa_font_bitmap(void* font, int codepoint, float scale, int* w, int* h, int* xoff, int* yoff);
typedef struct KatsaAudio KatsaAudio;
KatsaAudio* katsa_audio_open(const uint8_t* data, int size, int* format, int* channels, int* rate,
    int64_t* frames);
int katsa_audio_read(KatsaAudio* audio, int16_t* out, int count);
int katsa_audio_seek(KatsaAudio* audio, int64_t frame);
void katsa_audio_close(KatsaAudio* audio);
]])

local Lib = {}

-- The katsa_version() this binding needs (native/source/native/core.c). An older library lacks
-- functions declared above and would fail later, at the first call, with an unclear message.
Lib.VERSION = 3

-- Returns nil when `library` (loaded from `path`) is new enough, or the reason it is not.
function Lib.outdated(library, path)
    local version = library.katsa_version()
    if version >= Lib.VERSION then
        return nil
    end
    return (
        'The native library %s is version %d, older than this engine needs (%d). Rebuild it '
        .. 'with `python tools/native/build.py <target>`, or take the katsa-native-<target> '
        .. 'artifact of the native workflow for this commit.'
    ):format(tostring(path), version, Lib.VERSION)
end

local library, failure
function Lib.get()
    if library == nil then
        library, failure = Native.load('Katsa')
        local outdated = library and Lib.outdated(library, Native.paths.Katsa)
        if outdated then
            library, failure = nil, outdated
        end
        library = library or false
    end
    return library or nil, failure
end

local function lib()
    return assert(Lib.get())
end

function Lib.available()
    return Lib.get() ~= nil
end

local size64, modified64 = ffi.new('int64_t[1]'), ffi.new('int64_t[1]')

-- Returns 'file', 'directory' or nil, plus size and modification time.
function Lib.stat(path)
    local kind = lib().katsa_fs_stat(path, size64, modified64)
    if kind == 0 then
        return nil
    end
    return kind == 2 and 'directory' or 'file', tonumber(size64[0]), tonumber(modified64[0])
end

function Lib.mkdir(path)
    return lib().katsa_fs_mkdir(path) == 0
end

function Lib.remove(path)
    return lib().katsa_fs_remove(path) == 0
end

function Lib.list(path)
    local capacity = 4096
    while true do
        local buffer = ffi.new('char[?]', capacity)
        local needed = tonumber(lib().katsa_fs_list(path, buffer, capacity))
        if needed < 0 then
            return nil
        end
        if needed <= capacity then
            local names, start = {}, 0
            while start < needed do
                local name = ffi.string(buffer + start)
                names[#names + 1] = name
                start = start + #name + 1
            end
            return names
        end
        capacity = needed + 16
    end
end

function Lib.read(path)
    local pointer = lib().katsa_fs_read(path, size64)
    if pointer == nil then
        return nil
    end
    local text = ffi.string(pointer, tonumber(size64[0]))
    lib().katsa_free(pointer)
    return text
end

function Lib.readRange(path, offset, length)
    local buffer = ffi.new('uint8_t[?]', math.max(length, 1))
    local got = tonumber(lib().katsa_fs_read_range(path, offset, buffer, length))
    if got < 0 then
        return nil
    end
    return ffi.string(buffer, got)
end

function Lib.write(path, data, append)
    return lib().katsa_fs_write(path, data, #data, append and 1 or 0) == 0
end

function Lib.exePath()
    local buffer = ffi.new('char[4096]')
    local length = lib().katsa_exe_path(buffer, 4096)
    return length > 0 and ffi.string(buffer, length) or nil
end

-- Decodes an encoded image to RGBA8 and returns a managed buffer, width, height.
function Lib.decodeImage(data)
    local width, height = ffi.new('int[1]'), ffi.new('int[1]')
    local pointer = lib().katsa_image_decode(data, #data, width, height)
    if pointer == nil then
        return nil, ffi.string(lib().katsa_image_error())
    end
    local bytes = width[0] * height[0] * 4
    local buffer = ffi.new('uint8_t[?]', bytes)
    ffi.copy(buffer, pointer, bytes)
    lib().katsa_free(pointer)
    return buffer, width[0], height[0]
end

function Lib.encodePng(buffer, width, height)
    local size = ffi.new('int[1]')
    local pointer = lib().katsa_image_encode_png(buffer, width, height, size)
    if pointer == nil then
        return nil
    end
    local text = ffi.string(pointer, size[0])
    lib().katsa_free(pointer)
    return text
end

-- Sound decoding (Ogg Vorbis, MP3, FLAC, WAV) ---------------------------------------------------

local AUDIO_FORMATS = { 'Ogg Vorbis', 'MP3', 'FLAC', 'WAV' }
local audioInts = ffi.new('int[3]')
local audioFrames = ffi.new('int64_t[1]')

-- Opens a pull decoder over `data` (a string the caller keeps alive while the decoder lives).
-- Returns the handle (closed on garbage collection), channels (1 or 2), sample rate and length in
-- frames (-1 when unknown); or nil plus a message.
function Lib.audioOpen(data)
    local handle =
        lib().katsa_audio_open(data, #data, audioInts, audioInts + 1, audioInts + 2, audioFrames)
    if handle == nil then
        local format = AUDIO_FORMATS[audioInts[0]]
        return nil,
            format and ('Invalid ' .. format .. ' data')
                or 'Could not decode sound data: only Ogg Vorbis, MP3, FLAC and WAV are supported'
    end
    return ffi.gc(handle, lib().katsa_audio_close),
        audioInts[1],
        audioInts[2],
        tonumber(audioFrames[0])
end

-- Decodes up to `count` frames into the int16 buffer `out`; returns the frames written (0 at
-- the end).
function Lib.audioRead(handle, out, count)
    return lib().katsa_audio_read(handle, out, count)
end

-- Moves the decoder to `frame`; returns true on success.
function Lib.audioSeek(handle, frame)
    return lib().katsa_audio_seek(handle, frame) ~= 0
end

-- Frees the decoder now instead of on garbage collection.
function Lib.audioClose(handle)
    ffi.gc(handle, nil)
    lib().katsa_audio_close(handle)
end

-- Fonts -----------------------------------------------------------------------------------------

-- Returns a handle (freed on garbage collection) or nil, message.
function Lib.fontLoad(data)
    local handle = lib().katsa_font_load(data, #data)
    if handle == nil then
        return nil, 'Could not parse font data (only TrueType outlines are supported)'
    end
    return ffi.gc(handle, lib().katsa_font_free)
end

local ints = ffi.new('int[6]')

function Lib.fontScale(font, em)
    return lib().katsa_font_scale(font, em)
end

function Lib.fontVMetrics(font)
    lib().katsa_font_vmetrics(font, ints, ints + 1, ints + 2)
    return ints[0], ints[1], ints[2]
end

function Lib.fontHasGlyph(font, codepoint)
    return lib().katsa_font_glyph_index(font, codepoint) ~= 0
end

function Lib.fontHMetrics(font, codepoint)
    lib().katsa_font_hmetrics(font, codepoint, ints, ints + 1)
    return ints[0], ints[1]
end

function Lib.fontKern(font, a, b)
    return lib().katsa_font_kern(font, a, b)
end
-- Returns an 8-bit coverage buffer (copied, owned by Lua), width, height, xoffset, yoffset; or nil
-- for blank glyphs.
function Lib.fontBitmap(font, codepoint, scale)
    local pointer =
        lib().katsa_font_bitmap(font, codepoint, scale, ints, ints + 1, ints + 2, ints + 3)
    if pointer == nil then
        return nil
    end
    local w, h = ints[0], ints[1]
    local copy = ffi.new('uint8_t[?]', w * h)
    ffi.copy(copy, pointer, w * h)
    lib().katsa_free(pointer)
    return copy, w, h, ints[2], ints[3]
end

return Lib
