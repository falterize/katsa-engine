-- What the engine is doing, for the native crash report (Android). A fault inside a native library
-- (the GPU driver, a physics library) kills the process before Lua can log anything; the host's
-- signal handler then prints these two lines next to the backtrace: the frame phase and the shader
-- GL worked with last. The host hands over two fixed buffers (katsa_host.breadcrumbs); without
-- them (desktop, tests) every call does nothing.
local ffi = require('ffi')

local Breadcrumbs = {}

local host = rawget(_G, 'katsa_host')
local buffers = host and host.breadcrumbs
local size = buffers and buffers.size or 0
local slots = {}
if buffers and size > 1 then
    for slot = 1, 2 do
        slots[slot] = ffi.cast('char*', buffers[slot])
    end
end
local current = {}

-- Writes `text` into a slot (1 frame phase, 2 shader). The buffer keeps its last byte NUL, so the
-- handler always reads a terminated string. Repeating the text already there costs nothing.
local function write(slot, text)
    local buffer = slots[slot]
    if not buffer or current[slot] == text then
        return
    end
    current[slot] = text
    local length = math.min(#text, size - 1)
    ffi.copy(buffer, text, length)
    buffer[length] = 0
end

function Breadcrumbs.phase(text)
    write(1, text)
end

function Breadcrumbs.shader(text)
    write(2, text)
end

-- True when the host provides the buffers.
function Breadcrumbs.available()
    return slots[1] ~= nil
end

return Breadcrumbs
