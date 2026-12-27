local Node = require('../../nodes')
local ImageDraw = require('../drawing.image')
local Signals = require('../../nodes.core.signals')
local Properties = require('source.engine.nodes.core.properties')

-- Plays a video file; its sound plays through the Sound node in `sound` (silent without one): Ogg Theora (.ogv) on the built-in decoder, other formats
-- with a video decoder plugin.
-- Decoding runs on a worker thread; the node shows the frame that is due, so it works on screen UI,
-- BillboardUI and SurfaceUI alike. Playback pauses by itself while the node is not drawn.
local Class = Node.define('VideoFrame', 'Frame')
Signals.declare(Class, { 'finished', 'restarted' })

local function player(self)
    return rawget(self, '_player')
end

-- Live playback state, read and written through the node (`video.time = 12`).
Class.computed = {
    time = {
        get = function(self)
            local current = player(self)
            return current and current.slots and current:getTime()
                or rawget(self, '_pendingTime')
                or 0
        end,
        set = function(self, value)
            local current = player(self)
            if current then
                current:seek(value)
            else
                rawset(self, '_pendingTime', value)
            end
        end,
    },
    duration = {
        get = function(self)
            local current = player(self)
            return current and current.duration or 0
        end,
    },
    status = {
        get = function(self)
            local current = player(self)
            if current then
                return current.state == 'error' and ('Error: ' .. tostring(current.error))
                    or current.state
            end
            return rawget(self, '_failure') and ('Error: ' .. rawget(self, '_failure'))
                or (self.source == '' and 'Empty' or 'Loading')
        end,
    },
}

Properties.define(Class, {
    { 'source', type = 'string' },
    { 'sound', type = 'node', kind = 'node', nodeClass = 'Sound' },
    { 'playing', type = 'boolean' },
    { 'looped', type = 'boolean' },
    { 'volume', type = 'number', min = 0, max = 1 },
    { 'playbackSpeed', type = 'number', min = 0.1, max = 4 },
    { 'time', type = 'number', get = Class.computed.time.get },
    { 'duration', type = 'number', readOnly = true, get = Class.computed.duration.get },
    { 'status', type = 'string', readOnly = true, get = Class.computed.status.get },
    { 'fitMode', type = 'string', options = { 'Fit', 'Crop', 'Stretch' } },
    { 'pixelate', type = 'boolean' },
    { 'imageColor', type = 'color', min = 0, max = 1 },
    { 'imageTransparency', type = 'number', min = 0, max = 1 },
    { 'maxResolution', type = 'number', min = 0, max = 4320 },
})

local function unload(self)
    local current = player(self)
    if current then
        current:release()
    end
    rawset(self, '_player', nil)
    rawset(self, '_failure', nil)
    self._animating = false
end

function Class.initialize(self)
    self.source = self.source or ''
    self.playing = self.playing == true
    self.looped = self.looped == true
    self.volume = self.volume or 1
    self.playbackSpeed = self.playbackSpeed or 1
    self.fitMode = self.fitMode or 'Fit'
    self.pixelate = self.pixelate == true
    self.maxResolution = self.maxResolution or 0
    -- The decoder thread, audio source and GPU image go with the node.
    self:onDestroy(function()
        unload(self)
        local linked = rawget(self, '_linked')
        if linked and not linked.destroyed then
            rawset(linked, '_link', nil)
        end
        rawset(self, '_linked', nil)
    end)
end

-- Starts or continues the video.
function Class:play()
    self.playing = true
end

-- Pauses the video.
function Class:pause()
    self.playing = false
end

-- Pauses and rewinds to the first frame.
function Class:stop()
    self.playing = false
    self.time = 0
end

local reported = {}

-- The video's sound goes through the `Sound` node in the `sound` property: its volume, group,
-- effects, playback speed, transform and spatial settings, and the engine's pause and time scale,
-- all apply to it like to any Sound. Without one the video is silent. This adapter gives the player
-- the queue-source calls it needs; `node` is nil while there is no (valid) Sound.
local Track = {}
Track.__index = Track

