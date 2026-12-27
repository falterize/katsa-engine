local Array = require('../math.array')
local ipairs = require('../math.array').ipairs
local pairs = require('../math.array').pairs
local Traceback = require('../core.util.traceback')

local BlendShapes = require('../graphics.geometry.blendShapes')
local Timing = require('./timing')

local Models = {}
local formats = {
    obj = 'source.engine.import.formats.obj',
    glb = 'source.engine.import.formats.glb',
    gltf = 'source.engine.import.formats.glb',
    blend = 'source.engine.import.formats.blend',
}

local function format(path)
    local extension = type(path) == 'string' and path:match('%.([^%.]+)$')
    return extension and formats[extension:lower()]
end

function Models.supports(path)
    return not not format(path)
end

function Models.decode(path, resources)
    local started = Timing.start()
    local packed = require('source.engine.import.packedModel').try(path, resources)
    Timing.stop(
        packed and 'model: sidecar (.kmesh) load' or 'model: sidecar check (none)',
        started,
        path
    )
    if packed then
        return packed
    end
    local importer = format(path)
    if importer then
        -- Every import error names the file; the importers add the part of the file it is about.
        local ok, model = xpcall(require(importer).load, Traceback.handler, path, resources)
        if not ok then
            error(Traceback.prefix(('Cannot import model "%s": '):format(path), model), 0)
        end
        return model
    end
    local extension = path:match('%.([^%.]+)$')
    error(
        ('Cannot import model "%s": unsupported format .%s (supported: .glb, .gltf, .obj, .blend). Convert FBX to GLB on desktop; see docs/manual/3d/03-models.md'):format(
            path,
            tostring(extension)
        )
    )
