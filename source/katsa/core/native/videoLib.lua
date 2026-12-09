-- LuaJIT binding to katsa_video, the built-in Ogg Theora + Vorbis decoder (native/source/video).
-- It is a library of its own, so a build without video leaves it out. Loaded on the decoder thread.
local ffi = require('ffi')
local Native = require('source.katsa.core.native.native')

ffi.cdef([[
typedef struct {
    int width, height;
    double fps, duration;
    int has_audio, sample_rate, channels;
} KatsaOgvInfo;
void* katsa_ogv_open(const char* path, KatsaOgvInfo* info);
void katsa_ogv_close(void* handle);
int katsa_ogv_rewind(void* handle);
int katsa_ogv_next(void* handle, uint8_t* rgba, double* time);
int katsa_ogv_skip_to(void* handle, double target);
int katsa_ogv_audio(void* handle, int16_t* out, int capacity, double* time);
void katsa_ogv_set_sound(void* handle, int enabled);
int katsa_ogv_pump_audio(void* handle, int min_frames);
]])

local Lib = {}

local library, failure

-- The loaded library, or nil plus the reason.
function Lib.get()
    if library == nil then
        library, failure = Native.load('Video')
        library = library or false
    end
    return library or nil, failure
end

return Lib
