local ipairs = require('../../math.array').ipairs
local Node = require('../core.baseNode')
local Routing = require('../../audio.effects.routing')
local Describe = require('../../core.util.describe')
local Properties = require('source.engine.nodes.core.properties')

local Sound = Node.define('Sound', 'Node3D')
Properties.define(Sound, {
    { 'source', type = 'string' },
    { 'playing', type = 'boolean' },
    { 'looped', type = 'boolean' },
    { 'volume', type = 'number', min = 0, max = 1 },
    { 'playbackSpeed', type = 'number', min = 0.01, max = 8 },
    { 'time', type = 'number' },
    { 'duration', type = 'number' },
    { 'spatial', type = 'boolean' },
    { 'stream', type = 'boolean' },
    { 'minDistance', type = 'number', min = 0 },
    { 'maxDistance', type = 'number', min = 0 },
    { 'rolloff', type = 'string', options = { 'Linear', 'LinearSquare', 'Inverse' } },
    { 'stereoWidth', type = 'number', min = 0 },
    { 'group', type = 'node', kind = 'node', nodeClass = 'SoundGroup' },
    { 'timeScaled', type = 'boolean' },
    { 'status', type = 'string' },
    { 'enabled', type = 'boolean' },
})

-- A Sound that a VideoFrame plays through is linked to it (`_link`, set by the video): play, pause,
-- stop, seek and the time act on the video, which drives the voice through feedStart/feedHold.
local function linked(self)
    local link = rawget(self, '_link')
    return link and not link.destroyed and link or nil
end