-- Moves the track to another Sound (or to none): the old queue is closed, a new one opened.
function Track:attach(node)
    if self.node and not self.node.destroyed then
        self.node:closeQueue()
    end
    if node and (node.destroyed or not node._audio) then
        node = nil
    end
    self.node = node
    if node then
        node:openQueue(self.rate, self.channels)
        self.epoch = node._live.queue.epoch
    end
end

function Track:queue(pcm, count)
    if self.node then
        self.node:queue(pcm, count)
    end
end

function Track:resume()
    if self.node then
        self.node:feedStart()
    end
end

function Track:pause()
    if self.node then
        self.node:feedHold()
    end
end

function Track:clear()
    if self.node then
        self.node:clearQueue()
        self.epoch = self.node._live.queue.epoch
    end
end

function Track:getPlayedSeconds()
    return self.node and self.node:getQueueTime() or nil
end

function Track:isPlaying()
    local queue = self.node and self.node._live and self.node._live.queue
    return queue ~= nil and queue:isPlaying()
end

function Track:isHeld()
    return self.node ~= nil and self.node:isHeld()
end

function Track:setVolume(volume)
    if self.node then
        self.node.volume = volume
    end
end

function Track:setSpeed(speed)
    if self.node then
        self.node.playbackSpeed = speed
    end
end

function Track:release()
    self:attach(nil)
end

-- Player option `audio`: the track for a stream of `rate` Hz, attached to the `sound` node.
local function trackFactory(self)
    return function(rate, channels)
        local track = setmetatable({ video = self, rate = rate, channels = channels }, Track)
        track:attach(self.sound)
        return track
    end
end

local function load(self, ui)
    unload(self)
    local source = self.source
    rawset(self, '_loaded', source)
    if source == '' then
        return
    end
    local created, message = require('source.engine.video.player').new({
        path = ui.resources:canonical(source),
        loop = self.looped,
        volume = self.volume,
        speed = self.playbackSpeed,
        audio = trackFactory(self),
        pixelate = self.pixelate,
        maxHeight = self.maxResolution,
        onFinished = function()
            self.playing = false
            Signals.emit(self, 'finished', self)
        end,
        onLooped = function()
            Signals.emit(self, 'restarted', self)
        end,
    })
    if not created then
        rawset(self, '_failure', message)
        -- Once per distinct reason: every VideoFrame of a scene fails the same way.
        if not reported[message] then
            reported[message] = true
            katsa.log.write('warn', 'VideoFrame: ' .. tostring(message), 'video')
        end
        local journal = ui.resources.store and ui.resources.store.journal
        if journal then
            journal:record('Resources', 'Video: ' .. tostring(message), self, source)
        end
        return
    end
    rawset(self, '_player', created)
    if rawget(self, '_pendingTime') then
        created:seek(rawget(self, '_pendingTime'))
        rawset(self, '_pendingTime', nil)
    end
    self._wantPlay = nil
end

-- One value shared by the video and its linked Sound: whichever changed since the last tick wins.
-- When the Sound is first linked, `nodeFirst` says which side's value is taken.
local function mirror(video, sound, memory, key, nodeFirst)
    local mine, theirs, known = video[key], sound[key], memory[key]
    if known == nil then
        if nodeFirst then
            video[key], memory[key] = theirs, theirs
        else
            sound[key], memory[key] = mine, mine
        end
    elseif mine ~= known then
        sound[key], memory[key] = mine, mine
    elseif theirs ~= known then
        video[key], memory[key] = theirs, theirs
    end
end

-- Links the `sound` node to this video (play, pause, stop and seek of the Sound act on the video),
-- also when the video has no audio or failed to load: the Sound then simply stays silent.
local function link(self)
    local sound = self.sound
    if sound and (sound.destroyed or not sound._audio) then
        sound = nil
    end
    local linked = rawget(self, '_linked')
    if linked == sound then
        return sound
    end
    if linked and not linked.destroyed then
        rawset(linked, '_link', nil)
    end
    rawset(self, '_linked', sound)
    rawset(self, '_mirror', {})
    if sound then
        rawset(sound, '_link', self)
    end
    return sound
end

