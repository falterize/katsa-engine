-- Recording what the game plays: the driver renders the mix a second time into memory, at the
-- pace the caller asks for (a video recording asks for one frame's worth of game time per frame,
-- so picture and sound stay together however slow the frames are). Sounds keep playing on the
-- sound card as usual.
--
--   local capture, reason = katsa.audio.startCapture({ rate = 48000, channels = 2, volume = 1 })
--   local samples = capture:read(frames)   -- int16 interleaved, valid until the next read
--   capture:setVolume(0.5)
--   capture:stop()
--
-- One capture at a time. Without an audio device (servers, KATSA_AUDIO=null) or without
-- OpenAL Soft's loopback extension it returns nil and the reason.
local ffi = require('ffi')
local State = require('source.katsa.audio.state')

local Audio = State.Audio

local Capture = {}
Capture.__index = Capture

local active

-- Starts recording the mix the game plays. options: rate (48000), channels (2, or 1), volume (1).
-- Returns the capture, or nil and the reason (no audio device, no loopback support).
function Audio.startCapture(options)
    options = options or {}
    assert(not active, 'An audio capture is already running')
    local rate, channels = options.rate or 48000, options.channels or 2
    if not (channels == 1 or channels == 2) then
        error('A capture has 1 or 2 channels, got ' .. tostring(channels))
    end
    if not (rate % 1 == 0 and rate >= 8000 and rate <= 192000) then
        error('A capture rate is a whole number from 8000 to 192000 Hz, got ' .. tostring(rate))
    end
    State.ensureDriver()
    local ok, reason = State.driver.openCapture(rate, channels, options.volume or 1)
    if not ok then
        return nil, reason
    end
    active = setmetatable({
        rate = rate,
        channels = channels,
        capacity = 0,
    }, Capture)
    return active
end

-- Renders the next `frames` frames of the mix; returns the int16 samples (interleaved, valid
-- until the next read).
function Capture:read(frames)
    assert(active == self, 'This audio capture was stopped')
    if frames > self.capacity then
        self.capacity = frames
        self.buffer = ffi.new('int16_t[?]', frames * self.channels)
    end
    if frames > 0 then
        State.driver.renderCapture(self.buffer, frames)
    end
    return self.buffer
end

-- Scales the recorded mix (the sound card keeps its own volume).
function Capture:setVolume(volume)
    State.driver.setCaptureVolume(volume)
end

function Capture:stop()
    if active == self then
        State.driver.closeCapture()
        active = nil
    end
end

return Audio
