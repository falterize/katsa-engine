-- Streaming sources: a Source of kind 'stream' decodes its file while it plays instead of
-- holding every sample. The driver keeps a few short buffers queued per output (`Driver.feed`);
-- `Streaming.update` tops them up once a frame, and a queue that ran dry (a long hitch) starts
-- again when data arrives. Each output decodes on its own, from the same encoded bytes, because a
-- recording output plays at game time and the sound card at wall time.
--
-- The Source keeps its state machine (source.lua); for it the stream looks like a SoundData of
-- the file's length (`Streaming.info`), so durations, `tell` and `seek` read the same fields.
local ffi = require('ffi')
local Sound = require('source.katsa.sound')
local State = require('source.katsa.audio.state')

local Streaming = {}

local CHUNK_SECONDS = 0.25
local AHEAD = 6 -- buffers queued per output: 1.5 s, enough for a slow frame or a short hitch

-- The length and format of a stream, answering like a SoundData.
local Info = {}
Info.__index = Info

function Info:getSampleCount()
    return self._frames
end

function Info:getSampleRate()
    return self._rate
end

function Info:getChannelCount()
    return self._channels
end

function Info:getDuration()
    return self._frames / self._rate
end

-- Opens `file` (path, file data or encoded string) for streaming: the info object plus the first
-- decoder, which the sound card's output then uses. `level` is the error level for a bad file.
function Streaming.open(file, level)
    local stream = Sound.openStream(file, level + 1)
    local frames = stream.frames
    if frames <= 0 then
        -- The file does not say its length (a FLAC without it in STREAMINFO): count once.
        local scratch, got = ffi.new('int16_t[?]', 4096 * stream.channels), 0
        frames = 0
        repeat
            got = stream:read(scratch, 4096)
            frames = frames + got
        until got == 0
        stream:seek(0)
    end
    local info = setmetatable({
        _frames = frames,
        _rate = stream.rate,
        _channels = stream.channels,
        _encoded = stream._data,
    }, Info)
    return info, stream
end

-- The decoder of one output's slot, positioned where the source is now. `generation` changes
-- on every seek, stop and replay, so each output moves its own decoder once.
local function decoder(source, slot)
    local info = source._data
    if not slot.decoder then
        slot.decoder = source._firstStream or Sound.openStream(info._encoded)
        source._firstStream = nil
        slot.buffer = ffi.new('int16_t[?]', math.ceil(info._rate * CHUNK_SECONDS) * info._channels)
    end
    if slot.generation ~= source._generation then
        slot.generation = source._generation
        slot.decoder:seek(math.floor(source:tell() * info._rate))
    end
    return slot.decoder
end

-- The next chunk of `source` for one output (Driver.feed's producer), nil at the end.
local function produce(source, slot)
    local stream = decoder(source, slot)
    local info = source._data
    local count = math.ceil(info._rate * CHUNK_SECONDS)
    local got = stream:read(slot.buffer, count)
    if got == 0 and source._looping then
        stream:seek(0)
        got = stream:read(slot.buffer, count)
    end
    if got == 0 then
        return nil
    end
    return slot.buffer, got, info._channels, info._rate
end

-- Tops up the queues of `source` on every output; `start` starts a voice that is not playing.
function Streaming.feed(source, start)
    State.driver.feed(source, AHEAD, produce, start)
end

-- Drops what is queued and makes every output decode from the source's position again (a seek,
-- a stop, a replay).
function Streaming.restart(source)
    State.driver.clearQueue(source)
    source._generation = (source._generation or 0) + 1
end

-- Feeds every playing streaming source (once a frame, from katsa.audio.update).
function Streaming.update()
    for source in pairs(State.playing) do
        if source._streaming and source._state == 'playing' then
            Streaming.feed(source, true)
        end
    end
end

-- Frees the first decoder of a source that never played.
function Streaming.close(source)
    if source._firstStream then
        source._firstStream:close()
        source._firstStream = nil
    end
end

return Streaming
