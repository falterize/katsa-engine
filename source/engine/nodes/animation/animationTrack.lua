local ipairs = require('../../math.array').ipairs
local Node = require('../core.baseNode')
local Signals = require('../core.signals')
local Describe = require('../../core.util.describe')
local Properties = require('source.engine.nodes.core.properties')

local Track = Node.define('AnimationTrack', 'Node')
Signals.declare(Track, { 'started', 'stopped', 'completed', 'marker' })
Properties.define(Track, {
    { 'playing', type = 'boolean' },
    { 'speed', type = 'number', min = 0 },
    { 'looped', type = 'boolean' },
    { 'timePosition', type = 'number', min = 0 },
    { 'weight', type = 'number', min = 0, max = 1 },
    { 'order', type = 'number' },
    { 'fadeIn', type = 'number', min = 0 },
    { 'fadeOut', type = 'number', min = 0 },
    { 'boneMask', type = 'table', kind = 'bindings' },
    { 'startTime', type = 'number', min = 0 },
    { 'endTime', type = 'number', min = 0 },
    { 'loopMode', type = 'string', options = { 'Linear', 'PingPong' } },
    { 'additive', type = 'boolean' },
    { 'subtract', type = 'boolean' },
    { 'additiveReference', type = 'string', options = { 'FirstFrame', 'Rest' } },
    { 'clip', type = 'table', readOnly = true },
})

function Track.initialize(self)
    self.speed = self.speed or 1
    self.looped = self.looped ~= false
    self.timePosition = 0
    self.weight = self.weight or 1
    self.order = self.order or rawget(self, 'priority') or 0
    rawset(self, 'priority', nil)
    self.fadeIn = self.fadeIn or 0
    self.fadeOut = self.fadeOut or 0
    self.boneMask = self.boneMask or {}
    self.state = 'Stopped'
    self._blendWeight = 0
    self._buffers = {}
end

-- The signal of one clip marker: `track:getMarkerSignal('hit'):connect(function(value, track) end)`
-- runs when the track passes a marker with that name.
function Track:getMarkerSignal(name)
    if not (type(name) == 'string' and name ~= '') then
        error(
            ('%s: a marker name must be a nonempty string, got %s'):format(
                Describe.node(self),
                Describe.value(name)
            )
        )
    end
    return Signals.get(self, 'marker:' .. name)
end

-- Starts (true) or pauses (false) the track.
function Track:setPlaying(value)
    if value then
        self:play()
    else
        self:pause()
    end
end

-- Fades the track weight to a value 0..1 over a duration in seconds.
function Track:fade(weight, duration)
    if not (weight >= 0 and weight <= 1 and (duration or 0) >= 0) then
        error(
            ('%s: fade(weight, duration) needs a weight in 0..1 and a duration from 0, got %s and %s'):format(
                Describe.node(self),
                tostring(weight),
                tostring(duration)
            )
        )
    end
    self._fadeFrom, self._fadeTarget, self._fadeDuration, self._fadeTime =
        self._blendWeight, weight, duration or 0, 0
    if self._fadeDuration == 0 then
        self._blendWeight = weight
    end
end

-- The part of the clip that plays: `startTime` .. `endTime` (the whole clip by default).
function Track:range()
    local duration = self.clip.duration
    local from = math.max(0, math.min(self.startTime or 0, duration))
    local to = math.max(from, math.min(self.endTime or duration, duration))
    return from, to
end

-- Starts the track. Optional fade (seconds to blend in), speed and weight are applied first.
-- Returns the track.
function Track:play(fade, speed, weight)
    if speed ~= nil then
        self.speed = speed
    end
    if weight ~= nil then
        self.weight = weight
    end
    fade = fade == nil and self.fadeIn or fade
    if not not self.destroyed then
        error(Describe.node(self) .. ': ' .. 'AnimationTrack was destroyed')
    end
    local from, to = self:range()
    self.timePosition, self._loops, self.state = self.speed < 0 and to or from, 0, 'Playing'
    rawset(self, '_playing', true)
    self._animator._rootTrack = nil
    self:fade(self.weight, fade or 0)
    Signals.emit(self, 'started', self)
    return self
