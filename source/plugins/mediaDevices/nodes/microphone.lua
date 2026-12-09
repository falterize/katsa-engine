-- Microphone node: one microphone as a node with a device dropdown, gain and a level meter. The
-- scene needs `plugins = { mediaDevices = true }`.
--
--   local mic = world:create('Microphone', { device = 'Default', sampleRate = 12000, active = true })
--   local pcm, count = mic:read()          -- everything recorded since the last read (int16)
--   mic.level                              -- loudness 0..1
--   mic.status                             -- 'ready', 'stopped' or the reason it cannot record
--
-- While `active` the node records every frame (so the level moves) and keeps the samples until
-- read() takes them. Changing `device` or `sampleRate` reopens the microphone.
local ffi = require('ffi')
local Plugins = require('source.engine.plugins')

local MAX_QUEUED = 4 -- seconds of samples kept for read()

local computed = {
    level = {
        get = function(self)
            return rawget(self, '_level') or 0
        end,
    },
    status = {
        get = function(self)
            return rawget(self, '_status') or 'stopped'
        end,
    },
}

local Definition = {
    base = 'Node',
    computed = computed,
    properties = {
        device = {
            default = 'Default',
            options = function()
                return Plugins.require('mediaDevices').getMicrophoneNames()
            end,
            hint = 'Microphone to record from. Default is the one the system uses.',
        },
        sampleRate = {
            default = 12000,
            min = 8000,
            max = 48000,
            hint = 'Samples per second (mono, 16 bit). 12000 is enough for speech.',
        },
        gain = { default = 1, min = 0, max = 8, hint = 'Volume applied to what read() returns.' },
        active = { default = false, hint = 'Record while this is on.' },
        level = {
            readOnly = true,
            get = computed.level.get,
            hint = 'Loudness of the last frame, 0 to 1.',
        },
        status = {
            readOnly = true,
            get = computed.status.get,
            hint = 'ready, stopped, or why the microphone cannot be used.',
        },
    },
}

function Definition.initialize(self)
    self._queue, self._queued = {}, 0
    self:onDestroy(function()
        if self._mic then
            self._mic:close()
            self._mic = nil
        end
    end)
end

function Definition:getMicrophone()
    return self._mic
end

local function open(self)
    local Devices = Plugins.require('mediaDevices')
    self._mic, self._status = Devices.openMicrophone({
        device = self.device,
        sampleRate = self.sampleRate,
        gain = self.gain,
    })
    self._openedDevice, self._openedRate = self.device, self.sampleRate
    self._status = self._mic and 'ready' or self._status
end

local function close(self)
    if self._mic then
        self._mic:close()
        self._mic = nil
    end
    self._queue, self._queued, self._level = {}, 0, 0
end

-- Takes the samples recorded since the last read: int16 cdata and the count, or nil.
function Definition:read()
    local queue = self._queue
    if self._queued == 0 then
        return nil
    end
    local merged = ffi.new('int16_t[?]', self._queued)
    local at = 0
    for _, chunk in ipairs(queue) do
        ffi.copy(merged + at, chunk.pcm, chunk.count * 2)
        at = at + chunk.count
    end
    local count = self._queued
    self._queue, self._queued = {}, 0
    return merged, count
end

function Definition:update(dt)
    local Devices = Plugins.require('mediaDevices')
    Devices.update(dt)
    if not self.active then
        if self._mic then
            close(self)
        end
        self._status = 'stopped'
        return
    end
    if self._mic and (self._openedDevice ~= self.device or self._openedRate ~= self.sampleRate) then
        close(self)
    end
    if not self._mic then
        -- A failed open is retried every couple of seconds (a microphone may be plugged in).
        self._retry = (self._retry or 0) - dt
        if self._retry > 0 then
            return
        end
        open(self)
        if not self._mic then
            self._retry = 2
            return
        end
    end
    local mic = self._mic
    mic:setGain(self.gain)
    mic:start()
    local pcm, count = mic:read()
    if pcm then
        local queue = self._queue
        queue[#queue + 1] = { pcm = pcm, count = count }
        self._queued = self._queued + count
        while self._queued > MAX_QUEUED * self.sampleRate and #queue > 1 do
            self._queued = self._queued - table.remove(queue, 1).count
        end
    end
    self._level = mic:getLevel(katsa.timer.getTime())
    self._status = 'ready'
end

return Definition
