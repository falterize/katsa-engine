-- An open microphone: start/stop, samples with gain applied, a loudness meter, and switching to
-- another device while it runs.
local Microphone = {}
Microphone.__index = Microphone

local METER_DECAY = 0.35 -- seconds for the meter to fall from full scale to zero

-- `source` is what Devices.openMicrophone resolved: { backend, id, capture }.
function Microphone.new(devices, source, options)
    return setmetatable({
        devices = devices,
        source = source,
        sampleRate = options.sampleRate,
        gain = options.gain or 1,
        level = 0,
        levelTime = nil,
    }, Microphone)
end

function Microphone:getDevice()
    return self.source.id
end

function Microphone:getSampleRate()
    return self.sampleRate
end

function Microphone:isOpen()
    return self.source.capture ~= nil
end

function Microphone:isRunning()
    return self.source.capture ~= nil and self.source.capture.running == true
end

function Microphone:start()
    if self.source.capture then
        self.source.capture:start()
    end
end

function Microphone:stop()
    if self.source.capture then
        self.source.capture:stop()
    end
end

-- Multiplies what read() returns (1 = unchanged, 0 = silence, above 1 amplifies and clips).
function Microphone:setGain(gain)
    assert(type(gain) == 'number' and gain >= 0, 'Microphone gain must be a number of 0 or more')
    self.gain = gain
end

function Microphone:getGain()
    return self.gain
end

-- Loudness of the last read as 0..1 (RMS, lifted so quiet speech shows), falling back to 0 when
-- nothing is read; `now` is any steadily increasing clock in seconds.
function Microphone:getLevel(now)
    if now and self.levelTime then
        return self.level * math.max(0, 1 - (now - self.levelTime) / METER_DECAY)
    end
    return self.level
end

local function measure(pcm, count)
    local sum = 0
    for index = 0, count - 1 do
        local sample = pcm[index] / 32768
        sum = sum + sample * sample
    end
    return math.min(1, math.sqrt(sum / math.max(1, count)) * 4)
end

-- Takes everything recorded since the last read: int16 cdata and the sample count (nil when
-- empty). Updates the level.
function Microphone:read()
    local capture = self.source.capture
    if not capture then
        return nil
    end
    local pcm, count = capture:read()
    if not pcm then
        return nil
    end
    local gain = self.gain
    if gain ~= 1 then
        for index = 0, count - 1 do
            local value = pcm[index] * gain
            pcm[index] = value > 32767 and 32767 or (value < -32768 and -32768 or value)
        end
    end
    self.level = measure(pcm, count)
    self.levelTime = katsa.timer.getTime()
    return pcm, count
end

-- Moves the microphone to another device (name from Devices.getMicrophones(); nil or 'Default'
-- for the system default). Keeps the running state. Returns true, or false and a reason; on a
-- failure the old device stays.
function Microphone:setDevice(name)
    local source, reason = self.devices.resolveMicrophone(name, self.sampleRate)
    if not source then
        return false, reason
    end
    local running = self:isRunning()
    self:close()
    self.source = source
    if running then
        self:start()
    end
    return true
end

function Microphone:close()
    local capture = self.source.capture
    if capture then
        capture:close()
        self.source.capture = nil
    end
end

return Microphone