end

-- Pauses the track; resume continues from the same time. Returns the track.
function Track:pause()
    self.state = 'Paused'
    rawset(self, '_playing', false)
    return self
end

-- Continues a paused track. Returns the track.
function Track:resume()
    self.state = 'Playing'
    rawset(self, '_playing', true)
    return self
end

-- Stops the track, fading its weight out over fade seconds (default the track's fadeOut). Returns
-- the track.
function Track:stop(fade)
    fade = fade == nil and self.fadeOut or fade
    rawset(self, '_playing', false)
    self:fade(0, fade or 0)
    self.state = (fade or 0) > 0 and 'Fading' or 'Stopped'
    Signals.emit(self, 'stopped', self)
    return self
end

-- Advances the track by dt seconds: moves the playback time by speed, applies the fade and the loop
-- mode, and stops at the end of a clip that does not loop. The animator calls it every frame.
function Track:advance(dt)
    assert(
        type(self.weight) == 'number' and self.weight >= 0 and self.weight <= 1,
        'Animation weight must be within 0..1'
    )
    assert(
        type(self.order) == 'number' and math.abs(self.order) < math.huge,
        'Animation priority must be finite'
    )
    if self.state == 'Stopped' then
        return
    end
    if self._fadeDuration and self._fadeTime < self._fadeDuration then
        self._fadeTime = math.min(self._fadeDuration, self._fadeTime + dt)
        self._blendWeight = self._fadeFrom
            + (self._fadeTarget - self._fadeFrom) * self._fadeTime / self._fadeDuration
        if self.state == 'Fading' and self._fadeTime == self._fadeDuration then
            self.state = 'Stopped'
            return
        end
    else
        self._blendWeight = self.state == 'Fading' and 0 or self.weight
    end
    if self.state == 'Paused' then
        return
    end
    assert(
        type(self.speed) == 'number'
            and self.speed == self.speed
            and math.abs(self.speed) < math.huge,
        'Animation speed must be finite'
    )
    local from, to = self:range()
    local duration = to - from
    local old = self.timePosition
    local total = old + dt * self.speed
    local pingPong = self.loopMode == 'PingPong'
    local loops = self.looped and duration > 0 and math.floor((total - from) / duration) or 0
    local time
    if duration <= 0 then
        time = from
    elseif not self.looped then
        time = math.max(from, math.min(total, to))
    elseif pingPong then
        -- The unfolded position runs on; the visible time goes forward on even cycles and backward
        -- on odd ones. A seek (timePosition changed from outside) restarts the unfolding.
        local unfolded = self._lastTime == old and self._unfolded or old - from
        unfolded = unfolded + dt * self.speed
        self._unfolded = unfolded
        local phase = unfolded % (2 * duration)
        time = from + (phase < duration and phase or 2 * duration - phase)
        loops = math.floor(unfolded / (2 * duration))
            - math.floor((unfolded - dt * self.speed) / (2 * duration))
    else
        time = from + (total - from) % duration
    end
    for _, marker in ipairs(self.clip.markers) do
        local hits = 0
        if self.looped and duration > 0 and marker.time >= from and marker.time <= to then
            hits = math.floor((total - marker.time) / duration)
                - math.floor((old - marker.time) / duration)
        elseif not self.looped and marker.time > old and marker.time <= time then
            hits = 1
        end
        for _ = 1, math.min(64, math.abs(hits)) do
            Signals.emit(self, 'marker', marker.name, marker.value, self)
            Signals.emitKeyed(self, 'marker', marker.name, marker.value, self)
        end
    end
    self._loops = (self._loops or 0) + loops
    self.timePosition = time
    self._lastTime = time
    if
        not self.looped and (self.speed >= 0 and total >= to or self.speed < 0 and total <= from)
    then
        self.state = 'Paused'
        rawset(self, '_playing', false)
        Signals.emit(self, 'completed', self)
    end
end

return Track
