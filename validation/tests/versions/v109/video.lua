-- Video playback: FFmpeg decoder, worker thread, frame ring, audio clock. Skipped without FFmpeg.
local Module = {}

local function pump(player, seconds, until_)
    local deadline = katsa.timer.getTime() + seconds
    local last = katsa.timer.getTime()
    while katsa.timer.getTime() < deadline do
        local now = katsa.timer.getTime()
        player:update(now - last)
        last = now
        if until_ and until_() then
            return true
        end
        katsa.timer.sleep(0.004)
    end
    return until_ == nil
end

-- Plays `path` through a Player: size, sound, first frame, finish, seek, release.
local function play(self, label, path)
    local Player = require('source.engine.video.player')
    local function check(ok, text)
        self:check(ok, label .. ': ' .. text)
    end
    local finished = 0
    local player, message = Player.new({
        path = path,
        autoplay = true,
        onFinished = function()
            finished = finished + 1
        end,
    })
    check(player ~= nil, 'A video player opens the file: ' .. tostring(message))
    if not player then
        return
    end
    pump(player, 5, function()
        return player.state ~= 'loading'
    end)
    check(player.width == 160 and player.height == 90, 'The player reports the video size')
    check(math.abs(player.duration - 1.5) < 0.1 and player.hasAudio, 'Duration and audio are found')
    pump(player, 1, function()
        return (player.frameCount or 0) > 0
    end)
    local canvas = katsa.graphics.newCanvas(160, 90)
    katsa.graphics.push('all')
    katsa.graphics.setCanvas(canvas)
    katsa.graphics.clear(0, 0, 0, 1)
    katsa.graphics.draw(player.image, 0, 0)
    katsa.graphics.setCanvas()
    katsa.graphics.pop()
    local pixels = canvas:newImageData()
    local r, g, b = pixels:getPixel(80, 45)
    pixels:release()
    canvas:release()
    check(r + g + b > 0.05, 'The first frame is on the GPU image')
    local ended = pump(player, 6, function()
        return player.state == 'finished'
    end)
    check(ended and finished == 1, 'Playback finishes once and reports it')
    check((player.frameCount or 0) >= 20, 'Most of the frames were shown')
    player:seek(0.5)
    pump(player, 2, function()
        return not player.seeking
    end)
    pump(player, 1, function()
        return (player.shown or 0) > 0.3
    end)
    check((player.shown or 0) >= 0.3, 'Seeking shows a frame from the new position')
    player:release()
    check(player.state == 'released', 'Releasing stops the worker')
end

