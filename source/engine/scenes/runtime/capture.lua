local Describe = require('../../core.util.describe')
-- Screenshots and video recordings of a scene, optionally of some layer groups only.
--
--   scene:capture({ file = 'shots/now.png' })                    -- what the scene draws
--   scene:capture({ layers = { 'Default' }, done = function(imageData) end })
--   local recording = scene:record({ file = 'clips/run.ogv', fps = 30, audio = { volume = 0.8 } })
--   recording:stop()                                              -- true, or false and why
--
-- A capture draws the scene again, after the frame, into a canvas of the window's size: the 3D
-- view (through the scene camera, or `camera`) and the screen UI, with nothing the engine adds
-- on top (console, stats, editor). `layers` lists layer groups: 3D objects and screen UI nodes of
-- other groups are left out (a UI node hidden this way hides its children), so a HUD in a group of
-- its own is left out of a clip by naming the other groups. The sky and post effects belong to the
-- camera's view; `camera = false` draws no 3D view at all (the screen UI alone), another Camera3D
-- node views the world from there. `size = { w, h }` scales the picture.
--
-- A recording takes `fps` pictures per second of real time and, with `audio`, the sound the game
-- plays (rendered at the same pace, so the two stay together however slow the frames are; the
-- sound card is unaffected, `audio.volume` scales the recorded mix only). Files go to the save
-- directory; `.ogv` records everywhere, other formats need an encoder plugin (ffmpeg: .webm, .mp4,
-- .mkv). Encoding runs on a worker thread.
local LayerPass = require('../../graphics.pipeline.layerPass')
local Renderer = require('../../graphics.pipeline.renderer')

-- Loaded by the first recording or screenshot file: a scene that never records pays nothing.
local function recorder()
    return require('source.engine.video.recorder')
end

local Capture = {}

local Recording = {}
Recording.__index = Recording

-- What a capture draws: the layer mask (nil for all), the camera and the output size.
local function viewOf(host, options)
    local world = host.world
    local mask = options.layers and LayerPass.mask(world, options.layers, 'capture layers')
    if options.layers then
        if not mask then
            error('A capture needs at least one layer group, got ' .. Describe.value(mask))
        end
    end
    if options.size then
        local w, h = options.size[1], options.size[2]
        assert(
            type(w) == 'number' and type(h) == 'number' and w >= 1 and h >= 1,
            'A capture size is { width, height } in pixels'
        )
    end
    return { mask = mask, camera = options.camera, size = options.size }
end

-- The canvas a capture draws into, `w` x `h` pixels at `density` pixels per unit, kept by the scene
-- between captures of the same size.
local function canvasOf(host, key, w, h, density)
    density = density or 1
    local canvas = host[key]
    if
        not canvas
        or canvas:getPixelWidth() ~= w
        or canvas:getPixelHeight() ~= h
        or canvas:getDPIScale() ~= density
    then
        if canvas then
            host.resources:releaseOwned(canvas)
        end
        canvas = host.resources:own(
            katsa.graphics.newCanvas(w / density, h / density, { dpiscale = density })
        )
        host[key] = canvas
    end
    return canvas
end

-- The 3D view of `view` drawn by the capture renderer, or nil without a camera.
local function drawWorld(host, view, w, h)
    local world = host.world
    local camera = view.camera
    if camera == nil then
        camera = world.activeCamera
    end
    if not camera then
        return nil
    end
    local renderer = host._captureRenderer
    if not renderer then
        renderer = Renderer.new(host.resources)
        host._captureRenderer = renderer
        -- The proxy narrows the camera's layers. Through the scene camera it shares the matrices
        -- the frame was drawn with (recomputing would move a camera that follows its target);
        -- another camera is updated for the capture's size.
        host._captureProxy = setmetatable({}, {})
    end
    local proxy = host._captureProxy
    getmetatable(proxy).__index = camera
    proxy.layers = view.mask
    proxy.update = camera == world.activeCamera and function() end or nil
    renderer.targetWidth, renderer.targetHeight = w, h
    return LayerPass.drawAside(renderer, world, proxy, host.time.elapsed)
end

-- Draws `view` and returns its picture as ImageData (top row first).
local function drawView(host, view)
    local g = katsa.graphics
    local w, h = g.getPixelDimensions()
    -- At the window's density, as the screen: the UI (and its Shader2D effects) draws in window
    -- units exactly as it does on screen.
    local canvas = canvasOf(host, '_captureCanvas', w, h, g.getDPIScale())
    local uw, uh = canvas:getDimensions()
    local picture = drawWorld(host, view, w, h)
    local ui = host._ui
    g.push('all')
    g.origin()
    g.setCanvas(canvas)
    local clear = host.clearColor or { 0.03, 0.04, 0.06, 1 }
    g.clear(clear[1], clear[2], clear[3], 1)
    g.setColor(1, 1, 1, 1)
    if picture then
        -- Draw scales are in the picture's own units (pixels / its density): the 3D picture is
        -- rendered at renderDensity, so its pixel size is not the window's.
        g.draw(picture, 0, 0, 0, uw / picture:getWidth(), uh / picture:getHeight())
    end
    ui.captureMask = view.mask
    ui:invalidatePaint()
    ui:draw()
    ui.captureMask = nil
    ui:invalidatePaint()
    g.pop()
    local size = view.size
    if size and (size[1] ~= w or size[2] ~= h) then
        local scaled = canvasOf(host, '_captureScaled', size[1], size[2])
        g.push('all')
        g.origin()
        g.setCanvas(scaled)
        g.clear(0, 0, 0, 1)
        g.setColor(1, 1, 1, 1)
        g.draw(canvas, 0, 0, 0, size[1] / uw, size[2] / uh)
        g.pop()
        canvas = scaled
    end
    return canvas:newImageData()
