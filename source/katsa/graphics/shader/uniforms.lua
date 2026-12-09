-- Shader uniforms: converting Lua values and sending them to the program.
local ffi = require('ffi')
local Core = require('source.katsa.graphics.gl.core')

local scratch = ffi.new('float[?]', 16384)
local iscratch = ffi.new('GLint[?]', 4096)

local Methods = {}

local function toNumber(value, name)
    local kind = type(value)
    if kind == 'number' then
        return value
    elseif kind == 'boolean' then
        return value and 1 or 0
    end
    error(('Invalid value for uniform %s: expected number, got %s'):format(name, kind), 3)
end

-- Writes `values` (array of numbers or tables) into the scratch buffer; returns element count.
local function packComponents(entry, values, componentCount, buffer, transposeRows)
    local out, name = 0, entry.name
    local limit = entry.count
    for index = 1, math.min(#values, limit) do
        local v = values[index]
        if type(v) == 'table' then
            if #v < componentCount and entry.info[1] ~= 'matrix' then
                local message = 'Invalid number of components for uniform %s: expected %d, got %d'
                error(message:format(name, componentCount, #v), 3)
            end
            if entry.info[1] == 'matrix' and type(v[1]) == 'table' then
                -- nested rows -> flat row-major
                local dim = entry.info[3]
                for r = 1, dim do
                    for c = 1, dim do
                        buffer[out] = v[r][c]
                        out = out + 1
                    end
                end
            else
                for c = 1, componentCount do
                    buffer[out] = toNumber(v[c], name)
                    out = out + 1
                end
            end
        elseif componentCount == 1 then
            buffer[out] = toNumber(v, name)
            out = out + 1
        else
            error(
                ('Invalid value for uniform %s: expected a table with %d components'):format(
                    name,
                    componentCount
                ),
                3
            )
        end
    end
    return #values > limit and limit or #values
end

-- Vector and matrix uniforms also accept their components as plain numbers; group them per element.
local function groupFlatNumbers(values, size)
    if size == 1 or type(values[1]) ~= 'number' then
        return values
    end
    local grouped = {}
    for first = 1, #values, size do
        grouped[#grouped + 1] = { unpack(values, first, first + size - 1) }
    end
    return grouped
end

local argv, argvLength = {}, 0
-- Picks the GL entry by component count without building a lookup table per call.
local floatUniform = {
    function(gl)
        return gl.glUniform1fv
    end,
    function(gl)
        return gl.glUniform2fv
    end,
    function(gl)
        return gl.glUniform3fv
    end,
    function(gl)
        return gl.glUniform4fv
    end,
}
local intUniform = {
    function(gl)
        return gl.glUniform1iv
    end,
    function(gl)
        return gl.glUniform2iv
    end,
    function(gl)
        return gl.glUniform3iv
    end,
    function(gl)
        return gl.glUniform4iv
    end,
}
local matrixUniform = {
    [4] = function(gl)
        return gl.glUniformMatrix2fv
    end,
    [9] = function(gl)
        return gl.glUniformMatrix3fv
    end,
    [16] = function(gl)
        return gl.glUniformMatrix4fv
    end,
}

-- Uniform values live in the program, so an identical upload is skipped (drivers charge for every
-- call). `entry.cache` mirrors what the program has: its first `entry.cacheCount` values are known
-- to match. Sending fewer values than before (skinned models with different bone counts share one
-- uniform array) reuses the buffer; it only grows. It is per Shader and a relink makes a new
-- Shader.
-- Entries the 2D batch writes behind send() (`nocache`) always upload.
local function changed(entry, buffer, ctype, total, flag)
    if entry.nocache then
        return true
    end
    local cache = entry.cache
    if
        cache == nil
        or entry.cacheSize < total
        or entry.cacheType ~= ctype
        or entry.cacheFlag ~= flag
    then
        local size = math.max(total, 1)
        cache = ffi.new(ctype .. '[?]', size)
        entry.cache, entry.cacheSize, entry.cacheCount = cache, size, 0
        entry.cacheType, entry.cacheFlag = ctype, flag
    elseif entry.cacheCount >= total then
        local same = true
        for i = 0, total - 1 do
            if cache[i] ~= buffer[i] then
                same = false
                break
            end
        end
        if same then
            return false
        end
    end
    for i = 0, total - 1 do
        cache[i] = buffer[i]
    end
    if entry.cacheCount < total then
        entry.cacheCount = total
    end
    return true
end

function Methods:send(name, ...)
    local entry = self._uniforms[name]
    if not entry then
        local message = "Shader uniform '%s' does not exist.\n"
            .. 'A common error is to define but not use the variable.'
        error(message:format(name), 2)
    end
    -- Queued draws must see the old uniform values and textures (flush before changing state).
    require('source.katsa.graphics.gl.state').flush()
    local gl = Core.gl
    local info = entry.info
    if not info then
        error('Unsupported uniform type for ' .. name, 2)
    end
    -- `argv` is reused: send runs hundreds of times per frame and must not allocate.
    local count = select('#', ...)
    for i = count + 1, argvLength do
        argv[i] = nil
    end
    argvLength = count
    for i = 1, count do
        argv[i] = (select(i, ...))
    end
    local layout = 'row'
    if info[1] == 'matrix' and (argv[1] == 'row' or argv[1] == 'column') then
        layout = argv[1]
        for i = 1, count - 1 do
            argv[i] = argv[i + 1]
        end
        argv[count] = nil
        count = count - 1
        argvLength = count
    end
    Core.useProgram(self._program)
    if info[1] == 'sampler' then
        for i = 1, math.min(count, entry.count) do
            local texture = argv[i]
            local isTexture = type(texture) == 'table'
                and (texture._info or (texture._res and texture._res.texture))
            if isTexture then
                entry.textures[i] = texture
            else
                error('Invalid texture for uniform ' .. name, 2)
            end
        end
        return
    end
    local values = argv
    if count == 1 and type(argv[1]) == 'table' then
        if entry.count > 1 or (info[2] == 1 and info[1] ~= 'matrix') then
            values = argv[1]
        end
    end
    -- Extra values are dropped: drivers report only the used part of an array as its size.
    local kind, comps = info[1], info[2]
    if comps > 1 and type(values[1]) == 'number' and kind ~= 'int' and kind ~= 'bool' then
        -- Flat numbers (a matrix or vector as plain arguments) go straight to the scratch buffer.
        local total = math.min(math.floor(#values / comps), entry.count) * comps
        for i = 1, total do
            scratch[i - 1] = toNumber(values[i], name)
        end
        local n = total / comps
        if kind == 'float' then
            if changed(entry, scratch, 'float', total, 0) then
                floatUniform[comps](gl)(entry.location, n, scratch)
            end
        else
            local transpose = layout == 'row' and 1 or 0
            if changed(entry, scratch, 'float', total, transpose) then
                matrixUniform[comps](gl)(entry.location, n, transpose, scratch)
            end
        end
        return
    end
    values = groupFlatNumbers(values, comps)
    if #values > entry.count then
        values = { unpack(values, 1, entry.count) }
    end
    if kind == 'float' then
        local n = packComponents(entry, values, comps, scratch)
        if changed(entry, scratch, 'float', n * comps, 0) then
            floatUniform[comps](gl)(entry.location, n, scratch)
        end
    elseif kind == 'int' or kind == 'bool' then
        local out = 0
        for index = 1, #values do
            local v = values[index]
            if type(v) == 'table' then
                for c = 1, comps do
                    iscratch[out] = toNumber(v[c], name)
                    out = out + 1
                end
            else
                iscratch[out] = toNumber(v, name)
                out = out + 1
            end
        end
        if changed(entry, iscratch, 'int', out, 0) then
            intUniform[comps](gl)(entry.location, #values, iscratch)
        end
    else
        local n = packComponents(entry, values, comps, scratch)
        local transpose = layout == 'row' and 1 or 0
        if changed(entry, scratch, 'float', n * comps, transpose) then
            matrixUniform[comps](gl)(entry.location, n, transpose, scratch)
        end
    end
end

function Methods:sendColor(name, ...)
    local args = { ... }
    for i, color in ipairs(args) do
        args[i] = { color[1], color[2], color[3], color[4] or 1 }
    end
    return self:send(name, unpack(args))
end

return Methods
