local Array = require('../../math.array')
local ipairs = require('../../math.array').ipairs
local pairs = require('../../math.array').pairs
local Node = require('../core.baseNode')
local Sequence = require('../../animation.clips.sequence')
local Tint = require('../../components.rendering.tint')
local Signals = require('../core.signals')
local Describe = require('../../core.util.describe')
local GroupOptions = require('source.engine.nodes.core.groupOptions')
local Properties = require('source.engine.nodes.core.properties')

local Ramp = Node.define('Ramp', 'Node')
Signals.declare(Ramp, { 'started', 'completed', 'stopped', 'resumed' })
Properties.define(Ramp, {
    {
        'layerGroup',
        type = 'string',
        visibleWhen = function(node)
            return node.ui ~= nil
        end,
        options = GroupOptions.layer,
    },
    { 'playing', type = 'boolean', visibleWhen = { key = 'mode', equals = 'Animated' } },
    { 'mode', type = 'string', options = { 'Static', 'Animated' } },
    {
        'interpolation',
        type = 'string',
        visibleWhen = function()
            return false
        end,
    },
    { 'points', type = 'table', kind = 'sequence' },
    {
        'bindings',
        type = 'table',
        kind = 'bindings',
        visibleWhen = function()
            return false
        end,
    },
    { 'goals', type = 'table', kind = 'bindings' },
    { 'target', type = 'string', options = { 'Background', 'Text' } },
    { 'offset', type = 'udim2' },
    { 'rotation', type = 'number' },
    { 'transparency', type = 'number', min = 0, max = 1 },
    {
        'playbackTime',
        type = 'number',
        min = 0.0001,
        visibleWhen = { key = 'mode', equals = 'Animated' },
    },
    { 'reverses', type = 'boolean', visibleWhen = { key = 'mode', equals = 'Animated' } },
    {
        'repeatCount',
        type = 'number',
        min = -1,
        visibleWhen = { key = 'mode', equals = 'Animated' },
    },
    {
        'reverseDelay',
        type = 'number',
        min = 0,
        visibleWhen = { key = 'mode', equals = 'Animated' },
    },
    {
        'repeatDelay',
        type = 'number',
        min = 0,
        visibleWhen = { key = 'mode', equals = 'Animated' },
    },
    { 'adornee', type = 'node', kind = 'node' },
    { 'colorStops', type = 'table', createOnly = true },
})
for _, key in ipairs({ 'target', 'offset', 'rotation', 'transparency' }) do
    Ramp.propertySchema[key].visibleWhen = function(node)
        return node:isSpatialGradient()
    end
end

-- Returns true unless the ramp was disabled with setEnabled(false).
function Ramp:getEnabled()
    return self._enabled ~= false
end

-- Turns the ramp on or off. A disabled ramp does not apply values; enabling it applies the current
-- progress.
function Ramp:setEnabled(value)
    rawset(self, '_enabled', value ~= false)
    if self.enabled and self.track then
        self.track:apply(self.track._sampleTime or 0)
    end
    if self.ui then
        self.ui:invalidate()
    end
end

-- Starts (true) or pauses (false) playback of an Animated ramp.
function Ramp:setPlaying(value)
    if value then
        self:play()
    else
        self:pause()
    end
end

function Ramp.initialize(self)
    self.layerGroup = self.layerGroup or 'Default'
    self.mode = self.mode or 'Static'
    self.interpolation = self.interpolation or 'Linear'
    self.application = nil
    self.points = self.points or Sequence.linear(0, 1)
    self.bindings = self.bindings or {}
    self.goals = self.goals or {}
    self.playbackTime = self.playbackTime or 1
    self.reverses = self.reverses == true
    self.repeatCount = self.repeatCount or 0
    self.reverseDelay = self.reverseDelay or 0
    self.repeatDelay = self.repeatDelay or 0
    self._requestedAdornee = rawget(self, 'adornee')
    rawset(self, 'adornee', nil)
    rawset(self, '_enabled', rawget(self, 'enabled') ~= false)
    rawset(self, 'enabled', nil)
    self._requestedPlaying = rawget(self, 'playing') == true
    rawset(self, 'playing', nil)
    self.target = self.target or 'Background'
    self.offset = self.offset or { 0, 0, 0, 0 }
    self.rotation = self.rotation or 0
    self.transparency = self.transparency or 0
    if self.colorStops then
        self.points = {}
        for _, stop in ipairs(self.colorStops) do
            Tint.requireRgb(stop.color, 'Ramp colour stop')
            self.points[#self.points + 1] = {
                time = stop.time,
                value = {
                    stop.color[1],
                    stop.color[2],
                    stop.color[3],
                    1 - (stop.transparency or 0),
                },
            }
        end
        self.colorStops = nil
    end
    self.points.interpolation = self.points.interpolation or self.interpolation
    Sequence.validate(self.points)
    for _, points in pairs(self.bindings) do
        points.interpolation = points.interpolation or self.interpolation
        Sequence.validate(points)
    end
end

