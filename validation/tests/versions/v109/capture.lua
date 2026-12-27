-- Recording: the built-in Ogg Theora/Vorbis encoder writes a file the built-in decoder plays back
-- (size, frame count, colours, sound), and scene:capture / scene:record draw only the layer
-- groups they name, the screen UI included.
local Application = require('game.runtime.application')
local Encoder = require('source.engine.video.encoder')
local TheoraDecoder = require('source.engine.video.decoders.theora')
local Module = {}

local function folder()
    katsa.filesystem.createDirectory('test-capture')
    return katsa.filesystem.getSaveDirectory() .. '/test-capture/'
end

-- Frames and sound of a decoded file: { frames, width, height, first = {r,g,b}, last, sound };
-- colours are read halfway down, a quarter across.
local function decode(path)
    local ffi = require('ffi')
    local decoder = assert(TheoraDecoder.open(path))
    local PADDING = require('source.engine.video.decoder').PADDING
    local rgba = ffi.new('uint8_t[?]', decoder.width * decoder.height * 4 + PADDING)
    local result = { frames = 0, width = decoder.width, height = decoder.height, sound = 0 }
    result.hasAudio, result.rate, result.channels =
        decoder.hasAudio, decoder.sampleRate, decoder.channels
    local center = (math.floor(decoder.height / 2) * decoder.width + math.floor(decoder.width / 4))
        * 4
    while
        decoder:readFrame(rgba, function(_, _, frames)
            result.sound = result.sound + frames
        end)
    do
        result.frames = result.frames + 1
        local colour = { rgba[center], rgba[center + 1], rgba[center + 2] }
        result.first = result.first or colour
        result.last = colour
    end
    if decoder.feedAudio then
        decoder:feedAudio(function(_, _, frames)
            result.sound = result.sound + frames
        end, math.huge)
    end
    decoder:close()
    return result
end

local function near(colour, r, g, b)
    return math.abs(colour[1] - r) < 24
        and math.abs(colour[2] - g) < 24
        and math.abs(colour[3] - b) < 24
end

function Module.encoder(self)
    local ffi = require('ffi')
    local path = folder() .. 'clip.ogv'
    -- An odd size, not a multiple of 16: the coded frame is padded and the picture cropped back.
    local w, h, rate = 67, 39, 22050
    local encoder, message = Encoder.open(path, {
        width = w,
        height = h,
        fps = 10,
        quality = 0.9,
        audio = { rate = rate, channels = 1 },
    }, Encoder.plan(path))
    self:check(encoder ~= nil, 'The built-in encoder opens a .ogv file: ' .. tostring(message))
    if not encoder then
        return
    end
    local rgba = ffi.new('uint8_t[?]', w * h * 4)
    local pcm = ffi.new('int16_t[?]', rate / 10)
    for i = 0, rate / 10 - 1 do
        pcm[i] = math.floor(math.sin(i / rate * 440 * 2 * math.pi) * 12000)
    end
    for frame = 1, 12 do
        local red = frame <= 6
        for p = 0, w * h - 1 do
            rgba[p * 4], rgba[p * 4 + 1], rgba[p * 4 + 2], rgba[p * 4 + 3] =
                red and 220 or 20, 30, red and 20 or 220, 255
        end
        encoder:frame(rgba, w * 4, false)
        encoder:audio(pcm, rate / 10)
    end
    self:check(encoder:close() == true, 'The encoder closes the file without an error')
    local clip = decode(path)
    self:check(clip.width == w and clip.height == h, 'The recorded picture keeps its odd size')
    self:check(clip.frames == 12, 'Every recorded frame plays back: ' .. clip.frames)
    self:check(
        clip.first and near(clip.first, 220, 30, 20) and near(clip.last, 20, 30, 220),
        'Recorded colours play back (red first, blue last)'
    )
    self:check(
        clip.hasAudio and clip.rate == rate and clip.channels == 1,
        'The recording carries its Vorbis sound track'
    )
    self:check(
        math.abs(clip.sound - rate * 1.2) < rate * 0.1,
        'The whole recorded sound plays back: ' .. clip.sound .. ' frames'
    )
    local missing, reason = Encoder.open('/no/such/folder/clip.ogv', {
        width = 16,
        height = 16,
        fps = 30,
    }, Encoder.plan('clip.ogv'))
    self:check(missing == nil and reason:find('cannot create'), 'An unwritable path is reported')
    self:check(Encoder.plan('clip.ogv') ~= nil, '.ogv records without a plugin')
    local plan, why = Encoder.plan('clip.xyz')
    self:check(plan == nil and why:find('%.xyz'), 'An unknown format is refused with its name')
end

