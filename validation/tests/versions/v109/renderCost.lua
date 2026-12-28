-- CPU cost of the 3D render (a phone spent 25-33 ms a frame building the sun's shadow maps):
-- - a directional shadow map moves only when the camera crosses a texel, on every light axis, so a
--   camera bob of millimetres leaves its matrix (and depth) alone;
-- - batching without trusted revisions compares an object with its previous group first, not with
--   every group;
-- - node lookups cache what each key is, and a key or signal added to a class later is still found;
-- - an Image or Canvas on a surface (a texture imported from a glb) keeps the frame cache stable
--   until its pixels change;
-- - a geometry drawn by many instanced batches keeps one vertex array per batch from frame to
--   frame instead of rebuilding them all (a cap of 8 per mesh did, about 48 a frame in a game);
-- - functions that run every frame define no closures: LuaJIT cannot compile a function that
--   does on any of its return paths (bytecode UCLO), nor a trace through a closure (FNEW).
local Module = {}

local function newWorld()
    local Resources = require('source.engine.core.resources')
    local World3D = require('source.engine.world.world')
    return World3D.new(
        Resources.new(require('validation.tests.fixtures.manifest')),
        require('source.engine.graphics.lighting.defaults').create()
    )
end

local function cascades(self)
    local Cascades = require('source.engine.graphics.shadows.directionalCascades')
    local direction = { 0.4, -0.8, 0.3 }
    local function centre(x, y, z, cascade)
        local out = {}
        Cascades.prepare({ worldPosition = { x, y, z } }, direction, 240, 256, cascade, out)
        return out
    end
    local same = true
    for cascade = 1, Cascades.count do
        local a, b = centre(0.31, 1.618, -15.86, cascade), centre(0.31, 1.622, -15.86, cascade)
        for i = 1, 3 do
            same = same and a[i] == b[i]
        end
    end
    self:check(same, 'A camera bob of 4 mm leaves every directional shadow map where it is')
    local a, b = centre(0, 1.6, 0, 1), centre(5, 1.6, 0, 1)
    self:check(a[1] ~= b[1] or a[3] ~= b[3], 'Walking 5 m moves the near shadow map')
end

local function batching(self)
    local Batches = require('source.engine.graphics.pipeline.batches')
    local world = newWorld()
    local objects = {}
    for i = 1, 6 do
        local mesh = world:create('Mesh3D', {
            name = 'Box' .. i,
            shape = 'Box',
            color = { 200, 20, 20 },
            doubleSided = i % 2 == 0,
            position = { i, 0, 0 },
        })
        objects[#objects + 1] = mesh
    end
    local batches = Batches.new({ shadow = true })
    batches:prepare(objects, nil)
    local groups = #batches.groups
    batches:prepare(objects, nil)
    self:check(
        batches.comparisons == #objects,
        ('Without revisions each object is compared once with its previous group: %d comparisons for %d objects in %d groups'):format(
            batches.comparisons,
            #objects,
            groups
        )
    )
    objects[3].doubleSided = true
    batches:prepare(objects, nil)
    local moved = batches.membership[objects[3]].group
    self:check(
        moved == batches.membership[objects[2]].group,
        'An object that no longer matches its group joins a matching one'
    )
    batches:release()
end

local function lookups(self)
    local Node = require('source.engine.nodes.core.baseNode')
    local Signals = require('source.engine.nodes.core.signals')
    local class = Node.define('LookupProbe', 'Node3D', {})
    local world = newWorld()
    local node = setmetatable({}, class.instanceMetatable)
    self:check(node.probeValue == nil, 'An unknown key reads nil before the class has it')
    class.probeValue = 7
    self:check(node.probeValue == 7, 'A default added to the class later is read')
    self:check(node.probeMethod == nil, 'A method name reads nil before it exists')
    function class:probeMethod()
        return 'method'
    end
    self:check(node:probeMethod() == 'method', 'A method added to the class later is found')
    class.computed = {
        probeLive = {
            get = function()
                return 'live'
            end,
        },
    }
    self:check(node.probeLive == 'live', 'A computed key added to the class later is read')
    self:check(
        rawget(node, 'probed') == nil and node.probed == nil,
        'A signal name reads nil first'
    )
    Signals.declare(class, { 'probed' })
    self:check(node.probed ~= nil, 'A signal declared later is found')
    local _ = world
end

local function surfaceTextures(self)
    local Resources = require('source.engine.core.resources')
    local World3D = require('source.engine.world.world')
    local Renderer = require('source.engine.graphics.pipeline.renderer')
    local resources = Resources.new(require('validation.tests.fixtures.manifest'))
    local settings = require('source.engine.graphics.lighting.defaults').create()
    settings.debug.gizmos.enabled, settings.shadows.enabled = false, false
    local world = World3D.new(resources, settings)
    local camera = world:addCamera({ position = { 0, 0, -10 }, drawDistance = 100 })
    world:setCamera(camera)
    local renderer = Renderer.new(resources)
    renderer.targetWidth, renderer.targetHeight = 64, 36
    world.environment.render.msaa, world.environment.render.renderDensity = 0, 1
    local data = require('source.katsa.image').newImageData(2, 2, 'rgba8')
    local image = katsa.graphics.newImage(data)
    local canvas = katsa.graphics.newCanvas(4, 4)
    local a = world:create('Mesh3D', { name = 'Imported', shape = 'Box' })
    world:create('SurfaceAppearance3D', { colorMap = image }, a)
    local b = world:create('Mesh3D', { name = 'Screen', shape = 'Box', position = { 2, 0, 0 } })
    world:create('SurfaceAppearance3D', { colorMap = canvas }, b)
    local frame = 0
    local function draw()
        frame = frame + 1
        renderer:draw(world, camera, frame / 60, true)
        return renderer._frameCache
    end
    draw()
    draw()
    local cache = draw()
    self:check(
        cache.reason ~= 'External texture' and cache.meshSnapshots,
        'Unchanged Image and Canvas maps keep the frame cache: ' .. tostring(cache.reason)
    )
    image:replacePixels(data)
    cache = draw()
    self:check(cache.reason == 'External texture', 'Replacing pixels of a map refreshes the meshes')
    cache = draw()
    self:check(cache.reason ~= 'External texture', 'The next frame is stable again')
    katsa.graphics.setCanvas(canvas)
    katsa.graphics.clear(1, 0, 0, 1)
    katsa.graphics.setCanvas()
    cache = draw()
    self:check(cache.reason == 'External texture', 'Drawing into a canvas map refreshes the meshes')
    renderer:release()
    image:release()
    canvas:release()
end

local function vertexArrays(self)
    local graphics = katsa.graphics
    local Core = require('source.katsa.graphics.gl.core')
    local geometry = graphics.newMesh({ { 'VertexPosition', 'float', 2 } }, {
        { 0, 0 },
        { 1, 0 },
        { 0, 1 },
    }, 'triangles')
    local shader = graphics.newShader([[
attribute vec2 Offset;
vec4 position(mat4 transformProjection, vec4 vertexPosition) {
    return transformProjection * (vertexPosition + vec4(Offset, 0.0, 0.0));
}]])
    local batches = {}
    for i = 1, 12 do
        batches[i] = graphics.newMesh({ { 'Offset', 'float', 2 } }, { { i, 0 } }, 'points')
    end
    local canvas = graphics.newCanvas(16, 16)
    local function frame(count)
        graphics.setCanvas(canvas)
        graphics.setShader(shader)
        for i = 1, count do
            geometry:attachAttribute('Offset', batches[i], 'perinstance')
            graphics.drawInstanced(geometry, 1)
        end
        graphics.setShader()
        graphics.setCanvas()
        Core.presentedFrames = Core.presentedFrames + 1
    end
    frame(12)
    local first = {}
    for i, vao in ipairs(geometry._res.vaos) do
        first[i] = vao
    end
    frame(12)
    local same = #geometry._res.vaos == 12
    for i, vao in ipairs(geometry._res.vaos) do
        same = same and first[i] == vao
    end
    self:check(
        same,
        'Twelve batches of one geometry reuse their 12 vertex arrays in the next frame'
    )
    frame(2)
    frame(2)
    -- A new batch needs a new vertex array: the ten unused for two frames make room.
    batches[1]:release()
    batches[1] = graphics.newMesh({ { 'Offset', 'float', 2 } }, { { 0, 1 } }, 'points')
    frame(1)
    self:check(
        geometry._vaoCount <= 8,
        'Vertex arrays not drawn with lately are freed once the mesh needs a new one: '
            .. geometry._vaoCount
    )
    geometry:release()
    for _, mesh in ipairs(batches) do
        mesh:release()
    end
    shader:release()
    canvas:release()
end

-- Functions that run every frame and must stay compilable (see the header).
local function noClosures(self)
    local util = require('jit.util')
    local Resources = require('source.engine.core.resources')
    local world = newWorld()
    local renderer = require('source.engine.graphics.pipeline.renderer').new(world.resources)
    local font = katsa.graphics.newFont(12)
    local canvas = katsa.graphics.newCanvas(4, 4)
    local node = world:create('Mesh3D', { name = 'Probe' })
    local hot = {
        ['Font:_lineQuads'] = font._lineQuads,
        ['Canvas:_resolve'] = canvas._resolve,
        ['Resources:imageVariant'] = Resources.imageVariant,
        ['Text.drawLabel'] = require('source.engine.ui.drawing.text').drawLabel,
        ['Modifiers.textStrokes'] = require('source.engine.ui.drawing.modifiers').textStrokes,
        ['Compositor.draw'] = require('source.engine.ui.drawing.compositor').draw,
        ['Triggers.step'] = require('source.engine.physics.3d.triggers').step,
        ['Physics:drawDebug'] = rawget(require('source.engine.physics.3d'), 'drawDebug'),
        ['Shadows:update'] = renderer.shadows.update,
        ['ShadowCache:scan'] = require('source.engine.graphics.shadows.shadowCache').scan,
        ['Gizmos:update'] = require('source.engine.graphics.debug.gizmos').update,
        ['particle lighting bind'] = require('source.engine.particles.3d.lighting').bind,
        ['WindowObject:deliverMessages'] = require('source.katsa.core.window.object').deliverMessages,
        ['Node destroy'] = require('source.engine.nodes.core.lifecycle').destroy,
        ['Node.adopt'] = require('source.engine.nodes.core.baseNode').adopt,
        ['Mesh:_bindAttributes'] = require('source.katsa.graphics.objects.vertexArrays')._bindAttributes,
    }
    local names = {}
    for name in pairs(hot) do
        names[#names + 1] = name
    end
    table.sort(names)
    for _, name in ipairs(names) do
        local fn = hot[name]
        self:check(
            type(fn) == 'function' and not util.funcinfo(fn).children,
            name .. ' defines no closure'
        )
    end
    node:destroy()
    renderer:release()
    font:release()
    canvas:release()
end

function Module.run(self)
    noClosures(self)
    vertexArrays(self)
    surfaceTextures(self)
    cascades(self)
    batching(self)
    lookups(self)
end

return Module
