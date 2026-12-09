-- Webcam backend for Linux: Video4Linux2 through LuaJIT FFI (memory-mapped capture buffers,
-- YUYV frames converted to RGBA, Motion-JPEG frames decoded by the image decoder). 64-bit only,
-- because the ioctl numbers below encode the 64-bit struct sizes. Not available on other systems.
local ffi = require('ffi')
local bit = require('bit')

local V4L2 = { name = 'V4L2' }

local supported = ffi.os == 'Linux' and (ffi.arch == 'x64' or ffi.arch == 'arm64')

-- Declared on every system so the struct sizes can be checked; used on 64-bit Linux only.
pcall(
    ffi.cdef,
    [[
typedef struct { long tv_sec; long tv_usec; } katsa_v4l2_timeval;
typedef struct {
    uint8_t driver[16]; uint8_t card[32]; uint8_t bus_info[32];
    uint32_t version, capabilities, device_caps, reserved[3];
} katsa_v4l2_capability;
typedef struct {
    uint32_t type, pad;
    uint32_t width, height, pixelformat, field, bytesperline, sizeimage, colorspace, priv;
    uint32_t flags, enc, quantization, xfer;
    uint8_t raw[152];
} katsa_v4l2_format;
typedef struct { uint32_t count, type, memory, capabilities; uint8_t flags, reserved[3]; } katsa_v4l2_requestbuffers;
typedef struct {
    uint32_t index, type, bytesused, flags, field;
    katsa_v4l2_timeval timestamp;
    uint32_t timecode[4];
    uint32_t sequence, memory;
    union { uint32_t offset; unsigned long userptr; void* planes; int32_t fd; } m;
    uint32_t length, reserved2;
    union { int32_t request_fd; uint32_t reserved; } u;
} katsa_v4l2_buffer;
typedef struct {
    uint32_t type;
    uint32_t capability, capturemode, numerator, denominator, extendedmode, readbuffers, reserved[4];
    uint8_t raw[160];
} katsa_v4l2_streamparm;
]]
)
if supported then
    pcall(
        ffi.cdef,
        [[
int open(const char* path, int flags, int mode);
int close(int fd);
int ioctl(int fd, unsigned long request, void* argument);
void* mmap(void* address, size_t length, int protection, int flags, int fd, long offset);
int munmap(void* address, size_t length);
]]
    )
end

local C = ffi.C

-- ioctl numbers: _IOR/_IOW/_IOWR('V', n, size).
local QUERYCAP = 0x80685600
local S_FMT = 0xc0d05605
local REQBUFS = 0xc0145608
local QUERYBUF = 0xc0585609
local QBUF = 0xc058560f
local DQBUF = 0xc0585611
local STREAMON = 0x40045612
local STREAMOFF = 0x40045613
local S_PARM = 0xc0cc5616

local sizes = {
    ['katsa_v4l2_capability'] = 104,
    ['katsa_v4l2_format'] = 208,
    ['katsa_v4l2_requestbuffers'] = 20,
    ['katsa_v4l2_buffer'] = 88,
    ['katsa_v4l2_streamparm'] = 204,
}
-- The ioctl numbers above encode these sizes: a platform with another layout is unsupported.
V4L2.sizes = sizes
for name, size in pairs(sizes) do
    if ffi.sizeof(name) ~= size then
        supported = false
    end
end
V4L2.supported = supported

local O_RDWR, O_NONBLOCK = 2, 2048
local PROT_READ, MAP_SHARED = 1, 1
local EAGAIN = 11
local CAPTURE, MEMORY_MMAP = 1, 1
local YUYV = 0x56595559
local MJPG = 0x47504a4d
local CAP_VIDEO_CAPTURE, CAP_DEVICE_CAPS = 0x1, 0x80000000
local BUFFERS = 4

local function request(fd, number, argument)
    local result
    repeat
        result = C.ioctl(fd, number, argument)
    until result ~= -1 or ffi.errno() ~= 4 -- EINTR
    return result
end

-- Converts one YUYV frame (BT.601, limited range) to RGBA. `stride` is the bytes per line.
function V4L2.convertYUYV(source, stride, width, height, target)
    local function clamp(value)
        return value < 0 and 0 or (value > 255 and 255 or value)
    end
    for y = 0, height - 1 do
        local row = source + y * stride
        local out = target + y * width * 4
        for x = 0, width - 1, 2 do
            local y0, u, y1, v = row[x * 2], row[x * 2 + 1], row[x * 2 + 2], row[x * 2 + 3]
            local c0, c1, d, e = 298 * (y0 - 16), 298 * (y1 - 16), u - 128, v - 128
            local r, g, b = 409 * e + 128, -100 * d - 208 * e + 128, 516 * d + 128
            local at = x * 4
            out[at] = clamp(bit.arshift(c0 + r, 8))
            out[at + 1] = clamp(bit.arshift(c0 + g, 8))
            out[at + 2] = clamp(bit.arshift(c0 + b, 8))
            out[at + 3] = 255
            out[at + 4] = clamp(bit.arshift(c1 + r, 8))
            out[at + 5] = clamp(bit.arshift(c1 + g, 8))
            out[at + 6] = clamp(bit.arshift(c1 + b, 8))
            out[at + 7] = 255
        end
    end
end

