-- Mesh objects: interleaved vertex buffers with optional index map, attached attributes and
-- instancing.
local ffi = require('ffi')
local Core = require('source.katsa.graphics.gl.core')
local VertexArrays = require('./vertexArrays')

local Mesh = {}
local Methods = {}
Methods.__index = Methods
for name, method in pairs(VertexArrays) do
    Methods[name] = method
end

Mesh.defaultFormat = {
    { 'VertexPosition', 'float', 2 },
    { 'VertexTexCoord', 'float', 2 },
    { 'VertexColor', 'byte', 4 },
}

local drawModes = {
    fan = 'TRIANGLE_FAN',
    strip = 'TRIANGLE_STRIP',
    triangles = 'TRIANGLES',
    points = 'POINTS',
}
local usages = { stream = 'STREAM_DRAW', dynamic = 'DYNAMIC_DRAW', static = 'STATIC_DRAW' }

local function isFormat(value)
    return type(value) == 'table' and type(value[1]) == 'table' and type(value[1][1]) == 'string'
end

local function describe(format)
    local layout, offset = {}, 0
    for index, item in ipairs(format) do
        local name, kind, count = item[1], item[2], item[3]
        local size
        if kind == 'float' then
            size = 4 * count
        elseif kind == 'byte' then
            assert(count == 4, 'byte attributes must have 4 components')
            size = 4
        elseif kind == 'unorm16' then
            size = 2 * count
        else
            error('Unsupported vertex attribute type: ' .. tostring(kind))
        end
        layout[index] = { name = name, kind = kind, count = count, offset = offset, size = size }
        layout[name] = layout[index]
        offset = offset + size
    end
    return layout, offset
end

local function dataPointer(source)
    if type(source) == 'table' and source.getPointer and source.getSize then
        return source:getPointer(), source:getSize()
    end
end

-- A GL buffer id is reused by the driver after a buffer is deleted, so cached vertex arrays are
-- keyed by this number, which is never reused (see vertexArrays.lua).
local nextIdentity = 0

function Mesh.new(...)
    local args = { ... }
    local format = Mesh.defaultFormat
    if isFormat(args[1]) then
        format = table.remove(args, 1)
    end
    local vertices, mode, usage = args[1], args[2] or 'fan', args[3] or 'dynamic'
    if not drawModes[mode] then
        error('Invalid mesh draw mode: ' .. tostring(mode))
    end
    if not usages[usage] then
        error('Invalid mesh usage: ' .. tostring(usage))
    end
    local layout, stride = describe(format)
    local count
    if type(vertices) == 'number' then
        count = vertices
    elseif type(vertices) == 'table' then
        count = #vertices
    else
        local _, size = dataPointer(vertices)
        assert(size, 'Invalid vertex data')
        count = math.floor(size / stride)
    end
    assert(count > 0, 'Mesh must have at least one vertex')
    local gl, E = Core.gl, Core.enum
    local id = ffi.new('GLuint[1]')
    gl.glGenBuffers(1, id)
    local self = setmetatable({
        _format = format,
        _layout = layout,
        _stride = stride,
        _count = count,
        _mode = mode,
        _usage = usage,
        _data = ffi.new('uint8_t[?]', count * stride),
        _buffer = id[0],
        _identity = nextIdentity + 1,
        _attached = {},
        _disabled = {},
    }, Methods)
    nextIdentity = self._identity
    self._res = { buffers = { id[0] } }
    self._floats = ffi.cast('float*', self._data)
    Core.track(self, self._res)
    gl.glBindBuffer(E.ARRAY_BUFFER, self._buffer)
    gl.glBufferData(E.ARRAY_BUFFER, count * stride, nil, E[usages[usage]])
    if type(vertices) == 'table' then
        self:setVertices(vertices)
    elseif type(vertices) ~= 'number' then
        self:setVertices(vertices)
    else
        self:_upload(0, count)
    end
    return self
end

function Methods:_upload(first, count)
    local gl, E = Core.gl, Core.enum
    gl.glBindBuffer(E.ARRAY_BUFFER, self._buffer)
    gl.glBufferSubData(
        E.ARRAY_BUFFER,
        first * self._stride,
        count * self._stride,
        self._data + first * self._stride
    )
end

local function writeComponent(self, attribute, vertexBase, c, value)
    local kind = attribute.kind
    if kind == 'float' then
        self._floats[(vertexBase + attribute.offset) / 4 + c - 1] = value
    elseif kind == 'byte' then
        local v = math.floor(math.max(0, math.min(1, value)) * 255 + 0.5)
        self._data[vertexBase + attribute.offset + c - 1] = v
    else
        local p = ffi.cast('uint16_t*', self._data + vertexBase + attribute.offset)
        p[c - 1] = math.floor(math.max(0, math.min(1, value)) * 65535 + 0.5)
    end
