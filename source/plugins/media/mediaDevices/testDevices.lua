-- Devices that need no hardware: a microphone that records a 440 Hz tone (or silence) and a
-- camera that shows a moving test pattern. They make the plugin usable and testable on servers,
-- CI and machines without a microphone or webcam (Devices.enableTestDevices).
local ffi = require('ffi')

local Test = {}

local TONE, SILENCE = 'Test tone (440 Hz)', 'Test silence'
local PATTERN = 'Test pattern'

local Tone = {}
Tone.__index = Tone

-- Samples are produced from the time that passed since the last read; `feed(seconds)` adds time
-- by hand, which keeps tests independent of the clock.
function Tone:start()
    self.running = true
    self.last = katsa.timer.getTime()
end

function Tone:stop()
    self.running = false
end

function Tone:feed(seconds)
    self.owed = self.owed + seconds
end

function Tone:read()
    if self.running then
        local now = katsa.timer.getTime()
        self.owed = self.owed + (now - self.last)
        self.last = now
    end
    local count = math.floor(self.owed * self.rate)
    if count <= 0 then
        return nil
    end
    self.owed = self.owed - count / self.rate
    local pcm = ffi.new('int16_t[?]', count)
    if self.amplitude > 0 then
        for index = 0, count - 1 do
            local phase = (self.position + index) / self.rate
            pcm[index] = math.sin(phase * 2 * math.pi * 440) * self.amplitude
        end
    end
    self.position = self.position + count
    return pcm, count
end

function Tone:close()
    self.running = false
end

Test.microphone = {
    name = 'Test',
    list = function()
        return { TONE, SILENCE }, TONE
    end,
    open = function(name, rate)
        return setmetatable({
            rate = rate,
            amplitude = name == SILENCE and 0 or 12000,
            running = false,
            owed = 0,
            position = 0,
            last = katsa.timer.getTime(),
        }, Tone)
    end,
}

local Pattern = {}
Pattern.__index = Pattern

function Pattern:start()
    self.running = true
end

function Pattern:stop()
    self.running = false
end

function Pattern:size()
    return self.width, self.height
end

function Pattern:feed(frames)
    self.owed = self.owed + frames
end

-- Fills `data` (RGBA ImageData of the camera's size) with the next frame when one is due.
function Pattern:grab(data)
    if self.running then
        local now = katsa.timer.getTime()
        self.owed = self.owed + (now - self.last) * self.fps
        self.last = now
    end
    if self.owed < 1 then
        return false
    end
    self.owed = self.owed - math.floor(self.owed)
    self.frame = self.frame + 1
    local pixels, width, height = data:getPointer(), self.width, self.height
    for y = 0, height - 1 do
        for x = 0, width - 1 do
            local at = (y * width + x) * 4
            pixels[at] = (x * 255 / width + self.frame * 4) % 256
            pixels[at + 1] = y * 255 / height
            pixels[at + 2] = self.frame * 8 % 256
            pixels[at + 3] = 255
        end
    end
    return true
end

function Pattern:close()
    self.running = false
end

Test.webcam = {
    name = 'Test',
    list = function()
        return { { id = PATTERN, name = PATTERN } }
    end,
    open = function(_, width, height, fps)
        return setmetatable({
            width = width,
            height = height,
            fps = fps,
            frame = 0,
            owed = 1,
            running = false,
            last = katsa.timer.getTime(),
        }, Pattern)
    end,
}

return Test