end
-- Model instances own mutable node poses and animation state, while GPU assets are shared. An
-- animation channel is copied (it names the instance's own node), but its key times and values are
-- read-only samples shared by every instance: they are most of a model's tables.
local function isChannel(value)
    return rawget(value, 'times') ~= nil
        and rawget(value, 'values') ~= nil
        and rawget(value, 'target') ~= nil
end

local function copy(value, seen)
    if require('source.engine.math.managedValue').is(value) then
        return value:clone()
    end
    if not Array.is(value) or value._assetGeometry or value.mesh and rawget(value, 'vertices') then
        return value
    end
    seen = seen or {}
    if seen[value] then
        return seen[value]
    end
    local result = {}
    seen[value] = result
    local channel = isChannel(value)
    for key, item in pairs(value) do
        if channel and (key == 'times' or key == 'values') then
            result[key] = item
        else
            result[key] = copy(item, seen)
        end
    end
    return setmetatable(result, getmetatable(value))
end

function Models.load(path, resources)
    path = resources:canonical(path and path ~= '' and path or 'assets/internal/missing-model')
    local asset = resources:cached('model', path, function(owner)
        if not katsa.filesystem.getInfo(path, 'file') then
            -- Keep missing model instances visible and independently editable;
            -- share only the immutable placeholder geometry and texture.
            local geometry = require('source.engine.graphics.geometry.primitives').cube()
            geometry._assetGeometry = true
            owner:own(geometry.mesh)
            if owner.store.journal then
                owner.store.journal:record('Resources', 'Missing model: ' .. path, nil, path)
            end
            return {
                parts = {
                    {
                        name = 'MissingModel',
                        geometry = geometry,
                        material = { image = 'assets/textures/engine/fallback/missing.png' },
                    },
                },
                animations = {},
                skins = {},
                time = 0,
                loop = true,
                missing = true,
                source = path,
            }
        end
        return Models.decode(path, owner)
    end)
    local started = katsa.timer.getTime()
    local instance = copy(asset)
    instance.cloneSeconds = katsa.timer.getTime() - started
    Timing.stop('model: instance copy', Timing.start() and started, path)
    instance.source = instance.source or path -- lets a scene pack know what to re-import
    return instance
end

-- The importer options that rebuild the same model (the parent is chosen by whoever instantiates).
local function importSettings(settings)
    local result = {}
    for key, value in pairs(settings) do
        if key ~= 'parent' then
            result[key] = value
        end
    end
    return result
end

-- `world` is the World3D node or its runtime world; both create nodes the same way.
function Models.instantiate(world, model, settings)
    world = world._world or world
    assert(not model.root, 'A model instance is already mounted; load/copy another instance')
    settings = settings or {}
    local root = world:create('Node3D', {
        name = settings.name or 'Model',
        position = settings.position,
        rotation = settings.rotation,
        scale = settings.scale or settings.size,
        parent = settings.parent,
    }, settings.parent)
    model.root, model.world = root, world
    local objects, partsByNode, created, states = {}, {}, {}, {}
    for i, part in ipairs(model.parts) do
        if part.node then
            partsByNode[part.node] = partsByNode[part.node] or {}
            partsByNode[part.node][#partsByNode[part.node] + 1] = { part = part, index = i }
        end
    end

    local function mesh(part, index, parent, name, pose)
        local material = part.material or {}
        local object = world:create('Mesh3D', {
            name = name,
            poseMatrix = pose,
            geometry = part.geometry,
            maxBoneInfluences = settings.maxBoneInfluences,
            bonePaletteLimit = settings.bonePaletteLimit,
            color = material.color,
            transparency = material.transparency,
            blend = material.blend,
            alphaCutoff = material.alphaCutoff,
            doubleSided = material.doubleSided,
        }, parent)
        assert(
            settings.texture == nil,
            'Model texture override was removed; use settings.colorMap or SurfaceAppearance3D'
        )
        if material.image or settings.colorMap then
            world:create('SurfaceAppearance3D', {
                name = 'SurfaceAppearance',
                colorMap = settings.colorMap or material.image,
                alphaMode = material.blend and 'Blend'
                    or (material.alphaCutoff and material.alphaCutoff > 0 and 'Mask' or 'Inherit'),
                alphaCutoff = material.alphaCutoff,
            }, object)
        end
        if part.morph then
            -- The glTF mesh's shapes are shared by every draw of its node.
            local state = states[part.node]
            if not state then
                state = BlendShapes.new(world, part.morph)
                states[part.node] = state
            end
            BlendShapes.attach(state, object, part.morph)
            part.node.blendShapes = state -- the Animator drives it from glTF weights channels
        end
        objects[index] = object
        created[part] = true
        if part.palette then
            object.skin = {
                model = model,
                definition = model.skins[part.skin + 1],
                palette = part.palette,
                matrices = {},
                node = part.node,
            }
            require('source.engine.animation.skeleton.skinning').initialize(object)
        end
        return object
    end
    if model.nodes then
        local animated = {}
        for _, clip in ipairs(model.animations) do
            for _, channel in ipairs(clip.channels) do
                animated[channel.node] = true
            end
        end

        local function identity(n)
            local m = n.localPose
            for i = 1, 16 do
                if
                    math.abs(m[i] - ((i == 1 or i == 6 or i == 11 or i == 16) and 1 or 0)) > 1e-7
                then
                    return false
                end
            end
            return true
        end

        local function mount(index, parent, isRoot)
            local n = model.nodes[index + 1]
            local entries = partsByNode[n] or {}
            if
                isRoot
                and #model.roots == 1
                and #entries == 0
                and not n.isBone
                and not animated[n]
                and identity(n)
            then
                n.instance = root
            elseif #entries == 1 and not n.isBone then
                n.instance = mesh(entries[1].part, entries[1].index, parent, n.name, n.localPose)
            else
                -- Only a bone keeps its rest pose: it is what skinning and the animator measure from.
                local properties = { name = n.name, poseMatrix = n.localPose }
                if n.isBone then
                    properties.restPosition = n.rest.translation
                    properties.restRotation = n.rest.rotation
                    properties.restScale = n.rest.scale
                end
                n.instance = world:create(n.isBone and 'Bone3D' or 'Node3D', properties, parent)
                if n.isBone then
                    -- Bone3D.transform edits this skeleton node (animation/skeleton/boneOffsets).
                    rawset(n.instance, '_skeletonNode', n)
                end
                for j, entry in ipairs(entries) do
                    mesh(entry.part, entry.index, n.instance, n.name .. '_Part' .. j)
                end
            end
            for _, child in ipairs(n.children) do
                mount(child, n.instance, false)
            end
        end
        for _, index in ipairs(model.roots) do
            mount(index, root, true)
        end
    end
    for i, part in ipairs(model.parts) do
        if not created[part] then
            mesh(part, i, root, part.name or ('Mesh' .. i))
        end
    end
    model.objects = objects
    if model.nodes then
        local hasSkin = model.skins and #model.skins > 0
        if hasSkin then
            model.animator = world:create('Animator', { model = model, name = 'Animator' }, root)
        elseif #model.animations > 0 then
            local Class = require('source.engine.nodes').getClass('Animator')
            local controller = setmetatable(
                { model = model, _world = world, _trackParent = root },
                { __index = Class }
            )
            Class.initialize(controller)
            model.controller = controller
            world.rigidControllers = world.rigidControllers or {}
            world.rigidControllers[#world.rigidControllers + 1] = controller
            root:onDestroy(function()
                for i, c in ipairs(world.rigidControllers) do
                    if c == controller then
                        table.remove(world.rigidControllers, i)
                        break
                    end
                end
            end)
        end
        model:update(0)
    end
    root.model = model
    model.collisionBodies =
        require('source.engine.import.autoCollision').apply(world, model, objects, settings)
    require('source.engine.plugins').afterImport(world, model, objects, settings)
    -- A packed scene (scenes/packed) re-imports the model instead of copying these nodes: they carry
    -- skins and animation state that properties cannot describe.
    root._modelSource = { path = model.source, settings = importSettings(settings) }
    for _, node in ipairs(root:getDescendants()) do
        node._importerOwned = true
    end
    return objects, root
end

return Models