end

-- Screenshot of the next drawn frame. options: file (a PNG in the save directory) or
-- done(imageData), plus layers, camera, size (see the top of this file).
local function capture(host, options)
    if not (type(options) == 'table') then
        error('scene:capture takes a table of options, got ' .. Describe.value(options))
    end
    assert(
        type(options.file) == 'string' or type(options.done) == 'function',
        'scene:capture needs a file name or a done function'
    )
    host._captures = host._captures or {}
    host._captures[#host._captures + 1] = { view = viewOf(host, options), options = options }
end

local function deliver(request, image)
    local options = request.options
    if options.file then
        -- A save-directory path: the file system creates its folders.
        image:encode('png', options.file)
    end
    if options.done then
        options.done(image)
    end
end

-- Starts a recording. options: file (required; its extension picks the format), fps (30),
-- quality (0..1, 0.75), bitrate (bits per second, instead of quality), audio (true or
-- { volume, rate, channels }), layers, camera, size, done(ok, message) when the file is written.
local function record(host, options)
    assert(type(options) == 'table' and type(options.file) == 'string', 'scene:record needs a file')
    assert(not host._recording, 'This scene is already recording')
    local fps = options.fps or 30
    if not (type(fps) == 'number' and fps > 0 and fps <= 240) then
        error('Recording fps must be 1 to 240, got ' .. Describe.value(fps))
    end
    local view = viewOf(host, options)
    local w, h = katsa.graphics.getPixelDimensions()
    if view.size then
        w, h = view.size[1], view.size[2]
    end
    local audio = options.audio
    if audio == true then
        audio = {}
    end
    local sound, reason
    if audio then
        sound, reason = katsa.audio.startCapture({
            rate = audio.rate or 48000,
            channels = audio.channels or 2,
            volume = audio.volume or 1,
        })
        if not sound then
            return nil, 'Cannot record the sound: ' .. reason
        end
    end
    local Recorder = recorder()
    local encoder, problem = Recorder.new({
        path = Recorder.savePath(options.file),
        width = w,
        height = h,
        fps = fps,
        quality = options.quality,
        bitrate = options.bitrate,
        audio = sound and { rate = sound.rate, channels = sound.channels, quality = audio.quality },
    })
    if not encoder then
        if sound then
            sound:stop()
        end
        return nil, problem
    end
    local recording = setmetatable({
        host = host,
        view = view,
        recorder = encoder,
        sound = sound,
        interval = 1 / fps,
        due = 0, -- seconds of real time not yet covered by a picture
        soundDue = 0, -- sound frames owed, with the fraction carried between frames
        done = options.done,
    }, Recording)
    host._recording = recording
    return recording
end

-- Takes this frame's share of pictures and sound.
function Recording:frame(dt)
    local host = self.host
    self.recorder:update()
    if self.sound then
        self.soundDue = self.soundDue + dt * self.sound.rate
        local frames = math.floor(self.soundDue)
        self.soundDue = self.soundDue - frames
        if frames > 0 then
            self.recorder:audio(self.sound:read(frames), frames)
        end
    end
    -- The first frame always gives a picture; afterwards one per interval of real time, the
    -- same picture again when a frame took longer than an interval.
    self.due = self.due + dt
    if self.picture and self.due < self.interval then
        return
    end
    if self.picture then
        self.picture:release()
    end
    self.picture = drawView(host, self.view)
    repeat
        self.recorder:frame(self.picture)
        self.due = math.max(0, self.due - self.interval)
    until self.due < self.interval
end

-- Changes the volume of the recorded sound (the sound card keeps its own).
function Recording:setVolume(volume)
    if self.sound then
        self.sound:setVolume(volume)
    end
end

-- Ends the recording and writes the file; returns true, or false and the reason.
function Recording:stop()
    local host = self.host
    if host._recording ~= self then
        return self.result, self.message
    end
    host._recording = nil
    if self.sound then
        self.sound:stop()
    end
    if self.picture then
        self.picture:release()
    end
    self.result, self.message = self.recorder:finish()
    if self.done then
        self.done(self.result, self.message)
    end
    return self.result, self.message
end

function Capture.install(Host)
    Host.capture = capture
    Host.record = record

    -- The recording in progress, or nil.
    function Host:getRecording()
        return self._recording
    end

    -- After the scene drew its frame: pending screenshots and the recording's share.
    function Host:drawCaptures()
        local requests = self._captures
        if requests then
            self._captures = nil
            for _, request in ipairs(requests) do
                deliver(request, drawView(self, request.view))
            end
        end
        if self._recording then
            self._recording:frame(katsa.timer.getDelta())
        end
    end

    -- Scene release: a recording still running is written out, capture objects are freed.
    function Host:releaseCaptures()
        if self._recording then
            self._recording:stop()
        end
        if self._captureRenderer then
            self._captureRenderer:release()
            self._captureRenderer = nil
        end
    end
end

return Capture
