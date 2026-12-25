-- Live audio playback: a source fed from a queue of samples (the playing half of voice chat; the
-- microphone is the mediaDevices plugin).
--
--   local speaker = katsa.audio.newQueueSource(12000)
--   speaker:queue(pcm, count)                      -- plays gaplessly after the queued data
--   speaker:setPosition(x, y, z)                   -- 3D, like any Source (distance attenuated)
--   speaker:release()
--
-- Without OpenAL (servers, CI, KATSA_AUDIO=null) the silent driver swallows the data, so game code
-- needs no special cases.
local State = require('source.katsa.audio.state')

local Audio = State.Audio

-- Queue playback --------------------------------------------------------------------------------
local Queue = {}
Queue.__index = Queue

-- `channels` is 1 (default, positional) or 2 (stereo, not positioned).
function Audio.newQueueSource(sampleRate, channels)
    State.ensureDriver()
    -- The Source-style fields below are applied by the driver (State.driver.update), so a queue
    -- source has the same properties, filter and effects as a loaded Source.
    local queue = setmetatable(
        State.newVoiceFields({
            rate = sampleRate or 12000,
            channels = channels == 2 and 2 or 1,
            _refDistance = 4,
            _maxDistance = 80,
        }),
        Queue
    )
    State.driver.createQueue(queue)
    return queue
end

-- Appends int16 samples; starts (or restarts after an underrun) playback.
function Queue:queue(pcm, count)
    -- `running` (set by resume) keeps a manually started source alive: after an underrun OpenAL
    -- leaves it stopped and newly queued buffers stay silent until it is played again.
    State.driver.queue(
        self,
        pcm,
        count,
        self.channels,
        self.rate,
        self.autoplay ~= false or self.running == true
    )
end

-- Seconds of audio that have actually played since the start (or the last clear): the master
-- clock of video playback. Nil without an audio device.
function Queue:getPlayedSeconds()
    local frames = State.driver.played(self)
    return frames and frames / self.rate
end

function Queue:isPlaying()
    return State.driver.isPlaying(self)
end

function Queue:pause()
    self.running = false
    State.driver.pause(self)
end

-- Starts a source that was paused or whose first buffers are queued but not yet playing.
function Queue:resume()
    self.running = true
    State.driver.play(self)
end

-- Stops and drops everything queued (a seek); the played-time counter restarts at zero.
function Queue:clear()
    -- `epoch` counts clears, so a feeder can notice that someone else cleared its queue.
    self.epoch = (self.epoch or 0) + 1
    self.running = false
    State.driver.clearQueue(self)
end

-- Buffers of audio still waiting to play (drives the jitter buffer).
function Queue:getQueued()
    return State.driver.pending(self)
end

local function refresh(self)
    State.driver.update(self)
end

function Queue:setPosition(x, y, z)
    self._position = { x, y, z or 0 }
    refresh(self)
end

function Queue:setVolume(volume)
    self._volume = volume
    refresh(self)
end

function Queue:setPitch(value)
    self._pitch = value
    refresh(self)
end

function Queue:setRelative(value)
    self._relative = not not value
    refresh(self)
end

function Queue:setRolloff(value)
    self._rolloff = value
    refresh(self)
end

function Queue:setAttenuationDistances(reference, maximum)
    self._refDistance, self._maxDistance = reference, maximum
    refresh(self)
end

-- A live queue does not loop: the feeder queues the data again. Asking for a loop is reported once
-- instead of being ignored silently.
local warnedLoop = false

function Queue:setLooping(looping)
    if looping and not warnedLoop then
        warnedLoop = true
        katsa.log.warn('A queue cannot loop: queue the data again from the feeder', 'Audio', false)
    end
end

function Queue:setFilter(settings)
    self._filter = settings
    refresh(self)
    return true
end

function Queue:setEffect(name, filter)
    if filter == false then
        self._effects[name] = nil
    else
        if not State.effects[name] then
            error(('Effect %s has not been defined.'):format(tostring(name)), 2)
        end
        self._effects[name] = filter or true
    end
    refresh(self)
    return true
end

function Queue:getChannelCount()
    return self.channels
end

-- Source-style play: starts (or resumes) the queue, keeping it alive across underruns.
function Queue:play()
    self:resume()
    return true
end

-- Source-style stop: halts playback and keeps nothing queued.
function Queue:stop()
    self:clear()
end

function Queue:release()
    State.driver.destroyVoice(self)
end

Audio.Queue = Queue

return Audio