-- Called every frame from UI:update and from drawSelf: picks up property edits, steps the player.
-- The step is the wall time since the previous call, so the second call of a frame advances
-- nothing but still applies edits made in between.
function Class:tickVideo(ui)
    local now = katsa.timer.getTime()
    local last = rawget(self, '_lastTick')
    rawset(self, '_lastTick', now)
    local dt = last and math.min(now - last, 0.25) or 0
    if rawget(self, '_loaded') ~= self.source then
        load(self, ui)
    end
    -- The video and its `sound` node are one thing: `source`, `looped`, `volume` and
    -- `playbackSpeed` are shared (a newly linked Sound takes the video's source and looping and
    -- gives its volume and speed); playing, stopping and seeking either one acts on both.
    local sound = link(self)
    if sound then
        local memory = rawget(self, '_mirror')
        mirror(self, sound, memory, 'source')
        mirror(self, sound, memory, 'looped')
        mirror(self, sound, memory, 'volume', true)
        mirror(self, sound, memory, 'playbackSpeed', true)
        rawset(sound, '_playing', self.playing == true)
        if rawget(self, '_loaded') ~= self.source then
            load(self, ui) -- the Sound changed the source
        end
    end
    local current = player(self)
    if not current then
        return
    end
    -- Only a video with an audio track plays sound, whatever Sound is linked.
    local track = current.audio
    if track and track.attach and track.node ~= sound then
        track:attach(sound)
        current:rebindAudio()
    end
    if
        track
        and track.node
        and track.node._live
        and track.node._live.queue.epoch ~= track.epoch
    then
        -- Someone else cleared the queue (the Sound's voice was released by hand): the audio
        -- clock restarted, so restart the audio from the current picture time.
        current:rebindAudio()
    end
    current.loop = self.looped == true
    if current.volume ~= self.volume then
        current:setVolume(self.volume)
    end
    if current.speed ~= self.playbackSpeed then
        current:setSpeed(self.playbackSpeed)
    end
    -- Not drawn for a moment (hidden, off screen, behind another UI): playback holds still.
    local seen = now - (rawget(self, '_drawnAt') or now) < 0.25
    local want = self.playing == true and seen
    if want ~= self._wantPlay then
        self._wantPlay = want
        if want then
            current:play()
        else
            current:pause()
        end
    end
    current:update(dt)
    self._animating = current.state == 'playing'
end

-- Draws the background and the current video frame, and registers the video for decoding.
function Class:drawSelf(ui)
    Class.base.drawSelf(self, ui)
    rawset(self, '_drawnAt', katsa.timer.getTime())
    ui._videos = ui._videos or {}
    ui._videos[self] = true
    self:tickVideo(ui)
    local w, h = self._width, self._height
    if w <= 0 or h <= 0 then
        return
    end
    local g = katsa.graphics
    local current = player(self)
    local image = current and current.image
    if not image then
        if rawget(self, '_failure') or current and current.state == 'error' then
            -- A video that cannot play shows the engine's diagnostic checker, like a missing image.
            g.push('all')
            g.setColor(1, 1, 1, 1)
            local missing = ui.resources:image(nil)
            local iw, ih = missing:getDimensions()
            g.draw(missing, self._x, self._y, 0, w / iw, h / ih)
            g.pop()
        end
        return
    end
    local iw, ih = image:getDimensions()
    local style = require('source.engine.ui.style')
    local color = style.color(self, 'image')
    g.push('all')
    g.setColor(color[1], color[2], color[3], style.alpha(self, 'image'))
    local mode = self.fitMode
    if mode == 'Crop' then
        local _, _, dw, dh = ImageDraw.rect(mode, w, h, iw, ih)
        local vw, vh = w / dw * iw, h / dh * ih
        self._quad = self._quad or self:own(g.newQuad(0, 0, iw, ih, iw, ih))
        self._quad:setViewport((iw - vw) * 0.5, (ih - vh) * 0.5, vw, vh, iw, ih)
        g.draw(image, self._quad, self._x, self._y, 0, w / vw, h / vh)
    else
        local x, y, dw, dh = ImageDraw.rect(mode == 'Stretch' and 'Stretch' or 'Fit', w, h, iw, ih)
        g.draw(image, self._x + x, self._y + y, 0, dw / iw, dh / ih)
    end
    g.pop()
end

return Class