-- Cameras are /dev/video0..31 devices that can capture.
function V4L2.list()
    local found = {}
    if not supported then
        return found
    end
    local capability = ffi.new('katsa_v4l2_capability')
    for index = 0, 31 do
        local path = '/dev/video' .. index
        local fd = C.open(path, O_RDWR + O_NONBLOCK, 0)
        if fd >= 0 then
            if request(fd, QUERYCAP, capability) == 0 then
                local caps = capability.capabilities
                if bit.band(caps, CAP_DEVICE_CAPS) ~= 0 then
                    caps = capability.device_caps
                end
                if bit.band(caps, CAP_VIDEO_CAPTURE) ~= 0 then
                    found[#found + 1] = {
                        id = path,
                        name = ffi.string(capability.card),
                    }
                end
            end
            C.close(fd)
        end
    end
    return found
end

local Capture = {}
Capture.__index = Capture

local function release(self)
    if self.mapped then
        for _, buffer in ipairs(self.mapped) do
            C.munmap(buffer.pointer, buffer.length)
        end
        self.mapped = nil
    end
    if self.fd then
        C.close(self.fd)
        self.fd = nil
    end
end

-- Opens a camera. Returns a capture or nil, reason.
function V4L2.open(path, width, height, fps)
    if not supported then
        return nil, 'webcams are not supported on this system'
    end
    local fd = C.open(path, O_RDWR + O_NONBLOCK, 0)
    if fd < 0 then
        return nil, 'the webcam could not be opened (is it in use, or is access to ' .. path
            .. ' denied?)'
    end
    local self = setmetatable({ fd = fd, running = false }, Capture)
    local format = ffi.new('katsa_v4l2_format')
    format.type = CAPTURE
    format.width, format.height, format.field = width, height, 0 -- field ANY
    for _, wanted in ipairs({ YUYV, MJPG }) do
        format.pixelformat = wanted
        if request(fd, S_FMT, format) == 0 and format.pixelformat == wanted then
            self.pixelformat = wanted
            break
        end
    end
    if not self.pixelformat then
        release(self)
        return nil, 'the webcam offers neither YUYV nor Motion-JPEG frames'
    end
    self.width, self.height, self.stride = format.width, format.height, format.bytesperline
    if fps and fps > 0 then
        local parm = ffi.new('katsa_v4l2_streamparm')
        parm.type = CAPTURE
        parm.numerator, parm.denominator = 1, fps
        request(fd, S_PARM, parm) -- a camera may refuse: it keeps its own rate
    end
    local buffers = ffi.new('katsa_v4l2_requestbuffers')
    buffers.count, buffers.type, buffers.memory = BUFFERS, CAPTURE, MEMORY_MMAP
    if request(fd, REQBUFS, buffers) ~= 0 or buffers.count < 2 then
        release(self)
        return nil, 'the webcam driver gave no capture buffers'
    end
    self.mapped = {}
    for index = 0, buffers.count - 1 do
        local buffer = ffi.new('katsa_v4l2_buffer')
        buffer.type, buffer.memory, buffer.index = CAPTURE, MEMORY_MMAP, index
        local pointer
        if request(fd, QUERYBUF, buffer) == 0 then
            pointer =
                C.mmap(nil, buffer.length, PROT_READ, MAP_SHARED, fd, buffer.m.offset)
        end
        if pointer == nil or pointer == ffi.cast('void*', -1) then
            release(self)
            return nil, 'the webcam buffers could not be mapped'
        end
        self.mapped[index + 1] = { pointer = pointer, length = buffer.length }
    end
    self.count = buffers.count
    return self
end

function Capture:size()
    return self.width, self.height
end

function Capture:start()
    if self.running or not self.fd then
        return
    end
    local buffer = ffi.new('katsa_v4l2_buffer')
    for index = 0, self.count - 1 do
        buffer.type, buffer.memory, buffer.index = CAPTURE, MEMORY_MMAP, index
        request(self.fd, QBUF, buffer)
    end
    local kind = ffi.new('int[1]', CAPTURE)
    self.running = request(self.fd, STREAMON, kind) == 0
end

function Capture:stop()
    if self.running then
        local kind = ffi.new('int[1]', CAPTURE)
        request(self.fd, STREAMOFF, kind)
        self.running = false
    end
end

-- Fills `data` (RGBA ImageData of the camera's size) with the newest frame, when there is one.
function Capture:grab(data)
    if not self.running then
        return false
    end
    local buffer = ffi.new('katsa_v4l2_buffer')
    local got = false
    -- Drain the queue so the picture is the newest one, not a backlog.
    while true do
        buffer.type, buffer.memory = CAPTURE, MEMORY_MMAP
        if request(self.fd, DQBUF, buffer) ~= 0 then
            if ffi.errno() ~= EAGAIN then
                self.running = false
            end
            break
        end
        if got then
            request(self.fd, QBUF, self.held)
        end
        self.held = ffi.new('katsa_v4l2_buffer')
        ffi.copy(self.held, buffer, ffi.sizeof(buffer))
        got = true
    end
    if not got then
        return false
    end
    local held = self.held
    local source = ffi.cast('uint8_t*', self.mapped[held.index + 1].pointer)
    if self.pixelformat == YUYV then
        V4L2.convertYUYV(source, self.stride, self.width, self.height, data:getPointer())
    else
        local ok, picture = pcall(katsa.image.newImageData, ffi.string(source, held.bytesused))
        if ok and picture:getWidth() == self.width and picture:getHeight() == self.height then
            ffi.copy(data:getPointer(), picture:getPointer(), data:getSize())
        else
            got = false
        end
    end
    request(self.fd, QBUF, held)
    return got
end

function Capture:close()
    self:stop()
    release(self)
end

return V4L2
