-- OpenAL declarations and constants for the driver (openal/init.lua). One place for the C
-- functions every part of the driver calls; extension functions (EFX, loopback) come from
-- `proc`, which casts what alGetProcAddress / alcGetProcAddress return.
local ffi = require('ffi')

ffi.cdef([[
typedef struct ALCdevice ALCdevice;
typedef struct ALCcontext ALCcontext;
ALCdevice* alcOpenDevice(const char* name);
int alcCloseDevice(ALCdevice* device);
ALCcontext* alcCreateContext(ALCdevice* device, const int* attributes);
int alcMakeContextCurrent(ALCcontext* context);
void alcDestroyContext(ALCcontext* context);
int alcIsExtensionPresent(ALCdevice* device, const char* name);
void alcGetIntegerv(ALCdevice* device, int parameter, int size, int* values);
void* alcGetProcAddress(ALCdevice* device, const char* name);
void alGenSources(int count, unsigned int* sources);
void alDeleteSources(int count, const unsigned int* sources);
void alGenBuffers(int count, unsigned int* buffers);
void alDeleteBuffers(int count, const unsigned int* buffers);
void alBufferData(unsigned int buffer, int format, const void* data, int size, int frequency);
void alSourcei(unsigned int source, int parameter, int value);
void alSourcef(unsigned int source, int parameter, float value);
void alSource3f(unsigned int source, int parameter, float x, float y, float z);
void alSource3i(unsigned int source, int parameter, int a, int b, int c);
void alGetSourcei(unsigned int source, int parameter, int* value);
void alGetSourcef(unsigned int source, int parameter, float* value);
void alSourcePlay(unsigned int source);
void alSourcePause(unsigned int source);
void alSourceStop(unsigned int source);
void alSourceQueueBuffers(unsigned int source, int count, const unsigned int* buffers);
void alSourceUnqueueBuffers(unsigned int source, int count, unsigned int* buffers);
void alListenerf(int parameter, float value);
void alListener3f(int parameter, float x, float y, float z);
void alListenerfv(int parameter, const float* values);
void alDistanceModel(int model);
void alDopplerFactor(float value);
int alGetError(void);
void* alGetProcAddress(const char* name);
typedef void (*KGenObjects)(int, unsigned int*);
typedef void (*KDeleteObjects)(int, const unsigned int*);
typedef void (*KSetInt)(unsigned int, int, int);
typedef void (*KSetFloat)(unsigned int, int, float);
typedef ALCdevice* (*KLoopbackOpen)(const char*);
typedef int (*KRenderFormatSupported)(ALCdevice*, int, int, int);
typedef void (*KRenderSamples)(ALCdevice*, void*, int);
]])

local Api = {
    AL = {
        SOURCE_RELATIVE = 0x202,
        CONE_INNER_ANGLE = 0x1001,
        CONE_OUTER_ANGLE = 0x1002,
        PITCH = 0x1003,
        POSITION = 0x1004,
        DIRECTION = 0x1005,
        VELOCITY = 0x1006,
        LOOPING = 0x1007,
        BUFFER = 0x1009,
        GAIN = 0x100A,
        MIN_GAIN = 0x100D,
        MAX_GAIN = 0x100E,
        ORIENTATION = 0x100F,
        SOURCE_STATE = 0x1010,
        PLAYING = 0x1012,
        BUFFERS_QUEUED = 0x1015,
        BUFFERS_PROCESSED = 0x1016,
        REFERENCE_DISTANCE = 0x1020,
        ROLLOFF_FACTOR = 0x1021,
        CONE_OUTER_GAIN = 0x1022,
        MAX_DISTANCE = 0x1023,
        SEC_OFFSET = 0x1024,
        SAMPLE_OFFSET = 0x1025,
        FORMAT_MONO16 = 0x1101,
        FORMAT_STEREO16 = 0x1103,
    },
    -- ALC_SOFT_loopback: a device that renders into memory instead of a sound card.
    LOOPBACK = {
        FREQUENCY = 0x1007,
        FORMAT_CHANNELS = 0x1990,
        FORMAT_TYPE = 0x1991,
        SHORT = 0x1402,
        MONO = 0x1500,
        STEREO = 0x1501,
    },
    DISTANCE_MODELS = {
        none = 0xD000,
        inverse = 0xD001,
        inverseclamped = 0xD002,
        linear = 0xD003,
        linearclamped = 0xD004,
        exponent = 0xD005,
        exponentclamped = 0xD006,
    },
}

-- The OpenAL buffer format of int16 samples with `channels` channels (1 or 2).
function Api.format(channels)
    return channels == 1 and Api.AL.FORMAT_MONO16 or Api.AL.FORMAT_STEREO16
end

-- An extension function cast to `kind`, or nil. With `device` it is an ALC function.
function Api.proc(lib, name, kind, device)
    local pointer = device and lib.alcGetProcAddress(device, name) or lib.alGetProcAddress(name)
    if pointer == nil then
        return nil
    end
    return ffi.cast(kind, pointer)
end

return Api
