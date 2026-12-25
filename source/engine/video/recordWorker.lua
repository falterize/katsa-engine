-- Encoder thread script (run by katsa.thread through source/engine/video/recorder.lua). It owns
-- the encoder and empties a ring of RGBA frames in shared memory that the recorder fills; sound
-- arrives as messages. Shared layout (int32 `control`): [0] frames written, [1] frames encoded,
-- [2] failure flag (the encoder did not open: frames are then dropped, so the game never waits).
local ffi = require('ffi')
local Encoder = require('source.engine.video.encoder')
local SharedArray = require('source.katsa.thread.sharedArray')

Actor.manual = true

local encoder, control, frames
local slots, frameBytes, stride = 0, 0, 0

-- Encodes (or, after a failed open, drops) the next frame of the ring; false when it is empty.
local function encodeNext()
    local done = control:load(1)
    if done == control:load(0) then
        return false
    end
    if encoder then
        encoder:frame(frames.data + (done % slots) * frameBytes, stride, false)
    end
    control:store(1, done + 1)
    return true
end

Actor.on('open', function(data)
    slots, frameBytes, stride = data.slots, data.frameBytes, data.settings.width * 4
    control = SharedArray.attach(data.control, 'int32_t', 4)
    frames = SharedArray.attach(data.frames, 'uint8_t', slots * frameBytes)
    local opened, message = Encoder.open(data.path, data.settings, data.plan)
    if not opened then
        control:store(2, 1)
        return { error = message }
    end
    encoder = opened
    return true
end)

Actor.on('audio', function(data)
    if encoder then
        encoder:audio(ffi.cast('const int16_t*', ffi.cast('const char*', data.pcm)), data.frames)
    end
end)

-- Sent after the last frame: encodes what is left and closes the file.
Actor.on('finish', function()
    while encodeNext() do
    end
    if not encoder then
        return { error = 'The recording never started' }
    end
    local ok, message = encoder:close()
    encoder = nil
    return ok and true or { error = message }
end)

while not Actor.stopped() do
    Actor.poll(0)
    if not (control and encodeNext()) then
        Actor.sleep(1)
    end
end
if encoder then
    encoder:close()
end