end

function Methods:setVertex(index, ...)
    local row = ...
    if type(row) ~= 'table' then
        row = { ... }
    end
    if not (index >= 1 and index <= self._count) then
        error('Invalid vertex index: ' .. tostring(index))
    end
    local base, cursor = (index - 1) * self._stride, 1
    for _, attribute in ipairs(self._layout) do
        for c = 1, attribute.count do
            local value = row[cursor]
            if value == nil then
                value = (attribute.kind == 'byte' or attribute.name == 'VertexColor') and 1 or 0
            end
            writeComponent(self, attribute, base, c, value)
            cursor = cursor + 1
        end
    end
    self:_upload(index - 1, 1)
end

function Methods:setVertices(vertices, startvertex, count)
    startvertex = startvertex or 1
    local pointer, size = dataPointer(vertices)
    if pointer then
        local vertexCount = math.floor(size / self._stride)
        count = math.min(count or vertexCount, vertexCount)
        if not (startvertex - 1 + count <= self._count) then
            error(
                ('Writing %d vertices from %d overruns the mesh of %d vertices'):format(
                    count,
                    startvertex,
                    self._count
                )
            )
        end
        ffi.copy(self._data + (startvertex - 1) * self._stride, pointer, count * self._stride)
        self:_upload(startvertex - 1, count)
        return
    end
    count = count or #vertices
    assert(
        startvertex >= 1 and startvertex - 1 + count <= self._count,
        'Too many vertices for the mesh'
    )
    local layout, stride = self._layout, self._stride
    local floats, data = self._floats, self._data
    for i = 1, count do
        local row = vertices[i]
        local base, cursor = (startvertex - 2 + i) * stride, 1
        for _, attribute in ipairs(layout) do
            local kind = attribute.kind
            local fill = (kind == 'byte' or attribute.name == 'VertexColor') and 1 or 0
            if kind == 'float' then
                local at = (base + attribute.offset) / 4
                for c = 0, attribute.count - 1 do
                    local value = row[cursor]
                    floats[at + c] = value == nil and fill or value
                    cursor = cursor + 1
                end
            else
                for c = 1, attribute.count do
                    local value = row[cursor]
                    writeComponent(self, attribute, base, c, value == nil and fill or value)
                    cursor = cursor + 1
                end
            end
        end
    end
    self:_upload(startvertex - 1, count)
end

