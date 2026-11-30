local ipairs = require('../../math.array').ipairs
local Node = require('../core.baseNode')
local Routing = require('../../audio.effects.routing')
local Affine = require('../../math.affine')

local Sound = Node.define('Sound', 'Node')
Sound.propertySchema = {
    playing = {},
    enabled = {},
    position = { visibleWhen = { key = 'spatial', equals = true } },
}

local IDENTITY = { 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1 }

-- The nearest Node3D ancestor's world matrix (the identity when the sound has none).
local function anchor(self)
    local parent = self.parent
    while parent and not parent.getWorldMatrix do
        parent = parent.parent
    end
    return parent and parent:getWorldMatrix() or IDENTITY
end

-- Playback state shared with VideoFrame (same names, same meaning): `time` is the position in
-- seconds (assignable), `duration` the length.
-- A live queue (a video's sound) has no length and cannot seek: its time is the played time.
Sound.computed = {
    time = {
        get = function(self)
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
    -- Same as Node3D.worldPosition: where the emitter is in the world (assignable).
    worldPosition = {
        get = function(self)
            return self:getWorldPosition()
        end,
        set = function(self, value)
            local inverse = Affine.inverse(anchor(self))
            self.position = {
                inverse[1] * value[1] + inverse[2] * value[2] + inverse[3] * value[3] + inverse[4],
                inverse[5] * value[1] + inverse[6] * value[2] + inverse[7] * value[3] + inverse[8],
                inverse[9] * value[1] + inverse[10] * value[2] + inverse[11] * value[3] + inverse[12],
            }
        end,
    },
    duration = {
        get = function(self)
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

function Sound:getEnabled()
    return self._enabled ~= false
end

function Sound:setEnabled(value)
    rawset(self, '_enabled', value ~= false)
    if self._audio then
        self:sync()
    end
end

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
    -- Where the sound sits: an offset from the nearest Node3D ancestor, or a world position when
    -- there is none. Only used while `spatial`.
    self.position = self.position or { 0, 0, 0 }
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
        node:stop()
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
            and v.nodeResource == self.source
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

-- World position of the emitter: `position` carried through the ancestor's transform.
function Sound:getWorldPosition(out)
    local m, p = anchor(self), self.position
    out = out or {}
    out[1] = m[1] * p[1] + m[2] * p[2] + m[3] * p[3] + m[4]
    out[2] = m[5] * p[1] + m[6] * p[2] + m[7] * p[3] + m[8]
    out[3] = m[9] * p[1] + m[10] * p[2] + m[11] * p[3] + m[12]
    return out
end

-- Orientation for the left/right offset of stereo sounds: the ancestor's axes.
function Sound:getEmitterMatrix()
    return anchor(self)
end

function Sound:play()
    rawset(self, '_playing', true)
    assert(not self.destroyed and not self._destroying, 'Sound requires a live node')
    assert(self._audio, 'Sound must be created through World3D:create')
    if self.spatial then
        self:getWorldPosition()
    end
    if self._voice and not self._voice.released and not self._voice.stopped then
        self._voice:resume()
        self:sync()
        return self
    end
    self:stop()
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
    assert(self._audio, 'Sound must be created through World3D:create')
    self:closeQueue()
    self._live = { queue = katsa.audio.newQueueSource(sampleRate, channels) }
    return self._live.queue
end

function Sound:closeQueue()
    local live = self._live
    if live then
        self:stop()
        live.queue:release()
        self._live = nil
    end
end

-- Appends `count` int16 frames (interleaved for stereo) to the live queue.
function Sound:queue(pcm, count)
    local live = assert(self._live, 'Sound has no live queue (call openQueue first)')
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

function Sound:pause()
    rawset(self, '_playing', false)
    if self._voice and not self._voice.released then
        self._voice:pause()
        self.status = 'Paused'
    end
    return self
end

function Sound:stop()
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

function Sound:isPlaying()
    return self._voice and self._voice:isPlaying() or false
end

function Sound:seek(seconds)
    assert(self._voice and not self._voice.released, 'Sound must be loaded before seeking')
    assert(
        type(seconds) == 'number' and seconds >= 0 and seconds < math.huge,
        'Invalid playback time'
    )
    for _, source in ipairs(self._voice.sources) do
        source:seek(seconds, 'seconds')
    end
    return self
end

function Sound:tell()
    return self._voice and not self._voice.released and self._voice.source:tell('seconds') or 0
end

return Sound