-- A Sound is a Node3D (like Attachment3D): its transform places the emitter while `spatial`, and
-- its X axis is the left/right axis of stereo sounds. Playback state shared with VideoFrame (same names, same meaning): `time` is the position in
-- seconds (assignable), `duration` the length.
-- A live queue (a video's sound) has no length and cannot seek: its time is the played time.
Sound.computed = {
    time = {
        get = function(self)
            local link = linked(self)
            if link then
                return link.time
            end
            if self._live then
                return self:getQueueTime()
            end
            return rawget(self, '_pendingTime') or self:tell()
        end,
        set = function(self, value)
            assert(
                type(value) == 'number' and value >= 0 and value < math.huge,
                'Invalid playback time'
            )
            local link = linked(self)
            if link then
                link.time = value
                return
            end
            if self._live then
                return
            end
            if self._voice and not self._voice.released then
                self:seek(value)
            else
                rawset(self, '_pendingTime', value)
            end
        end,
    },
    duration = {
        get = function(self)
            local link = linked(self)
            if link then
                return link.duration
            end
            local voice = self._voice
            if self._live or not voice or voice.released then
                return 0
            end
            local ok, seconds = pcall(voice.source.getDuration, voice.source, 'seconds')
            return ok and tonumber(seconds) or 0
        end,
    },
}
Sound.propertySchema.time = { get = Sound.computed.time.get }
Sound.propertySchema.duration = { readOnly = true, get = Sound.computed.duration.get }

-- Returns true unless the sound was disabled with setEnabled(false).
function Sound:getEnabled()
    return self._enabled ~= false
end

-- Turns the sound on or off. A disabled sound is silent and stops playing.
function Sound:setEnabled(value)
    rawset(self, '_enabled', value ~= false)
    if self._audio then
        self:sync()
    end
end

-- Starts (true) or pauses (false) the sound.
function Sound:setPlaying(value)
    if value then
        self:play()
    else
        self:pause()
    end
end

function Sound.initialize(self)
    self.source = self.source or ''
    self.volume = self.volume or 1
    local time = rawget(self, 'time')
    rawset(self, 'time', nil)
    self.playbackSpeed = self.playbackSpeed or 1
    rawset(self, '_pendingTime', time)
    self.looped = self.looped == true
    self.spatial = self.spatial == true
    self.stream = self.stream == true
    rawset(self, '_enabled', rawget(self, 'enabled') ~= false)
    rawset(self, 'enabled', nil)
    self._requestedPlaying = rawget(self, 'playing') == true
    rawset(self, 'playing', nil)
    self.minDistance = self.minDistance or 20
    self.maxDistance = self.maxDistance or 300
    self.rolloff = self.rolloff or 'LinearSquare'
    self.stereoWidth = self.stereoWidth or 4
    self.timeScaled = self.timeScaled ~= false
    self.status = 'Stopped'
    self._effects = {}
end

function Sound.mount(world, properties, parent)
    assert(world.audio, 'World3D.audio must be assigned before creating sound nodes')
    properties._audio = world.audio
    local node = Node.new(properties.className or 'Sound', properties, parent)
    local nodes = world.audio.nodes
    nodes[#nodes + 1] = node
    node:onDestroy(function()
        rawset(node, '_link', nil)
        node:halt()
        node:closeQueue()
        for i = #nodes, 1, -1 do
            if nodes[i] == node then
                table.remove(nodes, i)
                break
            end
        end
    end)
    if node._requestedPlaying then
        node:play()
    end
    node._requestedPlaying = nil
    return node
end

local function collect(effects, owner)
    for _, child in ipairs(owner.children) do
        if child:isA('SoundEffect') and child.enabled then
            effects[#effects + 1] = child
        end
    end
end

-- Pushes the node properties (volume, pitch, position, looped ...) to the audio voice. Called when
-- properties change; scripts do not call it.
function Sound:sync(deferApply)
    local v = self._voice
    if not v or v.released then
        rawset(self, '_playing', false)
        self.status = 'Stopped'
        return
    end
    local effects = self._effects
    for i = #effects, 1, -1 do
        effects[i] = nil
    end
    local gain = self.enabled and self.volume or 0
    local group = self.group
    if group then
        assert(
            group:isA('SoundGroup') and not group.destroyed and group._audio == self._audio,
            'Sound.group must be a live SoundGroup from this audio scene'
        )
    else
        local parent = self.parent
        while parent do
            if parent:isA('SoundGroup') then
                group = parent
                break
            end
            parent = parent.parent
        end
    end
    local chain = self._groups or {}
    self._groups = chain
    for i = #chain, 1, -1 do
        chain[i] = nil
    end
    local cursor = group
    while cursor do
        if cursor:isA('SoundGroup') then
            assert(
                cursor.volume >= 0 and cursor.volume <= 1,
                'SoundGroup.volume must be between 0 and 1'
            )
            gain = gain * (cursor.muted and 0 or cursor.volume)
            chain[#chain + 1] = cursor
        end
        cursor = cursor.parent
    end
    for i = #chain, 1, -1 do
        collect(effects, chain[i])
    end
    collect(effects, self)
    for _, effect in ipairs(effects) do
        if effect.parent == self then
            effect._wetMuted = gain == 0
        end
    end
    local pitch = self.playbackSpeed
    for _, effect in ipairs(effects) do
        if effect.effectType == 'pitch' then
            pitch = pitch * effect.playbackSpeed
            effect.status = 'Applied'
        end
    end
    assert(
        pitch > 0 and pitch < math.huge,
        'Combined Sound playbackSpeed must be positive and finite'
    )
    pitch = math.min(8, pitch)
    v.volume, v.pitch, v.minDistance, v.maxDistance, v.rolloff, v.stereoWidth =
        gain, pitch, self.minDistance, self.maxDistance, self.rolloff, self.stereoWidth
    assert(
        v.spatial == self.spatial
            and (self._live or v.nodeResource == self.source)
            and v.nodeStream == self.stream,
        'Stop and play Sound after changing source, stream or spatial mode'
    )
    if v.nodeLooped ~= self.looped then
        for _, source in ipairs(v.sources) do
            source:setLooping(self.looped)
        end
        v.nodeLooped = self.looped
    end
    Routing.apply(self._audio, self, v, effects)
    if not deferApply then
        self._audio:apply(v)
    end
    self.status = (self._audio.paused or v.timePaused) and 'Suspended'
        or (v.manualPause and 'Paused' or 'Playing')
end

-- Starts the sound, or continues it after a pause. Returns the sound.
function Sound:play()
    local link = linked(self)
    if link then
        link.playing = true
        return self
    end
    return self:start()
end

-- Creates (or resumes) the voice: what play() does for a Sound that is not linked.
function Sound:start()
    rawset(self, '_playing', true)
    if not (not self.destroyed and not self._destroying) then
        error(Describe.node(self) .. ': ' .. 'Sound requires a live node')
    end
    if not self._audio then
        error(Describe.node(self) .. ': ' .. 'Sound must be created through World3D:create')
    end
    if self.spatial then
        self:getWorldPosition()
    end
    if self._voice and not self._voice.released and not self._voice.stopped then
        self._voice:resume()
        self:sync()
        return self
    end
    self:halt()
    local live = self._live
    self._voice = self._audio:play(self.source, {
        sources = live and { live.queue } or nil,
        volume = self.volume,
        pitch = self.playbackSpeed,
        loop = self.looped,
        stream = self.stream,
        object = self.spatial and self or nil,
        minDistance = self.minDistance,
        maxDistance = self.maxDistance,
        rolloff = self.rolloff,
        stereoWidth = self.stereoWidth,
        group = 'master',
        timeScaled = self.timeScaled,
        autoplay = false,
    })
    self._voice.nodeResource, self._voice.nodeStream = self.source, self.stream
    self:sync()
    local pending = rawget(self, '_pendingTime')
    if pending then
        rawset(self, '_pendingTime', nil)
        self:seek(pending)
    end
    self._voice:resume()
    self.status = 'Playing'
    rawset(self, '_playing', true)
    return self
end

-- Live sound: instead of a file, the node plays PCM that code feeds into a queue (a VideoFrame's
-- audio track). The voice still goes through the node's volume, groups, effects, pitch and spatial
-- settings. `channels` is 1 (positional when `spatial`) or 2; the queue lives until the node does.
function Sound:openQueue(sampleRate, channels)
    if not self._audio then
        error(Describe.node(self) .. ': ' .. 'Sound must be created through World3D:create')
    end
    self:closeQueue()
    self._live = { queue = katsa.audio.newQueueSource(sampleRate, channels) }
    return self._live.queue
end

-- Stops the sound and releases the stream queue that feedQueue filled.
function Sound:closeQueue()
    local live = self._live
    if live then
        self:halt()
        live.queue:release()
        self._live = nil
    end
end

-- Appends `count` int16 frames (interleaved for stereo) to the live queue.
function Sound:queue(pcm, count)
    local live = assert(
        self._live,
        Describe.node(self) .. ': ' .. 'Sound has no live queue (call openQueue first)'
    )
    live.queue:queue(pcm, count)
end

-- Seconds of queued audio played since the start or the last clearQueue (a media clock).
function Sound:getQueueTime()
    local live = self._live
    return live and live.queue:getPlayedSeconds() or 0
end

-- True while the voice is paused by the engine (game pause, a time scale of 0), not by the feeder
-- running dry: a media clock should stand still then.
function Sound:isHeld()
    local v = self._voice
    return v ~= nil and not v.released and (v.timePaused or self._audio.paused) or false
end

-- Drops everything queued and restarts the media clock (a seek).
function Sound:clearQueue()
    local live = self._live
    if live then
        live.queue:clear()
    end
end

-- The linked video's side of play/pause: the voice follows, the `playing` flag is the video's.
function Sound:feedStart()
    local was = rawget(self, '_playing')
    self:start()
    rawset(self, '_playing', was)
end

-- Holds a streamed sound while its queue is being fed: pauses the voice and sets the status to
-- Paused.
function Sound:feedHold()
    if self._voice and not self._voice.released then
        self._voice:pause()
        self.status = 'Paused'
    end
end

-- Pauses the sound; play continues from the same point. Returns the sound.
function Sound:pause()
    local link = linked(self)
    if link then
        link.playing = false
        return self
    end
    rawset(self, '_playing', false)
    if self._voice and not self._voice.released then
        self._voice:pause()
        self.status = 'Paused'
    end
    return self
end

-- Stops the sound and rewinds it to the start. Returns the sound.
function Sound:stop()
    local link = linked(self)
    if link then
        link:stop()
        return self
    end
    return self:halt()
end

-- Releases the voice (a linked Sound's own stop; the video's queue stays with the node).
function Sound:halt()
    rawset(self, '_playing', false)
    if self._audio then
        for _, effect in ipairs(self.children) do
            if effect:isA('SoundEffect') and effect._defined then
                self._audio:removeEffect(effect)
            end
        end
    end
    if self._voice then
        self._voice:release()
        self._voice = nil
    end
    self.status = 'Stopped'
    return self
end

-- Returns true while the sound is audible: playing and not paused.
function Sound:isPlaying()
    return self._voice and self._voice:isPlaying() or false
end

-- Jumps to a position in seconds. Returns the sound.
function Sound:seek(seconds)
    local link = linked(self)
    if link then
        link.time = seconds
        return self
    end
    if not (self._voice and not self._voice.released) then
        error(Describe.node(self) .. ': ' .. 'Sound must be loaded before seeking')
    end
    assert(
        type(seconds) == 'number' and seconds >= 0 and seconds < math.huge,
        'Invalid playback time'
    )
    for _, source in ipairs(self._voice.sources) do
        source:seek(seconds, 'seconds')
    end
    return self
end

-- Returns the playback position in seconds.
function Sound:tell()
    return self._voice and not self._voice.released and self._voice.source:tell('seconds') or 0
end

return Sound
