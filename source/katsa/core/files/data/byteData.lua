-- Byte buffer with the ByteData surface used by the engine.

local ffi = require('ffi')

local M = {}

local ByteData = {}
ByteData.__index = ByteData

-- Creates a byte buffer from a string or from a size in bytes (zero filled).
function M.newByteData(source)
    local size = type(source) == 'number' and source or #source
    local buffer = ffi.new('uint8_t[?]', size)
    if type(source) == 'string' then
        ffi.copy(buffer, source, size)
    end
    return setmetatable({ _buffer = buffer, _size = size }, ByteData)
end

function ByteData:getSize()
    return self._size
end

function ByteData:getPointer()
    return self._buffer
end

function ByteData:getFFIPointer()
    return self._buffer
end

function ByteData:getString()
    return ffi.string(self._buffer, self._size)
end

function ByteData:clone()
    return M.newByteData(self:getString())
end

function ByteData:release()
    return true
end

function ByteData:type()
    return 'ByteData'
end

function ByteData:typeOf(name)
    return name == 'ByteData' or name == 'Data' or name == 'Object'
end

return M