function Module.capture(self)
    local scene = Application.new(self.manager, 'voxelWorld')
    scene:load()
    scene:update(1 / 60, 1 / 60)
    local world = scene.world
    world.layerGroups:add('CaptureHud')
    -- A HUD over the left half in a group of its own; a node of another group hides its children,
    -- so the HUD's CanvasGroup joins the group too.
    local content = scene._ui.content
    content.layerGroup = 'CaptureHud'
    local hud = scene._ui:create('Frame', {
        size = { 0.5, 0, 1, 0 },
        backgroundColor = { 1, 0, 0 },
        layerGroup = 'CaptureHud',
    }, scene._ui.content)
    local shots = {}
    scene:capture({
        done = function(image)
            shots.all = image
        end,
    })
    -- `camera = false` draws no 3D view at all (no sky either): the screen UI alone.
    scene:capture({
        layers = { 'CaptureHud' },
        camera = false,
        done = function(image)
            shots.hud = image
        end,
    })
    scene:capture({
        layers = { 'Default', 'Player' },
        size = { 64, 36 },
        file = 'test-capture/shots/world.png',
        done = function(image)
            shots.world = image
        end,
    })
    scene:draw()
    local saved = katsa.filesystem.getInfo('test-capture/shots/world.png')
    self:check(
        saved and saved.type == 'file' and saved.size > 0,
        'A capture with a file name writes the PNG at that path of the save directory'
    )
    local function pixel(image, fx, fy)
        local r, g, b =
            image:getPixel(math.floor(image:getWidth() * fx), math.floor(image:getHeight() * fy))
        return { r * 255, g * 255, b * 255 }
    end
    self:check(shots.all and shots.hud and shots.world, 'Every capture delivers its picture')
    if shots.all then
        self:check(near(pixel(shots.all, 0.25, 0.5), 255, 0, 0), 'A full capture shows the HUD')
        self:check(near(pixel(shots.hud, 0.25, 0.5), 255, 0, 0), 'A HUD-only capture shows the HUD')
        local clear = scene.clearColor or { 0.03, 0.04, 0.06 }
        self:check(
            near(pixel(shots.hud, 0.75, 0.5), clear[1] * 255, clear[2] * 255, clear[3] * 255),
            'A UI-only capture leaves the 3D view out'
        )
        self:check(
            shots.world:getWidth() == 64 and shots.world:getHeight() == 36,
            'A capture is scaled to its size'
        )
        self:check(
            not near(pixel(shots.world, 0.25, 0.5), 255, 0, 0),
            'A capture of the world groups leaves the HUD out'
        )
    end
    -- The 3D picture is rendered at renderDensity but always fills the capture: a coarse grid of
    -- average colours is the same at density 0.5, 1 and 2 (it was zoomed in or shrunk).
    local function grid(image)
        local cells, columns, rows = {}, 8, 4
        local cw, ch = image:getWidth() / columns, image:getHeight() / rows
        for cy = 0, rows - 1 do
            for cx = 0, columns - 1 do
                local sum = 0
                for sy = 0, 3 do
                    for sx = 0, 3 do
                        local r, g, b = image:getPixel(
                            math.floor((cx + (sx + 0.5) / 4) * cw),
                            math.floor((cy + (sy + 0.5) / 4) * ch)
                        )
                        sum = sum + r + g + b
                    end
                end
                cells[#cells + 1] = sum / 48
            end
        end
        return cells
    end
    local render = world.environment.render
    local density = render.renderDensity
    local pictures = {}
    for _, value in ipairs({ 1, 0.5, 2 }) do
        render.renderDensity = value
        scene:capture({
            layers = { 'Default', 'Player' },
            done = function(image)
                pictures[value] = grid(image)
            end,
        })
        scene:draw()
    end
    render.renderDensity = density
    local worst = 0
    for _, value in ipairs({ 0.5, 2 }) do
        for i, cell in ipairs(pictures[value] or {}) do
            worst = math.max(worst, math.abs(cell - pictures[1][i]))
        end
    end
    self:check(
        pictures[1] and pictures[0.5] and pictures[2] and worst < 0.08,
        ('A capture shows the whole 3D view at any renderDensity (worst cell %.3f)'):format(worst)
    )
    -- On a high-DPI window (a phone's UI scale of 2) the UI under a Shader2D on the World2D fills the
    -- capture as it fills the screen: it was drawn at half size into the top-left corner.
    local Platform = require('source.katsa.platform.sdl2')
    local uiScale = Platform.getUIScale
    Platform.getUIScale = function()
        return 2
    end
    local effect = scene._ui:create('Shader2D', {
        name = 'CaptureEffect',
        shaderPath = 'validation/tests/fixtures/shaders/identity.glsl',
    }, scene._ui)
    local scaled
    local ran, failure = pcall(function()
        scene:resize(katsa.graphics.getDimensions())
        scene:update(1 / 60, 1 / 60)
        scene:capture({
            layers = { 'CaptureHud' },
            camera = false,
            done = function(image)
                scaled = image
            end,
        })
        scene:draw()
    end)
    Platform.getUIScale = uiScale
    effect:destroy()
    scene:resize(katsa.graphics.getDimensions())
    scene:update(1 / 60, 1 / 60)
    self:check(
        ran
            and scaled
            and near(pixel(scaled, 0.1, 0.9), 255, 0, 0)
            and near(pixel(scaled, 0.45, 0.5), 255, 0, 0)
            and not near(pixel(scaled, 0.75, 0.5), 255, 0, 0),
        ('A capture at UI scale 2 shows the UI under a Shader2D at full size (%s; %s %s %s)'):format(
            tostring(failure),
            scaled and table.concat(pixel(scaled, 0.1, 0.9), ',') or '-',
            scaled and table.concat(pixel(scaled, 0.45, 0.5), ',') or '-',
            scaled and table.concat(pixel(scaled, 0.75, 0.5), ',') or '-'
        )
    )
    local ok, message = pcall(scene.capture, scene, { layers = { 'NoSuchGroup' }, done = print })
    self:check(
        not ok and tostring(message):find('NoSuchGroup'),
        'An unknown layer group is refused'
    )

    -- A recording: a picture on the first frame, then one per 1/fps of real time.
    local recording, problem = scene:record({ file = 'test-capture/scene.ogv', fps = 20 })
    self:check(recording ~= nil, 'A scene records to .ogv: ' .. tostring(problem))
    if recording then
        self:check(scene:getRecording() == recording, 'The scene knows its recording')
        self:check(
            not pcall(scene.record, scene, { file = 'test-capture/b.ogv' }),
            'A scene records one clip at a time'
        )
        recording:frame(0)
        recording:frame(0.25)
        local written, failure = recording:stop()
        self:check(written == true, 'Stopping a recording writes the file: ' .. tostring(failure))
        self:check(scene:getRecording() == nil, 'A stopped recording is gone from the scene')
        local clip = decode(folder() .. 'scene.ogv')
        local w, h = katsa.graphics.getPixelDimensions()
        self:check(clip.width == w and clip.height == h, 'A recording has the window size')
        self:check(clip.frames == 6, 'A recording takes one picture per interval: ' .. clip.frames)
        self:check(clip.first and near(clip.first, 255, 0, 0), 'A recording shows the HUD')
    end
    Module.recordSound(self, scene)
    Module.recordPlugin(self, scene)
    hud:destroy()
    content.layerGroup = 'Default'
    scene:release()
end

-- With an audio device the sound the game plays goes into the clip, at the recording's pace.
function Module.recordSound(self, scene)
    local recording, problem = scene:record({
        file = 'test-capture/sound.ogv',
        fps = 10,
        audio = { volume = 0.5, channels = 1, rate = 22050 },
    })
    if katsa.audio.getDriver().name ~= 'openal' then
        self:check(recording == nil and problem:find('sound'), 'Without a device sound is refused')
        return
    end
    self:check(recording ~= nil, 'A scene records with sound: ' .. tostring(problem))
    if not recording then
        return
    end
    recording:setVolume(1)
    for _ = 1, 10 do
        recording:frame(0.1)
    end
    self:check(recording:stop() == true, 'A recording with sound is written')
    local clip = decode(folder() .. 'sound.ogv')
    self:check(clip.hasAudio and clip.channels == 1, 'The clip carries the recorded sound')
    self:check(
        math.abs(clip.sound - 22050) < 22050 * 0.15,
        'One second of game time records one second of sound: ' .. clip.sound
    )
end

-- A plugin's encoder runs in the recorder thread like the built-in one (ffmpeg: .webm).
function Module.recordPlugin(self, scene)
    require('source.engine.plugins').activate(scene.world, { 'ffmpeg' })
    local plugin = require('source.plugins.media.ffmpeg')
    if not plugin.available() then
        print('SKIP scene:record to .webm: ' .. tostring(plugin.reason()))
        return
    end
    local recording, problem = scene:record({ file = 'test-capture/scene.webm', fps = 10 })
    self:check(recording ~= nil, 'A scene records to .webm with the plugin: ' .. tostring(problem))
    if not recording then
        return
    end
    for _ = 1, 4 do
        recording:frame(0.1)
    end
    local written, failure = recording:stop()
    self:check(written == true, 'The .webm recording is written: ' .. tostring(failure))
    local Decoder = require('source.plugins.media.ffmpeg.decoder')
    local decoder = Decoder.open(folder() .. 'scene.webm', {
        library = require('source.plugins.media.ffmpeg.binding.library').locate(),
    })
    local frames = 0
    if decoder then
        local out = require('ffi').new(
            'uint8_t[?]',
            decoder.width * decoder.height * 4 + require('source.engine.video.decoder').PADDING
        )
        while decoder:readFrame(out, function() end) do
            frames = frames + 1
        end
        decoder:close()
    end
    self:check(frames == 4, 'Every picture of the .webm recording plays back: ' .. frames)
end

function Module.run(self)
    Module.encoder(self)
    Module.capture(self)
end

return Module