function Methods:getVertex(index)
    if not (index >= 1 and index <= self._count) then
        error('Invalid vertex index: ' .. tostring(index))
    end
    local out, base = {}, (index - 1) * self._stride
    for _, attribute in ipairs(self._layout) do
        for c = 1, attribute.count do
            if attribute.kind == 'float' then
                out[#out + 1] = self._floats[(base + attribute.offset) / 4 + c - 1]
            elseif attribute.kind == 'byte' then
                out[#out + 1] = self._data[base + attribute.offset + c - 1] / 255
            else
                out[#out + 1] = ffi.cast('uint16_t*', self._data + base + attribute.offset)[c - 1]
                    / 65535
            end
        end
    end
    return unpack(out)
end

function Methods:getVertexCount()
    return self._count
end

function Methods:getVertexFormat()
    return self._format
end

function Methods:getDrawMode()
    return self._mode
end

function Methods:setDrawMode(mode)
    if not drawModes[mode] then
        error('Invalid mesh draw mode: ' .. tostring(mode))
    end
    self._mode = mode
end

function Methods:setTexture(texture)
    self._texture = texture
end

function Methods:getTexture()
    return self._texture
end

-- Vertices are read when the mesh is drawn, so nothing is uploaded early; kept for API parity.
function Methods:flush() end

function Methods:setDrawRange(start, count)
    if start == nil then
        self._rangeStart, self._rangeCount = nil, nil
        return
    end
    if not (start >= 1 and count and count >= 1) then
        error(('Invalid draw range: start %s, count %s'):format(tostring(start), tostring(count)))
    end
    self._rangeStart, self._rangeCount = start, count
end

function Methods:getDrawRange()
    if self._rangeStart then
        return self._rangeStart, self._rangeCount
    end
end

function Methods:setVertexMap(...)
    local gl, E = Core.gl, Core.enum
    local first = ...
    if first == nil then
        self._indexCount, self._map = nil, nil
        return
    end
    local indices = first
    if type(first) == 'number' then
        indices = { ... }
    end
    local pointer, size = dataPointer(indices)
    local count, typeEnum, buffer
    if pointer then
        count = math.floor(size / 2)
        typeEnum = E.UNSIGNED_SHORT
        buffer = pointer
    else
        count = #indices
        local wide = self._count > 65535
        typeEnum = wide and E.UNSIGNED_INT or E.UNSIGNED_SHORT
        buffer = ffi.new(wide and 'uint32_t[?]' or 'uint16_t[?]', count)
        for i = 1, count do
            buffer[i - 1] = indices[i] - 1
        end
        self._map = indices
    end
    if not self._indexBuffer then
        local id = ffi.new('GLuint[1]')
        gl.glGenBuffers(1, id)
        self._indexBuffer = id[0]
        self._res.buffers[#self._res.buffers + 1] = id[0]
    end
    self._indexCount, self._indexType = count, typeEnum
    Core.bindElementBuffer(self._indexBuffer)
    gl.glBufferData(
        E.ELEMENT_ARRAY_BUFFER,
        count * (typeEnum == E.UNSIGNED_INT and 4 or 2),
        buffer,
        E.DYNAMIC_DRAW
    )
end

function Methods:getVertexMap()
    return self._map
end

function Methods:setAttributeEnabled(name, enabled)
    if not (self._layout[name] or self._attached[name]) then
        error('Mesh does not have an attribute named ' .. tostring(name))
    end
    self._disabled[name] = not enabled or nil
    self._vaoKey = nil
end

function Methods:isAttributeEnabled(name)
    if not (self._layout[name] or self._attached[name]) then
        error('Mesh does not have an attribute named ' .. tostring(name))
    end
    return not self._disabled[name]
end

function Methods:attachAttribute(name, other, step, attachName)
    step = step or 'pervertex'
    attachName = attachName or name
    -- Plain checks, not assert(cond, 'text' .. x): the message would be built on every call, and
    -- instanced draws attach and detach attributes hundreds of times per frame.
    if step ~= 'pervertex' and step ~= 'perinstance' then
        error('Invalid vertex attribute step: ' .. tostring(step), 0)
    end
    if other == self then
        error('Cannot attach an attribute of a mesh to itself', 0)
    end
    local attribute = other._layout[attachName]
    if not attribute then
        error(
            'The specified mesh does not have a vertex attribute named ' .. tostring(attachName),
            0
        )
    end
    local current = self._attached[name]
    if
        current
        and current.mesh == other
        and current.attribute == attribute
        and current.step == step
    then
        return
    end
    -- A detached record is kept per name and filled in again by the next attach.
    local spare = self._spare
    if not spare then
        spare = {}
        self._spare = spare
    end
    local entry = current or spare[name]
    if entry then
        spare[name] = nil
    else
        entry = {}
    end
    entry.mesh, entry.attribute, entry.step = other, attribute, step
    self._attached[name] = entry
    self._vaoKey = nil
end

function Methods:detachAttribute(name)
    local entry = self._attached[name]
    if entry then
        -- The record stays reachable only from the spare table, so it does not pin the other mesh.
        entry.mesh, entry.attribute = nil, nil
        local spare = self._spare
        if not spare then
            spare = {}
            self._spare = spare
        end
        spare[name] = entry
        self._attached[name] = nil
        self._vaoKey = nil
    end
    return entry ~= nil
end

function Methods:_draw(instances)
    local gl, E = Core.gl, Core.enum
    local mode = E[drawModes[self._mode]]
    local start, count = 0, self._count
    if self._indexCount then
        local size = self._indexType == E.UNSIGNED_INT and 4 or 2
        start, count = 0, self._indexCount
        if self._rangeStart then
            start = self._rangeStart - 1
            count = math.min(self._rangeCount, self._indexCount - start)
        end
        local offset = ffi.cast('void*', start * size)
        if instances and instances > 1 then
            gl.glDrawElementsInstanced(mode, count, self._indexType, offset, instances)
        else
            gl.glDrawElements(mode, count, self._indexType, offset)
        end
    else
        if self._rangeStart then
            start = self._rangeStart - 1
            count = math.min(self._rangeCount, self._count - start)
        end
        if instances and instances > 1 then
            gl.glDrawArraysInstanced(mode, start, count, instances)
        else
            gl.glDrawArrays(mode, start, count)
        end
    end
    return count
end

function Methods:release()
    return Core.release(self)
end

function Methods:type()
    return 'Mesh'
end

function Methods:typeOf(name)
    return name == 'Mesh' or name == 'Drawable' or name == 'Object'
end

return Mesh