function Ramp.mount(context, properties, parent)
    local node = Node.new('Ramp', properties, parent)
    node.ui = parent and parent.ui
    local owner = parent
    if owner and owner:isA('UINode') and Array.is(node.points[1].value) then
        local key = owner:isA('UIStroke') and 'color'
            or node.target == 'Text' and 'textColor'
            or 'backgroundColor'
        local alpha = key == 'color' and 'transparency' or key:gsub('Color$', 'Transparency')
        local colors, transparency = {}, {}
        for _, point in ipairs(node.points) do
            colors[#colors + 1] = {
                time = point.time,
                value = { point.value[1], point.value[2], point.value[3] },
                incoming = point.incoming,
                outgoing = point.outgoing,
            }
            transparency[#transparency + 1] = {
                time = point.time,
                value = 1 - (point.value[4] or 1),
                incoming = point.incoming,
                outgoing = point.outgoing,
            }
        end
        node.bindings[key], node.bindings[alpha] = colors, transparency
        node.goals[key], node.goals[alpha] =
            colors[#colors].value, transparency[#transparency].value
        colors.interpolation, transparency.interpolation =
            node.points.interpolation, node.points.interpolation
        node.points = Sequence.linear(0, 1)
    end
    node:setAdornee(node._requestedAdornee)
    node._requestedAdornee = nil
    node:onDestroy(function()
        if node.track then
            node.track:destroy()
        end
    end)
    if node._requestedPlaying then
        node:play()
    end
    node._requestedPlaying = nil
    return node
end

-- Sets the adornee: the node the ramp changes instead of its parent (nil goes back to the parent).
function Ramp:setAdornee(target)
    assert(
        target == nil
            or target._node
                and not target.destroyed
                and target ~= self
                and target._sceneWorld == self._sceneWorld,
        'Ramp Adornee must be a live same-world node'
    )
    rawset(self, '_adornee', target)
    return self
end

-- Samples the ramp at a progress time (0..1) and returns the value (a number, or a colour table);
-- pass out to reuse a table.
function Ramp:evaluate(time, out)
    return Sequence.evaluate(self.points, math.max(0, math.min(1, time)), self.interpolation, out)
end

-- Applies the ramp at a progress time (0..1): sets every goal property on the target to the value
-- interpolated at that point.
function Ramp:apply(time)
    if not self.enabled then
        return
    end
    time = self:evaluate(time)
    if not (type(time) == 'number') then
        error(Describe.node(self) .. ': ' .. 'Properties Ramp.points must describe scalar progress')
    end
    local target = self.adornee or self.parent
    if not (target and not target.destroyed) then
        error(Describe.node(self) .. ': ' .. 'Ramp requires a live Parent or Adornee')
    end
    for key, goal in pairs(self.goals) do
        if not self.bindings[key] then
            self._staticStarts = self._staticStarts or {}
            self._staticStarts[key] = self._staticStarts[key]
                or require('source.engine.animation.ramp.rampGoals').value(self, key)
            require('source.engine.animation.clips.bindings').set(
                target,
                key,
                Sequence.evaluate(
                    Sequence.linear(self._staticStarts[key], goal),
                    time,
                    self.interpolation
                )
            )
        end
    end
    for key, points in pairs(self.bindings) do
        self._buffers = self._buffers or {}
        local value = Sequence.evaluate(points, time, self.interpolation, self._buffers[key])
        if Array.is(value) then
            self._buffers[key] = value
        end
        require('source.engine.animation.clips.bindings').set(target, key, value)
    end
end

-- Returns a copy of the ramp settings (mode, points, goals, timing, target ...) as a plain table.
function Ramp:exportData()
    local data = {}
    for _, key in ipairs({
        'mode',
        'interpolation',
        'points',
        'bindings',
        'goals',
        'playbackTime',
        'reverses',
        'repeatCount',
        'reverseDelay',
        'repeatDelay',
        'target',
        'offset',
        'rotation',
        'transparency',
    }) do
        data[key] = require('source.engine.animation.clips.bindings').copy(self[key])
    end
    return data
end

-- Starts playing an Animated ramp from its first point; Static and lifetime ramps are not played.
-- Returns the ramp.
function Ramp:play()
    if not (self.mode == 'Animated') then
        error(
            Describe.node(self)
                .. ': '
                .. 'Only Animated Ramp has playback; Static uses apply/evaluate'
        )
    end
    if not (not self:isLifetime()) then
        error(
            Describe.node(self)
                .. ': '
                .. 'Lifetime Ramp is sampled by particle age; use Static mode'
        )
    end
    local target = self.adornee or self.parent
    if not self:isSpatialGradient() then
        require('source.engine.animation.ramp.rampGoals').ensureTarget(self)
    end
    if self.track then
        self.track:destroy()
    end
    self.track = require('source.engine.animation.values.tween').new(target, {
        ramp = not self:isSpatialGradient() and self or nil,
        playbackTime = self.playbackTime,
        reverses = self.reverses,
        repeatCount = self.repeatCount,
        reverseDelay = self.reverseDelay,
        repeatDelay = self.repeatDelay,
        interpolation = self.interpolation,
        bindings = self.bindings,
        owner = self,
    }, self.goals)
    for _, event in ipairs({ 'started', 'completed', 'stopped', 'resumed' }) do
        self.track[event]:connect(function(track)
            if event == 'completed' or event == 'stopped' then
                rawset(self, '_playing', false)
            end
            Signals.emit(self, event, track)
        end)
    end
    self.track:play()
    rawset(self, '_playing', true)
    return self
end
for _, method in ipairs({ 'stop', 'pause', 'resume' }) do
    -- Controls playback of an Animated ramp: pause holds the current progress, resume continues
    -- from it and stop ends the pass. Each returns the ramp.
    Ramp[method] = function(self)
        rawset(self, '_playing', method == 'resume')
        if self.track then
            self.track[method](self.track)
        end
        return self
    end
end
require('../../animation.ramp.rampLayout').install(Ramp)
return Ramp
