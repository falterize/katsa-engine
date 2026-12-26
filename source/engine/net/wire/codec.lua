local Describe = require('../../core.util.describe')
-- Binary codec for network messages. A Writer appends typed values; a Reader reads them back in
-- the same order. Integers are little-endian. Generic values (`value`) carry a one-byte tag so
-- RPC arguments can be any mix of nil, booleans, numbers, strings and nested tables.
local ffi = require('ffi')
local bit = require('bit')

local Codec = {}

-- What a reader raises for data that does not follow the wire format. A receiver tells it apart
-- from a bug in game code (see guard.lua): only the former is the sender's fault.
local ProtocolError = {}
ProtocolError.__index = ProtocolError
ProtocolError.__tostring = function(self)
    return self.message
end

function Codec.protocolError(message)
    error(setmetatable({ message = message }, ProtocolError), 0)
end

function Codec.isProtocolError(value)
    return getmetatable(value) == ProtocolError
end

local scratch = ffi.new('uint8_t[8]')
local f32 = ffi.cast('float*', scratch)
local f64 = ffi.cast('double*', scratch)

local Writer = {}
Writer.__index = Writer

function Codec.writer()
    return setmetatable({ parts = {}, count = 0 }, Writer)
end

local function push(self, text)
    self.count = self.count + 1
    self.parts[self.count] = text
end

-- A value that does not fit is an error on the sending side: cut to its low bits it would arrive
-- as another number (a 300 entry list as 44).
local function fits(value, limit, what)
    if type(value) ~= 'number' or value % 1 ~= 0 or value < 0 or value > limit then
        error(
            what .. ' must be a whole number from 0 to ' .. limit .. ', got ' .. tostring(value),
            3
        )
    end
end

function Writer:u8(value)
    fits(value, 255, 'A u8 value')
    push(self, string.char(value))
end

function Writer:u16(value)
    fits(value, 65535, 'A u16 value')
    push(self, string.char(bit.band(value, 255), bit.rshift(value, 8)))
end

function Writer:u32(value)
    push(
        self,
        string.char(
            bit.band(value, 255),
            bit.band(bit.rshift(value, 8), 255),
            bit.band(bit.rshift(value, 16), 255),
            bit.band(bit.rshift(value, 24), 255)
        )
    )
end

function Writer:i32(value)
    self:u32(value)
end

function Writer:f32(value)
    f32[0] = value
    push(self, ffi.string(scratch, 4))
end

function Writer:f64(value)
    f64[0] = value
    push(self, ffi.string(scratch, 8))
end

function Writer:bool(value)
    self:u8(value and 1 or 0)
end

function Writer:string(value)
    if not (#value <= 65535) then
        error('A network string is at most 65535 bytes, got ' .. #value .. ' items')
    end
    self:u16(#value)
    push(self, value)
end

-- Angle in degrees, quantized to 16 bits over a full turn (a value just under 360 wraps to 0).
function Writer:angle(value)
    self:u16(math.floor((value % 360) / 360 * 65536 + 0.5) % 65536)
end

local TAGS = { nil_ = 0, false_ = 1, true_ = 2, number = 3, string = 4, array = 5, map = 6 }

local function isArray(value)
    local count = 0
    for _ in pairs(value) do
        count = count + 1
    end
    return count == #value
end

function Writer:value(value)
    local kind = type(value)
    if value == nil then
        self:u8(TAGS.nil_)
    elseif value == false then
        self:u8(TAGS.false_)
    elseif value == true then
        self:u8(TAGS.true_)
    elseif kind == 'number' then
        self:u8(TAGS.number)
        self:f64(value)
    elseif kind == 'string' then
        self:u8(TAGS.string)
        self:string(value)
    elseif kind == 'table' then
        if isArray(value) then
            self:u8(TAGS.array)
            self:u16(#value)
            for index = 1, #value do
                self:value(value[index])
            end
        else
            self:u8(TAGS.map)
            local keys = {}
            for key in pairs(value) do
                if not (type(key) == 'string') then
                    error('Network tables may only use string keys, got ' .. Describe.value(key))
                end
                keys[#keys + 1] = key
            end
            table.sort(keys)
            self:u16(#keys)
            for _, key in ipairs(keys) do
                self:string(key)
                self:value(value[key])
            end
        end
    else
        error('Cannot send a ' .. kind .. ' over the network')
    end
end

-- A list of values with an explicit count (preserves nils).
function Writer:values(list, count)
    if not (count <= 255) then
        error('At most 255 values cross the network in one call, got ' .. Describe.value(count))
    end
    self:u8(count)
    for index = 1, count do
        self:value(list[index])
    end
end

function Writer:finish()
    return table.concat(self.parts)
end

local Reader = {}
Reader.__index = Reader

function Codec.reader(data)
    return setmetatable({ data = data, position = 1 }, Reader)
end

local function take(self, size)
    local position = self.position
    if position + size - 1 > #self.data then
        Codec.protocolError('Network message is truncated')
    end
    self.position = position + size
    return position
end

function Reader:u8()
    return self.data:byte(take(self, 1))
end

function Reader:u16()
    local p = take(self, 2)
    local a, b = self.data:byte(p, p + 1)
    return a + b * 256
end

function Reader:u32()
    local p = take(self, 4)
    local a, b, c, d = self.data:byte(p, p + 3)
    return a + b * 256 + c * 65536 + d * 16777216
end

function Reader:i32()
    return bit.tobit(self:u32())
end

function Reader:f32()
    local p = take(self, 4)
    ffi.copy(scratch, self.data:sub(p, p + 3), 4)
    return f32[0]
end

function Reader:f64()
    local p = take(self, 8)
    ffi.copy(scratch, self.data:sub(p, p + 7), 8)
    return f64[0]
end

function Reader:bool()
    return self:u8() ~= 0
end

function Reader:string()
    local size = self:u16()
    local p = take(self, size)
    return self.data:sub(p, p + size - 1)
end

function Reader:angle()
    return self:u16() / 65536 * 360
end

-- Nesting limit of one value. A packet is untrusted: without it a few kilobytes of nested
-- arrays would recurse until the Lua stack overflows.
local MAX_DEPTH = 32

function Reader:value(depth)
    depth = (depth or 0) + 1
    if depth > MAX_DEPTH then
        Codec.protocolError('Network value is nested too deeply')
    end
    local tag = self:u8()
    if tag == TAGS.nil_ then
        return nil
    elseif tag == TAGS.false_ then
        return false
    elseif tag == TAGS.true_ then
        return true
    elseif tag == TAGS.number then
        return self:f64()
    elseif tag == TAGS.string then
        return self:string()
    elseif tag == TAGS.array then
        local list = {}
        for index = 1, self:u16() do
            list[index] = self:value(depth)
        end
        return list
    elseif tag == TAGS.map then
        local map = {}
        for _ = 1, self:u16() do
            local key = self:string()
            map[key] = self:value(depth)
        end
        return map
    end
    Codec.protocolError('Unknown network value tag ' .. tostring(tag))
end

function Reader:values()
    local count = self:u8()
    local list = {}
    for index = 1, count do
        list[index] = self:value()
    end
    return list, count
end

function Reader:remaining()
    return #self.data - self.position + 1
end

return Codec
