-- Mesh vertex array objects: one per shader layout, bound lazily and kept in a small cache.
local ffi = require('ffi')
local Core = require('source.katsa.graphics.gl.core')

local builtinLocation = { VertexPosition = 0, VertexTexCoord = 1, VertexColor = 2 }

local Methods = {}

local glTypes
-- A mesh keeps up to MAX_VAOS vertex arrays it has not drawn with lately; the ones drawn in this or
-- the last frame are always kept. One geometry shared by many instanced batches is drawn with one
-- vertex array per batch and pass (each batch attaches its own instance buffer): with a fixed cap
-- every frame dropped and rebuilt them all. LIMIT is the backstop for draws that never present.
local MAX_VAOS = 8
local LIMIT = 256
local weakKeys = { __mode = 'k' }

-- Frees the vertex array objects of this mesh (they hold pointers into buffers that are going
-- away, or no longer match the mesh's attributes).
local function dropVertexArrays(self)
    local list = self._res.vaos
    if list and #list > 0 then
        Core.deleteVertexArrays(list)
        self._res.vaos = {}
    end
    self._vaos, self._vaoCount = setmetatable({}, weakKeys), 0
end

-- Frees the vertex arrays this mesh drew with in neither this frame nor the last one.
local function dropStale(self)
    local recent = Core.presentedFrames - 1
    local list = self._res.vaos
    local stale = {}
    for _, byKey in pairs(self._vaos) do
        for key, entry in pairs(byKey) do
            if entry.frame < recent then
                byKey[key] = nil
                stale[entry.vao] = true
            end
        end
    end
    if not next(stale) then
        return
    end
    local ids, kept = {}, 0
    for _, vao in ipairs(list) do
        if stale[vao] then
            ids[#ids + 1] = vao
        else
            kept = kept + 1
            list[kept] = vao
        end
    end
    for i = #list, kept + 1, -1 do
        list[i] = nil
    end
    Core.deleteVertexArrays(ids)
    self._vaoCount = self._vaoCount - #ids
end

-- Builds the vertex array object for (this mesh, shader): pointers, enables, divisors and the
-- index buffer are recorded once and a draw only binds it. `generic` lists the locations that
-- have no data and get a constant value on every draw (that value is context state, not VAO state).
local function buildVertexArray(self, shader)
    local gl, E = Core.gl, Core.enum
    glTypes = glTypes or { float = E.FLOAT, byte = E.UNSIGNED_BYTE, unorm16 = E.UNSIGNED_SHORT }
    local id = ffi.new('GLuint[1]')
    gl.glGenVertexArrays(1, id)
    local vao = id[0]
    local list = self._res.vaos
    if not list then
        list = {}
        self._res.vaos = list
    end
    list[#list + 1] = vao
    Core.bindVAO(vao)
    local generic = {}
    local function bind(location, owner, attribute, step)
        gl.glBindBuffer(E.ARRAY_BUFFER, owner._buffer)
        local normalized = attribute.kind ~= 'float' and 1 or 0
        local offset = ffi.cast('void*', attribute.offset)
        gl.glVertexAttribPointer(
            location,
            attribute.count,
            glTypes[attribute.kind],
            normalized,
            owner._stride,
            offset
        )
        gl.glEnableVertexAttribArray(location)
        gl.glVertexAttribDivisor(location, step == 'perinstance' and 1 or 0)
    end
    local function attach(name, location)
        if self._disabled[name] then
            return false
        end
        local attached = self._attached[name]
        if attached then
            bind(location, attached.mesh, attached.attribute, attached.step)
            return true
        end
        local own = self._layout[name]
        if own then
            bind(location, self, own, 'pervertex')
            return true
        end
        return false
    end
    for name, location in pairs(builtinLocation) do
        if not attach(name, location) then
            if name == 'VertexColor' then
                generic[#generic + 1] = { 2, 1, 1, 1, 1 }
            elseif name == 'VertexTexCoord' then
                generic[#generic + 1] = { 1, 0, 0, 0, 1 }
            else
                generic[#generic + 1] = { 0, 0, 0, 0, 1 }
            end
        end
    end
    for name, location in pairs(shader._attributeLocations) do
        if not attach(name, location) then
            generic[#generic + 1] = { location, 0, 0, 0, 1 }
        end
    end
    -- The element buffer binding belongs to the VAO (set here, not through Core's cache for the
    -- shared VAO).
    if self._indexBuffer then
        gl.glBindBuffer(E.ELEMENT_ARRAY_BUFFER, self._indexBuffer)
    end
    return { vao = vao, indexBuffer = self._indexBuffer, generic = generic }
end

-- Describes which data each attribute reads, so the same mesh and shader reuse a vertex array
-- object when instanced draws attach and detach their buffers again (a per-frame cycle).
local keyParts, disabledParts = {}, {}

local function attributeKey(self)
    local count = 0
    for name, attached in pairs(self._attached) do
        -- The text of a part only changes with the attached mesh or step; keep it on the record.
        -- The mesh identity, not the GL buffer id: the driver hands a deleted id to the next buffer
        -- (a grown instance buffer), and a vertex array built for the old one would be reused.
        local identity = attached.mesh._identity
        if attached.partBuffer ~= identity or attached.partStep ~= attached.step then
            attached.part = name .. '=' .. identity .. ':' .. attached.step
            attached.partBuffer, attached.partStep = identity, attached.step
        end
        count = count + 1
        keyParts[count] = attached.part
    end
    for name in pairs(self._disabled) do
        local part = disabledParts[name]
        if not part then
            part = name .. '-'
            disabledParts[name] = part
        end
        count = count + 1
        keyParts[count] = part
    end
    for i = #keyParts, count + 1, -1 do
        keyParts[i] = nil
    end
    table.sort(keyParts)
    return table.concat(keyParts, ',')
end

-- Binds the vertex array object that points the shader's attribute locations at this mesh (or its
-- attached meshes), building it on first use or after the attributes changed.
function Methods:_bindAttributes(shader)
    local gl = Core.gl
    -- The 2D batch must point its attributes again after a mesh changed the context state.
    Core.batchAttributesValid = false
    local vaos = self._vaos
    if not vaos then
        vaos = setmetatable({}, weakKeys)
        self._vaos, self._vaoCount = vaos, 0
    end
    local key = self._vaoKey
    if not key then
        key = attributeKey(self)
        self._vaoKey = key
    end
    local byKey = vaos[shader]
    local entry = byKey and byKey[key]
    if entry and entry.indexBuffer ~= self._indexBuffer then
        dropVertexArrays(self)
        vaos, byKey, entry = self._vaos, nil, nil
    end
    if entry then
        Core.bindVAO(entry.vao)
    else
        if self._vaoCount >= MAX_VAOS then
            dropStale(self)
        end
        if self._vaoCount >= LIMIT then
            dropVertexArrays(self)
            vaos, byKey = self._vaos, nil
        end
        entry = buildVertexArray(self, shader)
        if not byKey then
            byKey = {}
            vaos[shader] = byKey
        end
        byKey[key] = entry
        self._vaoCount = self._vaoCount + 1
    end
    entry.frame = Core.presentedFrames
    local generic = entry.generic
    for i = 1, #generic do
        local g = generic[i]
        gl.glVertexAttrib4f(g[1], g[2], g[3], g[4], g[5])
    end
end

return Methods