-- The generic extension store: entries by kind, replaced by name, order kept.
function Module.extensions(self)
    local Extensions = require('source.engine.plugins.extensions')
    Extensions.add('testKind', 'a', { value = 1 }, 'p')
    Extensions.add('testKind', 'b', { value = 2 }, 'p')
    Extensions.add('testKind', 'a', { value = 3 }, 'p')
    local list = Extensions.list('testKind')
    self:check(
        #list == 2 and list[1].name == 'a' and list[1].spec.value == 3 and list[2].name == 'b',
        'Extensions keep order and replace an entry by name'
    )
    self:check(#Extensions.list('unknownKind') == 0, 'An unknown kind lists nothing')
end

-- A queue source that ran dry (OpenAL leaves it stopped) is restarted by the next audio only
-- while it is meant to run: the queue asks the driver to start it (`start`) unless it is paused.
function Module.underrun(self)
    local Audio = katsa.audio
    local previous = Audio.getDriver()
    local starts = {}
    local driver = setmetatable({
        queue = function(_, _, _, _, _, start)
            starts[#starts + 1] = start
        end,
    }, { __index = require('source.katsa.audio.nullDriver') })
    Audio.setDriver(driver)
    local source = Audio.newQueueSource(8000, 1)
    source.autoplay = false
    local pcm = require('ffi').new('int16_t[4]')
    source:queue(pcm, 4)
    source:resume()
    source:queue(pcm, 4)
    source:pause()
    source:queue(pcm, 4)
    source:release()
    Audio.setDriver(previous)
    self:check(starts[1] == false, 'A paused queue source stays silent when audio is queued')
    self:check(
        starts[2] == true,
        'A resumed queue source that ran dry is played again by the next audio'
    )
    self:check(starts[3] == false, 'A paused queue source is not restarted by queued audio')
end

-- The per-frame window size cache is kept per window: pointing platform calls at an extra window
-- (events, size queries) must not leave its size behind for the main window (UI scaled 5x).
function Module.windowSize(self)
    local extra = katsa.window.create(200, 120, { title = 'Size cache' })
    local platform = katsa.platform
    local mainWidth = platform:getRawMode()
    platform:target(extra._record.raw)
    local otherWidth = platform:getRawMode() -- the extra window's own size
    platform:target(platform.mainWindow)
    self:check(otherWidth == 200, 'A call pointed at an extra window reads that window')
    self:check(
        platform:getRawMode() == mainWidth,
        'The main window size survives pointing calls at another window'
    )
    extra:close()
end

-- The picture keeps moving when the audio clock stops (the sound ran dry or ended early).
function Module.clock(self)
    local Player = require('source.engine.video.player')
    local playing = true
    local audio = {
        getPlayedSeconds = function()
            return 2
        end,
        isPlaying = function()
            return playing
        end,
    }
    local player = { audio = audio, audioRunning = true, audioBase = 0.5, wall = 9 }
    self:check(
        Player.getTime(player) == 2.5,
        'The audio clock is the master while the source plays'
    )
    playing = false
    player.wall = 3.1
    self:check(
        Player.getTime(player) == 3.1,
        'A source that is not playing hands the clock to the wall clock'
    )
end

-- The sound is decoded on its own handle, so it runs ahead of the pictures (in the file the audio
-- pages trail the pictures) and a seek restarts it at the target time.
function Module.audioAhead(self)
    local Theora = require('source.engine.video.decoders.theora')
    local decoder = Theora.open('validation/tests/fixtures/video/test.ogv')
    if not decoder or not decoder.audioHandle then
        self:check(
            decoder ~= nil and not decoder.hasAudio,
            'A file without sound has no audio handle'
        )
        return
    end
    local frames, first = 0, nil
    local function sink(time, _, count)
        first = first or time
        frames = frames + count
    end
    local PADDING = require('source.engine.video.decoder').PADDING
    local pts = decoder:readFrame(
        require('ffi').new('uint8_t[?]', decoder.width * decoder.height * 4 + PADDING),
        nil
    )
    decoder:feedAudio(sink, pts + 1.5)
    self:check(
        frames / decoder.sampleRate >= math.min(1.5, decoder.duration),
        'Sound is decoded 1.5 s ahead of the first picture'
    )
    decoder:seek(1)
    frames, first = 0, nil
    decoder:feedAudio(sink, 2)
    self:check(first ~= nil and first >= 0.99, 'After a seek the sound starts at the target time')
    decoder:close()
end

-- The Controls window shows the translated text of nodes that have a `textKey`, although those
-- nodes are hidden (never drawn) once their panel is mirrored.
function Module.shownText(self)
    local shown = require('source.plugins.tools.imgui.controlPanels').shown
    local Localization = require('source.engine.localization')
    local original = Localization.get
    Localization.get = function()
        return {
            resolve = function(_, node)
                return 'T:' .. node.textKey
            end,
        }
    end
    local ok, keyed = pcall(shown, { textKey = 'lab.more', text = '' })
    Localization.get = original
    self:check(
        ok and keyed == 'T:lab.more',
        'A node with a textKey shows its resolved text in the Controls window'
    )
    self:check(shown({ text = 'Plain' }) == 'Plain', 'A node without a textKey shows its own text')
end

function Module.run(self)
    Module.extensions(self)
    Module.shownText(self)
    Module.audioAhead(self)
    Module.clock(self)
    Module.underrun(self)
    Module.windowSize(self)
    local Player = require('source.engine.video.player')
    if not Player.isSupported() then
        print('SKIP video: worker threads are not available')
        return
    end
    play(self, 'Ogg Theora', 'validation/tests/fixtures/video/test.ogv')
    -- Without the plugin only .ogv plays, and the player says how to get the rest.
    local webm = 'validation/tests/fixtures/video/test.webm'
    local _, reason = Player.new({ path = webm })
    self:check(
        reason and reason:find('plugin', 1, true),
        'A format without a registered decoder says a decoder plugin is needed'
    )
    -- Activating the plugin in a world adds its entry to the player's extension point.
    local World = require('source.engine.world.world')
    local world = World.new(self.manager.resources:scope())
    require('source.engine.plugins').activate(world, { 'ffmpeg' })
    local plugin = require('source.plugins.media.ffmpeg')
    self:check(
        require('source.engine.plugins.extensions').get('videoDecoder', 'ffmpeg'),
        'The ffmpeg plugin adds its videoDecoder extension'
    )
    if plugin.available() then
        play(self, 'WebM (FFmpeg plugin)', webm)
    else
        print('SKIP WebM video: ' .. tostring(plugin.reason()))
    end
    Module.ffmpegRecording(self, plugin)
    world:release()
    Module.node(self)
    Module.sound(self)
    Module.failed(self)
end

-- With the plugin active, scene:record writes .webm, .mp4, .mkv and .mov through FFmpeg: every
-- picture and the sound come back from the plugin's decoder. The width (52: rows of 208 bytes)
-- makes swscale write past the picture; it must stay inside Decoder.PADDING (it wrote 32 bytes
-- past the player's frame ring and the test buffers, which corrupted the heap).
function Module.ffmpegRecording(self, plugin)
    local Encoder = require('source.engine.video.encoder')
    local PADDING = require('source.engine.video.decoder').PADDING
    local w, h = 52, 30
    self:check(
        require('source.engine.plugins.extensions').get('videoEncoder', 'ffmpeg'),
        'The ffmpeg plugin adds its videoEncoder extension'
    )
    if not plugin.available() then
        local plan, reason = Encoder.plan('clip.webm')
        self:check(plan == nil and reason:find('webm'), 'Without FFmpeg .webm cannot be recorded')
        print('SKIP WebM recording: ' .. tostring(plugin.reason()))
        return
    end
    local ffi = require('ffi')
    local Decoder = require('source.plugins.media.ffmpeg.decoder')
    katsa.filesystem.createDirectory('test-capture')
    for _, format in ipairs({ 'webm', 'mp4', 'mkv' }) do
        local path = katsa.filesystem.getSaveDirectory() .. '/test-capture/clip.' .. format
        local plan = Encoder.plan(path)
        local encoder, message = Encoder.open(path, {
            width = w,
            height = h,
            fps = 25,
            audio = { rate = 48000, channels = 2 },
        }, plan)
        self:check(encoder ~= nil, 'FFmpeg records .' .. format .. ': ' .. tostring(message))
        if encoder then
            local rgba = ffi.new('uint8_t[?]', w * h * 4, 200)
            local pcm = ffi.new('int16_t[?]', 1920 * 2)
            for _ = 1, 25 do
                encoder:frame(rgba, w * 4, false)
                encoder:audio(pcm, 1920)
            end
            self:check(encoder:close() == true, 'The .' .. format .. ' file is written')
            local decoder = assert(Decoder.open(path, { library = plan.library }))
            -- A guard after the padding shows a write past it.
            local bytes = decoder.width * decoder.height * 4
            local out = ffi.new('uint8_t[?]', bytes + PADDING + 64)
            ffi.fill(out + bytes + PADDING, 64, 0xAB)
            local frames, sound = 0, 0
            while
                decoder:readFrame(out, function(_, _, count)
                    sound = sound + count
                end)
            do
                frames = frames + 1
            end
            decoder:close()
            local clean = true
            for i = 0, 63 do
                clean = clean and out[bytes + PADDING + i] == 0xAB
            end
            self:check(clean, 'The .' .. format .. ' decoder writes nothing past Decoder.PADDING')
            self:check(
                frames == 25 and math.abs(sound - 48000) < 2048,
                ('The .%s recording plays back: %d frames, %d sound frames'):format(
                    format,
                    frames,
                    sound
                )
            )
        end
    end
end

-- The video's sound plays through the Sound node in `sound` (its volume and speed are one setting
-- with the video's); without one the video is silent.
function Module.sound(self)
    local World = require('source.engine.world.world')
    local world = World.new(self.manager.resources:scope())
    world.audio = self.manager.audio:scope(self.manager.resources:scope())
    local ui = world:create('World2D', { width = 160, height = 90 })
    local sound = world:create('Sound', { volume = 0.5 })
    local video = ui:create('VideoFrame', {
        size = { 0, 160, 0, 90 },
        source = 'validation/tests/fixtures/video/test.ogv',
        playing = true,
        looped = true, -- the 1.5 s clip must not end while a slow machine runs the checks
        sound = sound,
    }, ui.content)
    local quiet = ui:create('VideoFrame', {
        size = { 0, 160, 0, 90 },
        source = 'validation/tests/fixtures/video/test.ogv',
        playing = true,
        looped = true,
    }, ui.content)
    local canvas = katsa.graphics.newCanvas(160, 90)
    local function frame()
        ui:update(0.016, 0.016)
        katsa.graphics.push('all')
        katsa.graphics.setCanvas({ canvas, stencil = true })
        ui:draw()
        katsa.graphics.setCanvas()
        katsa.graphics.pop()
    end
    -- The Sound's voice comes back a few frames after play() (the decoder thread feeds it), so a
    -- state that depends on it is awaited instead of read after one frame.
    local function settled(condition)
        local limit = katsa.timer.getTime() + 3
        while not condition() and katsa.timer.getTime() < limit do
            frame()
            katsa.timer.sleep(0.004)
        end
        return condition()
    end
    local deadline = katsa.timer.getTime() + 5
    local function quietTrack()
        local player = rawget(quiet, '_player')
        return player and player.audio
    end
    while katsa.timer.getTime() < deadline and not (sound._live and quietTrack()) do
        frame()
        katsa.timer.sleep(0.004)
    end
    self:check(sound._live ~= nil, 'The Sound in `sound` receives the video audio queue')
    local track = quietTrack()
    self:check(track ~= nil and track.node == nil, 'A video without `sound` has no audio output')
    frame()
    self:check(video.volume == 0.5, 'The video takes the volume of its Sound')
    sound.volume = 0.25
    frame()
    self:check(video.volume == 0.25, 'Changing the Sound volume changes the video volume')
    video.volume = 0.75
    frame()
    self:check(sound.volume == 0.75, 'Changing the video volume changes the Sound volume')
    video.playbackSpeed = 2
    settled(function()
        return sound.playbackSpeed == 2
    end)
    self:check(
        video.playbackSpeed == 2 and sound.playbackSpeed == 2,
        'Setting VideoFrame.playbackSpeed moves the Sound with it'
    )
    sound.playbackSpeed = 1.5
    frame()
    self:check(
        video.playbackSpeed == 1.5,
        'Changing the Sound playbackSpeed changes the video speed'
    )
    -- The video and its Sound are linked: playing, stopping, seeking and looping act on both.
    self:check(sound.source == video.source, 'The linked Sound shows the source of the video')
    sound.looped = true
    frame()
    self:check(video.looped == true, 'Changing the Sound looped changes the video looped')
    video.looped = false
    frame()
    self:check(sound.looped == false, 'Changing the video looped changes the Sound looped')
    local queue = sound._live.queue
    sound:pause()
    frame()
    self:check(
        video.playing == false and sound.playing == false,
        'Pausing the Sound pauses the video'
    )
    sound:play()
    frame()
    self:check(video.playing == true and sound.playing == true, 'Playing the Sound plays the video')
    sound.time = 0.5
    frame()
    self:check(
        math.abs(video.time - 0.5) < 0.2 and math.abs(sound.time - video.time) < 1e-6,
        'Seeking the Sound seeks the video'
    )
    sound:stop()
    frame()
    self:check(
        video.playing == false and video.time < 0.2 and sound._live and sound._live.queue == queue,
        'Stopping the Sound stops the video and keeps the audio queue'
    )
    video:play()
    self:check(
        settled(function()
            return sound.playing == true
        end),
        'Playing the video plays the Sound'
    )
    -- A real audio device is needed to see the voice come back (the silent driver has no clock).
    if type(queue.epoch) == 'number' then
        local resumed = katsa.timer.getTime() + 3
        while katsa.timer.getTime() < resumed and not sound._voice do
            frame()
            katsa.timer.sleep(0.004)
        end
        self:check(
            sound._voice ~= nil and sound._voice.sources[1] == queue,
            'The video plays through the same queue again after the Sound was stopped'
        )
    end
    -- Pointing `sound` at another Sound (or none) moves the audio.
    local other = world:create('Sound', {})
    video.sound = other
    frame()
    self:check(other._live ~= nil and sound._live == nil, 'Changing `sound` moves the audio queue')
    video.sound = nil
    frame()
    self:check(other._live == nil, 'Clearing `sound` silences the video')
    video:destroy()
    quiet:destroy()
    canvas:release()
    -- A Sound is a Node3D that shares the playback properties of VideoFrame.
    local plain = world:create('Sound', { source = '', time = 2, playbackSpeed = 1.25 })
    self:check(plain:isA('Node3D'), 'A Sound is a Node3D')
    self:check(plain.playbackSpeed == 1.25, 'A Sound keeps its authored playbackSpeed')
    self:check(
        plain.time == 2 and plain.duration == 0,
        'An unloaded Sound keeps its time and has no duration'
    )
    world:release()
end

-- The VideoFrame node on a screen UI: loads, plays through the UI update, draws, reports state.
function Module.node(self)
    local Node = require('source.engine.nodes')
    local Resources = require('source.engine.core.resources')
    local UI = require('source.engine.ui')
    local ui = UI.new(160, 90, Resources.new(require('validation.tests.fixtures.manifest')))
    ui.parent = Node.new('World3D', {})
    local finished = 0
    local video = ui:create('VideoFrame', {
        size = { 0, 160, 0, 90 },
        source = 'validation/tests/fixtures/video/test.ogv',
        playing = true,
        fitMode = 'Stretch',
    }, ui.content)
    video.finished:connect(function()
        finished = finished + 1
    end)
    local canvas = katsa.graphics.newCanvas(160, 90)
    local last, lit = katsa.timer.getTime(), false
    local deadline = katsa.timer.getTime() + 8
    while katsa.timer.getTime() < deadline and finished == 0 do
        local now = katsa.timer.getTime()
        ui:update(now - last, now - last)
        last = now
        katsa.graphics.push('all')
        katsa.graphics.setCanvas({ canvas, stencil = true })
        katsa.graphics.clear(0, 0, 0, 1)
        ui:draw()
        katsa.graphics.setCanvas()
        katsa.graphics.pop()
        if not lit and video.time > 0.3 then
            local pixels = canvas:newImageData()
            local r, g, b = pixels:getPixel(80, 45)
            pixels:release()
            lit = r + g + b > 0.05
        end
        katsa.timer.sleep(0.004)
    end
    self:check(lit, 'A VideoFrame draws the playing video')
    self:check(finished == 1 and video.playing == false, 'A VideoFrame emits finished and stops')
    self:check(math.abs(video.duration - 1.5) < 0.1, 'A VideoFrame reports the duration')
    video:destroy()
    canvas:release()
    ui:release()
end

-- A video that cannot load shows the engine's diagnostic checker and keeps its Sound silent.
function Module.failed(self)
    local World = require('source.engine.world.world')
    local world = World.new(self.manager.resources:scope())
    world.audio = self.manager.audio:scope(self.manager.resources:scope())
    local ui = world:create('World2D', { width = 64, height = 64 })
    local sound = world:create('Sound', {})
    local video = ui:create('VideoFrame', {
        size = { 0, 64, 0, 64 },
        source = 'validation/tests/fixtures/video/missing.ogv',
        playing = true,
        sound = sound,
    }, ui.content)
    local canvas = katsa.graphics.newCanvas(64, 64)
    katsa.graphics.push('all')
    katsa.graphics.setCanvas({ canvas, stencil = true })
    katsa.graphics.clear(0, 1, 0, 1)
    ui:update(0.016, 0.016)
    ui:update(0.016, 0.016)
    ui:draw()
    katsa.graphics.setCanvas()
    katsa.graphics.pop()
    self:check(rawget(video, '_failure') ~= nil, 'A missing video file reports a failure')
    self:check(
        sound._live == nil and sound._voice == nil,
        'A Sound linked to a failed video stays silent'
    )
    sound:play()
    self:check(
        sound._voice == nil and video.playing == true,
        'Sound:play drives the video, not its own source'
    )
    local data = canvas:newImageData()
    local seen = {}
    for y = 0, 63, 4 do
        for x = 0, 63, 4 do
            local r, g, b = data:getPixel(x, y)
            seen[(r > 0.5 and 'r' or 'k') .. (g > 0.5 and 'g' or 'k') .. (b > 0.5 and 'b' or 'k')] =
                true
        end
    end
    self:check(not seen.kgk and not seen.krk, 'A failed video is covered by the checker texture')
    world:release()
end

return Module
