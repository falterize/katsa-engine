local ipairs = require('../../math.array').ipairs
local JSON = require('vendor.json')
local Geometry = require('../../graphics.geometry.primitives')
local M = require('../../math.math3d')
local MorphTargets = require('./gltf.morphTargets')
local Uri = require('./gltf.uri')
local Timing = require('../timing')

local GLB = {}

-- An import error names the part of the file it is about (Models.decode adds the file).
local function fail(where, message)
    error(where .. ': ' .. message, 0)
end

local function meshName(mesh, index)
    return ('mesh "%s" (#%d)'):format(tostring(mesh.name or '?'), index - 1)
end

function GLB.load(path, resources)
    local started = Timing.start()
    local data, readError = katsa.filesystem.read(path)
    if not data then
        error(('Cannot read %s: %s'):format(path, tostring(readError)))
    end
    Timing.stop('glb: read file', started, path)
    started = Timing.start()
    if path:lower():match('%.gltf$') then
        local document = JSON.decode(data)
        local dir = path:match('^(.*[/])') or ''
        local uri = document.buffers and document.buffers[1] and document.buffers[1].uri
        if not uri then
            fail('buffers[0]', 'a .gltf file needs a buffer uri (or export a .glb)')
        end
        local binary = uri:match('^data:') and katsa.data.decode('base64', uri:match(',([%s%S]+)$'))
            or katsa.filesystem.read(Uri.path(dir, uri))
        if not binary then
            fail('buffers[0]', ('the binary buffer "%s" is missing'):format(Uri.path(dir, uri)))
        end
        if #document.buffers ~= 1 then
            fail(
                'buffers',
                ('%d buffers; combine them into one before import (or export a .glb)'):format(
                    #document.buffers
                )
            )
        end
        return GLB.decode(document, binary, path, resources)
    end
    if data:sub(1, 4) ~= 'glTF' then
        fail('header', ('not a GLB file (it starts with %q, not "glTF")'):format(data:sub(1, 4)))
    end
    local version, length = katsa.data.unpack('<I4I4', data, 5)
    if version ~= 2 then
        fail('header', ('glTF version %s; only glTF 2.0 is read'):format(tostring(version)))
    end
    if length ~= #data then
        fail(
            'header',
            ('the header says %d bytes but the file has %d (truncated?)'):format(length, #data)
        )
    end
    local offset, document, binary = 13, nil, nil
    while offset <= #data do
        local size, kind = katsa.data.unpack('<I4I4', data, offset)
        offset = offset + 8
        if offset + size - 1 > #data then
            fail(
                'chunks',
                ('a chunk at byte %d needs %d bytes past the end of the file'):format(
                    offset,
                    offset + size - 1 - #data
                )
            )
        end
        local chunk = data:sub(offset, offset + size - 1)
        if kind == 0x4E4F534A then
            document = JSON.decode(chunk)
        elseif kind == 0x004E4942 then
            binary = chunk
        end
        offset = offset + size
    end
    if not (document and binary) then
        fail(
            'chunks',
            ('needs a JSON and a BIN chunk; JSON %s, BIN %s'):format(
                document and 'found' or 'missing',
                binary and 'found' or 'missing'
            )
        )
    end
    Timing.stop('glb: container and JSON', started, path)
    return GLB.decode(document, binary, path, resources)
end

-- Animation markers come from `animation.extras.markers`: a list of { name, value, time } or
-- { name, value, keyframe }, or the same list as a JSON string, which is how a Blender action
-- custom property can carry it (the exporter writes action custom properties as animation
-- extras). `time` is in seconds; `keyframe` is a frame number converted with the
-- optional extras `fps` (default 24, Blender's default) and `frameStart` (default 0).
function GLB.markers(extras)
    local markers = extras and extras.markers
    if type(markers) == 'string' then
        markers = JSON.decode(markers)
    end
    local fps, start = extras and extras.fps or 24, extras and extras.frameStart or 0
    if not (type(fps) == 'number' and fps > 0) then
        fail('animation extras', 'fps must be a positive number, got ' .. tostring(fps))
    end
    local result = {}
    for i, marker in ipairs(markers or {}) do
        local frame = marker.keyframe
        local time = marker.time or frame and (frame - start) / fps
        if type(time) ~= 'number' then
            fail(
                'animation extras',
                ('marker %d ("%s") needs a time or a keyframe'):format(i, tostring(marker.name))
            )
        end
        result[i] = { time = time, name = marker.name, value = marker.value }
    end
    return result
end

function GLB.decode(document, binary, path, resources)
    if document.extensionsRequired and #document.extensionsRequired > 0 then
        fail(
            'extensionsRequired',
            ('the file requires %s, which is not supported; export core glTF 2.0 (no Draco or meshopt compression)'):format(
                table.concat(document.extensionsRequired, ', ')
            )
        )
    end
    local accessor = require('source.engine.import.formats.gltf.accessors').create(document, binary)
    local texture = require('source.engine.import.formats.gltf.textures').create(
        document,
        binary,
        path,
        resources
    )
    local meshes = {}
    for meshIndex, mesh in ipairs(document.meshes or {}) do
        local parts = {}
        meshes[meshIndex] = parts
        local shared = MorphTargets.describe(mesh)
        parts.blendShapes = shared
        for primitiveIndex, primitive in ipairs(mesh.primitives) do
            local where = ('%s, primitive %d'):format(meshName(mesh, meshIndex), primitiveIndex - 1)
            if primitive.mode and primitive.mode ~= 4 then
                fail(
                    where,
                    ('mode %d; only triangles (4) are read: triangulate on export'):format(
                        primitive.mode
                    )
                )
            end
            if primitive.extensions then
                local names = {}
                for name in pairs(primitive.extensions) do
                    names[#names + 1] = name
                end
                fail(
                    where,
                    'uses the extensions ' .. table.concat(names, ', ') .. ', which need conversion'
                )
            end
            local attrs = primitive.attributes
            if not attrs.POSITION then
                fail(where, 'has no POSITION attribute')
            end
            local positions = accessor(attrs.POSITION)
            local normals = attrs.NORMAL and accessor(attrs.NORMAL)
            local uv = attrs.TEXCOORD_0 and accessor(attrs.TEXCOORD_0)
            local joints = attrs.JOINTS_0 and accessor(attrs.JOINTS_0)
            local weights = attrs.WEIGHTS_0 and accessor(attrs.WEIGHTS_0)
            local extraJoints = attrs.JOINTS_1 and accessor(attrs.JOINTS_1)
            local extraWeights = attrs.WEIGHTS_1 and accessor(attrs.WEIGHTS_1)
            if (joints ~= nil) ~= (weights ~= nil) then
                fail(
                    where,
                    'has '
                        .. (joints and 'JOINTS_0 without WEIGHTS_0' or 'WEIGHTS_0 without JOINTS_0')
                )
            end
            if (extraJoints ~= nil) ~= (extraWeights ~= nil) then
                fail(
                    where,
                    'has '
                        .. (
                            extraJoints and 'JOINTS_1 without WEIGHTS_1'
                            or 'WEIGHTS_1 without JOINTS_1'
                        )
                )
            end
            if extraJoints and not joints then
                fail(where, 'has JOINTS_1/WEIGHTS_1 without JOINTS_0/WEIGHTS_0')
            end
            if attrs.JOINTS_2 then
                fail(
                    where,
                    'has more than eight bone weights per vertex (JOINTS_2); export at most eight'
                )
            end
            if attrs.COLOR_0 then
                fail(where, 'has vertex colours (COLOR_0); bake them into a texture on export')
            end
            local indices = primitive.indices and accessor(primitive.indices)
            local count = indices and #indices or #positions
            if count % 3 ~= 0 then
                fail(where, ('has %d indices, not a multiple of three'):format(count))
            end
            local vertexStart = Timing.start()
            local vertices, corners = {}, {}
            for i = 1, count do
                local index = indices and indices[i][1] + 1 or i
                corners[i] = index
                local p = positions[index]
                if not p then
                    fail(
                        where,
                        ('index %d points past the %d positions'):format(index - 1, #positions)
                    )
                end
                local n = normals and normals[index]
                local t = uv and uv[index]
                vertices[i] = {
                    p[1],
                    p[2],
                    p[3],
                    t and t[1] or 0,
                    t and t[2] or 0,
                    n and n[1],
                    n and n[2],
                    n and n[3],
                }
            end
            if joints then
                for i, v in ipairs(vertices) do
                    local index = indices and indices[i][1] + 1 or i
                    local total = 0
                    for j = 1, 4 do
                        total = total + weights[index][j]
                        if extraWeights then
                            total = total + extraWeights[index][j]
                        end
                    end
                    if total <= 1e-8 then
                        fail(where, ('vertex %d has no positive bone weight'):format(index - 1))
                    end
                    for j = 1, 4 do
                        if weights[index][j] < 0 then
                            fail(
                                where,
                                ('vertex %d has a negative bone weight %g'):format(
                                    index - 1,
                                    weights[index][j]
                                )
                            )
                        end
                        v[8 + j], v[12 + j] = joints[index][j], weights[index][j] / total
                        if extraWeights then
                            if extraWeights[index][j] < 0 then
                                fail(
                                    where,
                                    ('vertex %d has a negative bone weight %g'):format(
                                        index - 1,
                                        extraWeights[index][j]
                                    )
                                )
                            end
                            v[16 + j], v[20 + j] =
                                extraJoints[index][j], extraWeights[index][j] / total
                        end
                    end
                end
            end
            Timing.stop('glb: vertex arrays', vertexStart, mesh.name)
            local material = primitive.material and document.materials[primitive.material + 1] or {}
            local pbr = material.pbrMetallicRoughness or {}
            local base = pbr.baseColorTexture
            if base and base.texCoord and base.texCoord ~= 0 then
                fail(
                    where,
                    ('the base colour texture uses TEXCOORD_%d; only TEXCOORD_0 is read'):format(
                        base.texCoord
                    )
                )
            end
            if base and base.extensions then
                fail(
                    where,
                    'the base colour texture uses an extension (KHR_texture_transform?); bake it on export'
                )
            end
            local morph = primitive.targets
                and MorphTargets.read(accessor, primitive, corners, shared)
            local geometryStart = Timing.start()
            local batches = joints
                    and require('source.engine.import.formats.gltf.skinGeometry').build(
                        vertices,
                        resources
                    )
                or { { geometry = Geometry.mesh(Geometry.normals(vertices)) } }
            Timing.stop('glb: geometry and GPU upload', geometryStart, mesh.name)
            for _, batch in ipairs(batches) do
                if not joints then
                    resources:own(batch.geometry.mesh)
                end
                local factor = pbr.baseColorFactor
                parts[#parts + 1] = {
                    geometry = batch.geometry,
                    palette = batch.palette,
                    morph = morph
                        and MorphTargets.part(morph, shared, batch.geometry.vertices, batch.origin),
                    material = {
                        color = factor and { factor[1], factor[2], factor[3] } or { 1, 1, 1 },
                        transparency = factor and 1 - (factor[4] or 1) or 0,
                        image = base and texture(base.index),
                        blend = material.alphaMode == 'BLEND',
                        alphaCutoff = material.alphaMode == 'MASK'
                                and (material.alphaCutoff or 0.5)
                            or 0,
                        doubleSided = material.doubleSided == true,
                    },
                }
            end
        end
    end
    local nodesStart = Timing.start()
    local nodes = {}
    for i, n in ipairs(document.nodes or {}) do
        local matrix
        if n.matrix then
            matrix = {}
            for row = 0, 3 do
                for col = 0, 3 do
                    matrix[row * 4 + col + 1] = n.matrix[col * 4 + row + 1]
                end
            end
        end
        nodes[i] = {
            name = n.name or ('node' .. i),
            translation = n.translation or { 0, 0, 0 },
            rotation = n.rotation or { 0, 0, 0, 1 },
            scale = n.scale or { 1, 1, 1 },
            matrix = matrix,
            children = n.children or {},
            mesh = n.mesh,
            skin = n.skin,
            extras = n.extras,
            world = M.identity(),
        }
    end
    local scene = (document.scenes or {})[(document.scene or 0) + 1]
    if not scene then
        fail(
            'scenes',
            ('scene %d does not exist (the file has %d scenes)'):format(
                document.scene or 0,
                #(document.scenes or {})
            )
        )
    end
    local model = {
        nodes = nodes,
        roots = scene.nodes or {},
        parts = {},
        animations = {},
        time = 0,
        loop = true,
    }
    local visiting, visited = {}, {}

    local function visit(index, parent)
        local n = nodes[index + 1]
        local where = n and ('node "%s" (#%d)'):format(tostring(n.name), index)
            or ('node #%d'):format(index)
        if visiting[index] then
            fail(where, 'is its own ancestor (a cycle in the node tree)')
        end
        if visited[index] then
            fail(where, 'has two parents; a glTF node can appear once in the tree')
        end
        visiting[index] = true
        visited[index] = true
        if not n then
            fail(where, ('does not exist (the file has %d nodes)'):format(#nodes))
        end
        n.parent = parent
        if n.mesh then
            local parts = meshes[n.mesh + 1]
            if not parts then
                fail(where, ('refers to mesh #%d, which does not exist'):format(n.mesh))
            end
            for _, part in ipairs(parts) do
                model.parts[#model.parts + 1] = {
                    name = n.name,
                    geometry = part.geometry,
                    material = part.material,
                    node = n,
                    localMatrix = n.world,
                    palette = part.palette,
                    skin = n.skin,
                    morph = part.morph,
                }
            end
        end
        for _, child in ipairs(n.children) do
            visit(child, n)
        end
        visiting[index] = nil
    end
    for _, root in ipairs(model.roots) do
        visit(root, nil)
    end
    for i, animation in ipairs(document.animations or {}) do
        local clip = {
            name = animation.name or ('animation' .. i),
            channels = {},
            duration = 0,
            markers = GLB.markers(animation.extras),
        }
        for channelIndex, channel in ipairs(animation.channels) do
            local where = ('animation "%s", channel %d'):format(clip.name, channelIndex - 1)
            local sampler = animation.samplers[channel.sampler + 1]
            if not sampler then
                fail(where, ('refers to sampler %d, which does not exist'):format(channel.sampler))
            end
            local method = sampler.interpolation or 'LINEAR'
            if not (method == 'LINEAR' or method == 'STEP' or method == 'CUBICSPLINE') then
                fail(
                    where,
                    ('interpolation "%s"; LINEAR, STEP and CUBICSPLINE are read'):format(
                        tostring(method)
                    )
                )
            end
            local target = channel.target.path
            if
                not (
                    target == 'translation'
                    or target == 'rotation'
                    or target == 'scale'
                    or target == 'weights'
                )
            then
                fail(
                    where,
                    ('animates "%s"; translation, rotation, scale and weights are read'):format(
                        tostring(target)
                    )
                )
            end
            local n = nodes[(channel.target.node or -1) + 1]
            if not n then
                fail(
                    where,
                    ('targets node %s, which does not exist'):format(tostring(channel.target.node))
                )
            end
            if target ~= 'weights' and n.matrix then
                fail(
                    where,
                    ('animates node "%s", which is placed with a matrix; export it with translation/rotation/scale'):format(
                        tostring(n.name)
                    )
                )
            end
            local times, values = accessor(sampler.input), accessor(sampler.output)
            if target == 'weights' then
                -- Morph weights come as one flat scalar stream; group it per key (per tangent
                -- and value for CUBICSPLINE).
                local shape = n.mesh and meshes[n.mesh + 1].blendShapes
                if not shape then
                    fail(
                        where,
                        ('animates the morph weights of node "%s", which has no morph targets'):format(
                            tostring(n.name)
                        )
                    )
                end
                local grouped = {}
                for k = 1, #values / shape.count do
                    local vector = {}
                    for t = 1, shape.count do
                        vector[t] = values[(k - 1) * shape.count + t][1]
                    end
                    grouped[k] = vector
                end
                values = grouped
            end
            local expected = #times * (method == 'CUBICSPLINE' and 3 or 1)
            if #values ~= expected then
                fail(
                    where,
                    ('has %d values for %d key times (%s needs %d)'):format(
                        #values,
                        #times,
                        method,
                        expected
                    )
                )
            end
            local previous = -1
            for k, key in ipairs(times) do
                if not (key[1] >= 0 and key[1] > previous and key[1] < math.huge) then
                    fail(
                        where,
                        ('key %d is at %g s after %g s; times must be finite, from 0 and increasing'):format(
                            k - 1,
                            key[1],
                            previous
                        )
                    )
                end
                previous = key[1]
            end
            clip.duration = math.max(clip.duration, times[#times][1])
            clip.channels[#clip.channels + 1] =
                { node = n, target = target, times = times, values = values, method = method }
        end
        model.animations[i] = clip
    end
    model.skins = {}

    local function row(matrix)
        local out = {}
        for r = 0, 3 do
            for c = 0, 3 do
                out[r * 4 + c + 1] = matrix[c * 4 + r + 1]
            end
        end
        return out
    end
    for _, skin in ipairs(document.skins or {}) do
        local matrices = skin.inverseBindMatrices and accessor(skin.inverseBindMatrices)
        local definition =
            { name = skin.name or 'Skeleton', joints = skin.joints, inverseBindMatrices = {} }
        if matrices and #matrices ~= #skin.joints then
            fail(
                ('skin "%s"'):format(definition.name),
                ('has %d bind matrices for %d joints'):format(#matrices, #skin.joints)
            )
        end
        for i, joint in ipairs(skin.joints) do
            if not nodes[joint + 1] then
                fail(
                    ('skin "%s"'):format(definition.name),
                    ('joint %d is node #%d, which does not exist'):format(i - 1, joint)
                )
            end
            definition.inverseBindMatrices[i] = matrices and row(matrices[i]) or M.identity()
            nodes[joint + 1].isBone = true
        end
        model.skins[#model.skins + 1] = definition
    end
    require('source.engine.animation.skeleton.rig').initialize(model)
    model:update(0)
    Timing.stop('glb: nodes, animations and skins', nodesStart, path)
    return model
end

return GLB
