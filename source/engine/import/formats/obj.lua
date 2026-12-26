local ipairs = require('../../math.array').ipairs
local pairs = require('../../math.array').pairs
local Geometry = require('../../graphics.geometry.primitives')
local Traceback = require('../../core.util.traceback')

local OBJ = {}

local function words(s)
    local t = {}
    for w in s:gmatch('%S+') do
        t[#t + 1] = w
    end
    return t
end

-- Errors name the line they are about (Models.decode adds the file).
local lineNumber, lineText

local function fail(message)
    error(('line %d ("%s"): %s'):format(lineNumber, lineText, message), 0)
end

local function numberList(s)
    local t = {}
    for w in s:gmatch('%S+') do
        t[#t + 1] = tonumber(w) or fail(('"%s" is not a number'):format(w))
    end
    return t
end

local function resolve(i, list, kind)
    local index = tonumber(i) or fail(('"%s" is not a %s index'):format(tostring(i), kind))
    if index < 0 then
        index = #list + index + 1
    end
    return list[index]
        or fail(
            ('%s index %s is out of range (there are %d so far)'):format(kind, tostring(i), #list)
        )
end

local function lines(text, path, each)
    local number = 0
    for line in (text .. '\n'):gmatch('([^\n]*)\n') do
        number = number + 1
        line = line:gsub('\r$', '')
        lineNumber, lineText = number, line
        local key, value = line:match('^%s*(%S+)%s+(.-)%s*$')
        if key then
            local ok, failure = pcall(each, key, value)
            if not ok then
                error(path == nil and failure or Traceback.prefix(path .. ' ', failure), 0)
            end
        end
    end
end

local function read(path, kind)
    local text, failure = katsa.filesystem.read(path)
    if not text then
        error(('Cannot read the %s file %s: %s'):format(kind, path, tostring(failure)), 0)
    end
    return text
end

local function materials(path, resources)
    local text = read(path, 'material (.mtl)')
    local dir = path:match('^(.*[/])') or ''
    local result, current = {}, nil
    lines(text, path, function(key, value)
        if key == 'newmtl' then
            current = { color = { 1, 1, 1 }, transparency = 0 }
            result[value] = current
        elseif current and key == 'Kd' then
            local c = numberList(value)
            current.color[1], current.color[2], current.color[3] = c[1], c[2], c[3]
        elseif current and key == 'd' then
            current.transparency = 1 - numberList(value)[1]
        elseif current and key == 'Tr' then
            current.transparency = numberList(value)[1]
        elseif current and key == 'map_Kd' then
            if value:sub(1, 1) == '-' then
                fail('texture options (-o, -s, ...) are not read; bake them into the image')
            end
            current.image = resources:image(dir .. value)
        end
    end)
    return result
end

function OBJ.load(path, resources)
    local text = read(path, 'model')
    local dir = path:match('^(.*[/])') or ''
    local positions, uvs, normals = {}, {}, {}
    local groups, group, mtl = {}, nil, {}

    -- The active material (`usemtl`) carries over `o` and `g` lines, as in the OBJ format.
    local function newGroup(name)
        local material = group and group.material or { color = { 1, 1, 1 }, transparency = 0 }
        group = { name = name, vertices = {}, material = material }
        groups[#groups + 1] = group
    end
    newGroup('default')
    lines(text, nil, function(key, value)
        if key == 'v' then
            positions[#positions + 1] = numberList(value)
        elseif key == 'vt' then
            uvs[#uvs + 1] = numberList(value)
        elseif key == 'vn' then
            normals[#normals + 1] = numberList(value)
        elseif key == 'mtllib' then
            for k, v in pairs(materials(dir .. value, resources)) do
                mtl[k] = v
            end
        elseif key == 'o' or key == 'g' then
            newGroup(value)
        elseif key == 'usemtl' then
            if #group.vertices > 0 then
                newGroup(group.name)
            end
            group.material = mtl[value]
                or fail(('material "%s" is not in the mtllib files read so far'):format(value))
        elseif key == 'f' then
            local face = words(value)
            if #face < 3 then
                fail(('a face needs at least 3 vertices, this one has %d'):format(#face))
            end

            local function vertex(token)
                local p, t, n = token:match('^([^/]+)/?([^/]*)/?([^/]*)$')
                local position = resolve(p, positions, 'position')
                local uv = t ~= '' and resolve(t, uvs, 'texture coordinate') or { 0, 0 }
                local normal = n ~= '' and resolve(n, normals, 'normal')
                return {
                    position[1],
                    position[2],
                    position[3],
                    uv[1],
                    1 - (uv[2] or 0),
                    normal and normal[1],
                    normal and normal[2],
                    normal and normal[3],
                }
            end
            for i = 2, #face - 1 do
                group.vertices[#group.vertices + 1] = vertex(face[1])
                group.vertices[#group.vertices + 1] = vertex(face[i])
                group.vertices[#group.vertices + 1] = vertex(face[i + 1])
            end
        elseif key == 'curv' or key == 'surf' then
            fail('curves and surfaces are not read; triangulate on export')
        end
    end)
    local parts = {}
    for _, part in ipairs(groups) do
        if #part.vertices > 0 then
            part.geometry = Geometry.mesh(Geometry.normals(part.vertices))
            resources:own(part.geometry.mesh)
            parts[#parts + 1] = part
        end
    end
    if #parts == 0 then
        error('the file has no faces (f lines)', 0)
    end
    return { parts = parts }
end

return OBJ
