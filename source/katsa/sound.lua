-- katsa.sound: SoundData and the pull decoder behind it and behind streaming sources (Ogg Vorbis
-- via stb_vorbis, MP3, FLAC and WAV via dr_libs; native/source/native/audioStream.c).
local ffi = require('ffi')
local nativeLib = require('source.katsa.core.native.nativeLib')

local Sound = {}
local SoundData = {}
SoundData.__index = SoundData

local function make(samples, rate, bits, channels, frames)
    local self = setmetatable({
        _buffer = samples,
        _rate = rate,
        _bits = bits,
        _channels = channels,
        _frames = frames,
    }, SoundData)
    self._size = frames * channels * 2
    return self
end

-- `level` is the error level of a missing file, counted from this function's caller.
local function sourceString(source, level)
    if type(source) == 'string' and #source < 1024 and not source:find('\0', 1, true) then
        local content = require('source.katsa.core.files.filesystem').read(source)
        if not content then
            error('Could not open file ' .. source .. '. Does not exist.', level + 1)
        end
        return content
    end
    -- Long strings and strings with NUL bytes are encoded file contents.
    if type(source) == 'string' then
        return source
    end
    return source:getString()
end

-- Creates sound data: newSoundData(frames [, rate [, bits [, channels]]]) a silent buffer (44100
-- Hz, 16 bit, mono by default), or newSoundData(file) decoded from a sound file.
function Sound.newSoundData(a, b, c, d)
    if type(a) == 'number' then
        local frames, rate, bits, channels = a, b or 44100, c or 16, d or 1
        assert(bits == 8 or bits == 16, 'Invalid bit depth: ' .. tostring(bits))
        assert(channels == 1 or channels == 2, 'Invalid channel count: ' .. tostring(channels))
        assert(frames > 0, 'Invalid sample count')
        return make(ffi.new('int16_t[?]', frames * channels), rate, bits, channels, frames)
    end
    local stream = Sound.openStream(a, 2)
    local channels, rate = stream.channels, stream.rate
    -- The length is known for every supported format; reading in steps also covers a file whose
    -- header claims more frames than it holds.
    local capacity = math.max(stream.frames, 4096)
    local buffer, frames = ffi.new('int16_t[?]', capacity * channels), 0
    while true do
        if frames == capacity then
            capacity = capacity * 2
            local grown = ffi.new('int16_t[?]', capacity * channels)
            ffi.copy(grown, buffer, frames * channels * 2)
            buffer = grown
        end
        local got = stream:read(buffer + frames * channels, capacity - frames)
        if got == 0 then
            break
        end
        frames = frames + got
    end
    stream:close()
    return make(buffer, rate, 16, channels, frames)
end

local Stream = {}
Stream.__index = Stream

-- Opens a sound file (path, file data or encoded string) to decode a piece at a time, for
-- streaming: a stream with `channels` (1 or 2), `rate`, `frames` (the length), `read(int16Buffer,
-- count)` (interleaved frames, 0 at the end), `seek(frame)` and `close()`. `level` is the error
-- level of a missing or unreadable file, as for `error`.
function Sound.openStream(source, level)
    level = (level or 1) + 1
    local data = sourceString(source, level)
    if data:sub(1, 4) == 'OggS' and data:find('OpusHead', 1, true) then
        error('Ogg Opus is not supported: use Ogg Vorbis, MP3, FLAC or WAV', level)
    end
    local handle, channels, rate, frames = nativeLib.audioOpen(data)
    if not handle then
        error(channels, level)
    end
    -- `data` stays referenced: the decoder reads from it.
    return setmetatable(
        { _data = data, _handle = handle, channels = channels, rate = rate, frames = frames },
        Stream
    )
end

function Stream:read(out, count)
    return nativeLib.audioRead(self._handle, out, count)
end

function Stream:seek(frame)
    return nativeLib.audioSeek(self._handle, frame)
end

function Stream:close()
    if self._handle then
        nativeLib.audioClose(self._handle)
        self._handle, self._data = nil, nil
    end
end

function SoundData:getSampleCount()
    return self._frames
end

function SoundData:getSampleRate()
    return self._rate
end

function SoundData:getBitDepth()
    return self._bits
end

function SoundData:getChannelCount()
    return self._channels
end

function SoundData:getDuration()
    return self._frames / self._rate
end

function SoundData:getSize()
    return self._size
end

function SoundData:getPointer()
    return self._buffer
end

function SoundData:getFFIPointer()
    return self._buffer
end

function SoundData:getString()
    return ffi.string(self._buffer, self._size)
end

local function indexOf(self, i, channel)
    if channel then
        return i * self._channels + (channel - 1)
    end
    return i
end

function SoundData:getSample(i, channel)
    local index = indexOf(self, i, channel)
    assert(
        index >= 0 and index < self._frames * self._channels,
        'Attempt to get out-of-range sample!'
    )
    return self._buffer[index] / 32768
end

function SoundData:setSample(i, a, b)
    local channel, value = nil, a
    if b ~= nil then
        channel, value = a, b
    end
    local index = indexOf(self, i, channel)
    assert(
        index >= 0 and index < self._frames * self._channels,
        'Attempt to set out-of-range sample!'
    )
    self._buffer[index] = math.floor(math.max(-1, math.min(1, value)) * 32767 + 0.5)
end

function SoundData:clone()
    local copy = ffi.new('int16_t[?]', math.max(self._frames * self._channels, 1))
    ffi.copy(copy, self._buffer, self._size)
    return make(copy, self._rate, self._bits, self._channels, self._frames)
end

function SoundData:release()
    return true
end

function SoundData:type()
    return 'SoundData'
end

function SoundData:typeOf(name)
    return name == 'SoundData' or name == 'Data' or name == 'Object'
end

return Sound
