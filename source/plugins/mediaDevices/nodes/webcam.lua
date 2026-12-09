-- Webcam node: one camera as a node with a device dropdown and a picture. The scene needs
-- `plugins = { mediaDevices = true }`.
--
--   local cam = world:create('Webcam', { device = 'Default', width = 640, height = 480, active = true })
--   cam:getImage()                          -- texture that follows the camera (draw it, or use it as an image)
--   cam.status                              -- 'ready', 'stopped' or the reason it cannot be used
--
-- Changing `device`, `width`, `height` or `fps` reopens the camera.
local Plugins = require('source.engine.plugins')

local computed = {
    actualSize = {
        get = function(self)
            local cam = rawget(self, '_cam')
            if not cam then
                return { 0, 0 }
            end
            local width, height = cam:getSize()
            return { width, height }
        end,
    },
    measuredFps = {
        get = function(self)
            local cam = rawget(self, '_cam')
            return cam and cam:getFPS() or 0
        end,
    },
    status = {
        get = function(self)
            return rawget(self, '_status') or 'stopped'
        end,
    },
}

local Definition = {
    base = 'Node',
    computed = computed,
    properties = {
        device = {
            default = 'Default',
            options = function()
                return Plugins.require('mediaDevices').getWebcamNames()
            end,
            hint = 'Webcam to use. Default is the first one the system lists.',
        },
        width = { default = 640, min = 16, max = 4096, hint = 'Requested picture width in pixels.' },
        height = { default = 480, min = 16, max = 4096, hint = 'Requested picture height.' },
        fps = { default = 30, min = 1, max = 120, hint = 'Requested frames per second.' },
        mirror = {
            default = false,
            hint = 'Flip the picture left to right (a selfie view).',
        },
        active = { default = false, hint = 'Capture while this is on.' },
        actualSize = {
            readOnly = true,
            get = computed.actualSize.get,
            hint = 'The size the camera really delivers.',
        },
        measuredFps = {
            readOnly = true,
            get = computed.measuredFps.get,
            hint = 'Frames per second received over the last second.',
        },
        status = {
            readOnly = true,
            get = computed.status.get,
            hint = 'ready, stopped, or why the webcam cannot be used.',
        },
    },
}

function Definition.initialize(self)
    self:onDestroy(function()
        if self._cam then
            self._cam:close()
            self._cam = nil
        end
    end)
end

function Definition:getWebcam()
    return self._cam
end

-- The picture as a texture (nil until a webcam is open); `mirror` is already applied.
function Definition:getImage()
    return self._cam and self._cam:getImage() or nil
end

local function signature(self)
    return table.concat({ self.device, self.width, self.height, self.fps }, '|')
end

local function close(self)
    if self._cam then
        self._cam:close()
        self._cam = nil
    end
end

function Definition:update(dt)
    local Devices = Plugins.require('mediaDevices')
    Devices.update(dt)
    if not self.active then
        close(self)
        self._status = 'stopped'
        return
    end
    if self._cam and self._opened ~= signature(self) then
        close(self)
    end
    if not self._cam then
        self._retry = (self._retry or 0) - dt
        if self._retry > 0 then
            return
        end
        local cam, reason = Devices.openWebcam({
            device = self.device,
            width = self.width,
            height = self.height,
            fps = self.fps,
        })
        self._cam, self._status = cam, cam and 'ready' or reason
        self._opened = signature(self)
        if not cam then
            self._retry = 2
            return
        end
    end
    self._cam.mirror = self.mirror
    self._cam:start()
    self._cam:update()
end

return Definition
