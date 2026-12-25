-- Video recording engine: the recorder copies each frame into a ring in shared memory and an
-- encoder thread (video/recordWorker.lua: the built-in Theora encoder or one a plugin registered)
-- encodes it, so encoding does not stall the game. Sound goes to the thread as messages.
--
--   local recorder, message = Recorder.new({ path = '/real/path/clip.ogv', width = 1280,
--       height = 720, fps = 30, quality = 0.75, audio = { rate = 48000, channels = 2 } })
--   recorder:frame(imageData)          -- RGBA8, width x height, top row first
--   recorder:audio(pcm, frames)        -- interleaved int16
--   recorder:update()                  -- every frame: notices a failed encoder
--   local ok, message = recorder:finish()
--
-- Frames are never dropped: when the encoder falls behind by a whole ring, `frame` waits for it.
-- `path` is a real file path (see Recorder.savePath).
local ffi = require('ffi')
local Encoder = require('./encoder')
local VideoThread = require('./thread')

local Recorder = {}
Recorder.__index = Recorder

local MAX_RING_BYTES = 64 * 1024 * 1024
local FINISH_TIMEOUT = 30 -- seconds the encoder may take to write what is left

-- The real path of `name` in the save directory (creating its folder), for a recording.
function Recorder.savePath(name)
    local folder = name:match('^(.*)/[^/]*$')
    if folder then
        katsa.filesystem.createDirectory(folder)
    end
    return katsa.filesystem.getSaveDirectory() .. '/' .. name
end

function Recorder.new(options)
    if not (katsa.thread and katsa.thread.isSupported()) then
        return nil, 'Worker threads are not available'
    end
    local plan, reason = Encoder.plan(options.path)
    if not plan then
        return nil, reason
    end
    local SharedArray = katsa.thread.SharedArray
    local frameBytes = options.width * options.height * 4
    local slots = math.max(2, math.min(8, math.floor(MAX_RING_BYTES / frameBytes)))
    local self = setmetatable({
        path = options.path,
        width = options.width,
        height = options.height,
        channels = options.audio and options.audio.channels,
        slots = slots,
        frameBytes = frameBytes,
        control = SharedArray.new('int32_t', 4),
        frames = SharedArray.new('uint8_t', slots * frameBytes),
        written = 0,
    }, Recorder)
    self.thread =
        VideoThread.spawn('recorder', 'source/engine/video/recordWorker.lua', Encoder.modules())
    self.thread.onError = function(text)
        self.error = self.error or text
    end
    self.thread:request('open', {
        path = options.path,
        plan = plan,
        control = self.control:getHandle(),
        frames = self.frames:getHandle(),
        slots = slots,
        frameBytes = frameBytes,
        settings = {
            width = options.width,
            height = options.height,
            fps = options.fps,
            quality = options.quality,
            bitrate = options.bitrate,
            keyframeInterval = options.keyframeInterval,
            audio = options.audio,
        },
    }, function(good, reply)
        if not good or type(reply) == 'table' then
            self.error = self.error or (good and reply.error or tostring(reply))
        end
    end)
    return self
end

-- Adds the next picture (an ImageData of the recording's size).
function Recorder:frame(image)
    assert(
        image:getWidth() == self.width and image:getHeight() == self.height,
        'A recorded frame must keep the size of the recording'
    )
    local control = self.control
    -- The ring is full: wait for the encoder (unless it failed, then frames are dropped anyway).
    while self.written - control:load(1) >= self.slots and control:load(2) == 0 do
        if not self.thread:isAlive() then
            return
        end
        katsa.timer.sleep(0.001)
    end
    local slot = self.written % self.slots
    ffi.copy(self.frames.data + slot * self.frameBytes, image:getPointer(), self.frameBytes)
    self.written = self.written + 1
    control:store(0, self.written)
end

-- Adds `frames` frames of interleaved int16 sound (at `pcm`).
function Recorder:audio(pcm, frames)
    if self.channels and frames > 0 then
        self.thread:send('audio', {
            pcm = ffi.string(pcm, frames * self.channels * 2),
            frames = frames,
        })
    end
end

function Recorder:update()
    if self.thread then
        self.thread:poll()
    end
end

-- Ends the recording: waits for the encoder to write what is left and close the file.
-- Returns true, or false and the reason.
function Recorder:finish()
    local finished, message = false, nil
    self.thread:request('finish', nil, function(good, reply)
        finished = true
        message = not good and tostring(reply) or type(reply) == 'table' and reply.error or nil
    end)
    local deadline = katsa.timer.getTime() + FINISH_TIMEOUT
    while not finished and self.thread:isAlive() and katsa.timer.getTime() < deadline do
        self.thread:poll()
        katsa.timer.sleep(0.001)
    end
    self.thread:poll()
    if not finished then
        message = 'The video encoder did not finish'
    end
    message = self.error or message
    self:release()
    return message == nil, message
end

-- Stops the thread without finishing the file (finish calls it).
function Recorder:release()
    if self.thread then
        self.thread:stop(200)
        self.thread:destroy()
        self.thread = nil
        self.control:release()
        self.frames:release()
    end
end

return Recorder
