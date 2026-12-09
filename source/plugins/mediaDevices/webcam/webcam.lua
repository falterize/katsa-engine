-- An open webcam: frames arrive as RGBA ImageData; an optional texture follows the latest frame.
--
--   local cam = Devices.openWebcam({ width = 640, height = 480, fps = 30 })
--   cam:start()
--   -- every frame:
--   if cam:update() then ... cam:getImage() ... end
local ffi = require('ffi')

local Webcam = {}
Webcam.__index = Webcam

-- `source` is what Devices.openWebcam resolved: { backend, id, capture }.
function Webcam.new(devices, source, options)
    local width, height = source.capture:size()
    return setmetatable({
        devices = devices,
        source = source,
        options = options,
        data = katsa.image.newImageData(width, height),
        mirror = options.mirror == true,
        frames = 0,
        fps = 0,
        window = { time = nil, frames = 0 },
    }, Webcam)
end

function Webcam:getDevice()
    return self.source.id
end

-- The size the camera really delivers (it may differ from the one asked for).
function Webcam:getSize()
    return self.data:getDimensions()
end

function Webcam:isOpen()
    return self.source.capture ~= nil
end

function Webcam:isRunning()
    return self.source.capture ~= nil and self.source.capture.running == true
end

function Webcam:start()
    if self.source.capture then
        self.source.capture:start()
    end
end

function Webcam:stop()
    if self.source.capture then
        self.source.capture:stop()
    end
end

-- Pulls the newest frame, if the camera has one. Returns true when the picture changed.
function Webcam:update()
    local capture = self.source.capture
    if not capture or not capture:grab(self.data) then
        return false
    end
    self.frames = self.frames + 1
    if self.mirror then
        self:flipHorizontally()
    end
    if self.image then
        self.image:replacePixels(self.data)
    end
    local window, now = self.window, katsa.timer.getTime()
    window.time = window.time or now
    window.frames = window.frames + 1
    if now - window.time >= 1 then
        self.fps = window.frames / (now - window.time)
        window.time, window.frames = now, 0
    end
    return true
end

-- Turns the picture left to right in place (what `mirror` does to every frame).
function Webcam:flipHorizontally()
    local pixels = ffi.cast('uint32_t*', self.data:getPointer())
    local width, height = self.data:getDimensions()
    for y = 0, height - 1 do
        local row = pixels + y * width
        for x = 0, math.floor(width / 2) - 1 do
            row[x], row[width - 1 - x] = row[width - 1 - x], row[x]
        end
    end
end

-- The latest frame as ImageData (RGBA, the camera's size). The same object every time: copy it
-- to keep a picture.
function Webcam:getImageData()
    return self.data
end

-- The latest frame as a texture that follows the camera (created on first use, so a server
-- without graphics never makes one).
function Webcam:getImage()
    if not self.image then
        self.image = katsa.graphics.newImage(self.data)
    end
    return self.image
end

-- Frames received so far and the measured frames per second.
function Webcam:getFrameCount()
    return self.frames
end

function Webcam:getFPS()
    return self.fps
end

-- Moves the webcam to another device (nil or 'Default' for the first one). Keeps the running
-- state and the requested size. Returns true, or false and a reason; on failure the old device
-- stays.
function Webcam:setDevice(name)
    local source, reason = self.devices.resolveWebcam(name, self.options)
    if not source then
        return false, reason
    end
    local running = self:isRunning()
    self:close()
    self.source = source
    local width, height = source.capture:size()
    if width ~= self.data:getWidth() or height ~= self.data:getHeight() then
        self.data = katsa.image.newImageData(width, height)
        self.image = nil
    end
    if running then
        self:start()
    end
    return true
end

function Webcam:close()
    local capture = self.source.capture
    if capture then
        capture:close()
        self.source.capture = nil
    end
    if self.image then
        self.image:release()
        self.image = nil
    end
end

return Webcam
