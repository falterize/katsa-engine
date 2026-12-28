local unpack = require('../../math.array').unpack
local ipairs = require('../../math.array').ipairs
local pairs = require('../../math.array').pairs
local Programs = require('../../graphics.shaders.programs')
local Tags = require('../../graphics.shaders.tags')
local Samplers = require('../../graphics.shaders.samplers')
local CameraUniforms = require('../../graphics.shaders.cameraUniforms')
local SceneTextures = require('../../graphics.pipeline.sceneTextures')
local Velocity = require('../../graphics.pipeline.velocity')
local LayerPass = require('../../graphics.pipeline.layerPass')
local Prepass = require('../../graphics.pipeline.depthPrepass')
local Regions = require('../input.regions')
local State = require('../../graphics.state')
local EffectHistory = require('./effectHistory')
local ShaderNode = require('../../nodes.core.shaderNode')

-- Shader2D effects. An effect acts on its parent (the host): the host and its descendants are drawn
-- into a picture of their own, the host's effects process that picture in order, and the result is
-- laid over what was drawn before the host. Effects under the World2D itself process the whole
-- screen, and the 3D render too when their shader layer reaches Default3D.
--
-- While a frame is composited, `ui._current` is the canvas being drawn into and `ui._under` the
-- canvases below it (the scene canvas, then the pictures of the enclosing hosts and canvas groups).
-- Each entry maps its pixels to the scene canvas: scene = pixel * a + (bx, by); `color` is how the
-- canvas is laid over the one below (a canvas group's fade and tint), nil for unchanged.
local Compositor = {}

local function active(node)
    local world = node._sceneWorld
    if world and world.debug and world.debug.wireframe then
        return false
    end
    return node:isA('Shader2D') and ShaderNode.runs(node)
end

local function tagged(node)
    return rawget(node, '_tags') and Tags.has(node)
end

-- The frame's effects: `hosts[host]` lists the effects that act on `host` (an untagged effect acts
-- on its parent, a tagged one on the outermost nodes carrying its tag), `regionOf[effect]` the
-- hosts it acts on.
local function newFrame()
    return { effects = {}, tagged = {}, targets = {}, hosts = {}, regionOf = {} }
end

local function clear(list)
    for i = #list, 1, -1 do
        list[i] = nil
    end
end

local function host(frame, node, effect)
    local list = frame.hosts[node]
    if not list then
        list = {}
        frame.hosts[node] = list
    end
    list[#list + 1] = effect
    local regions = frame.regionOf[effect]
    if not regions then
        regions = {}
        frame.regionOf[effect] = regions
    end
    regions[#regions + 1] = node
end

-- Walks the visible interface: effects whose parent is drawn, and the nodes carrying a #shader- tag.
local function collect(ui, list, frame)
    for _, node in ipairs(list) do
        if node:isA('UINode') then
            if node.modifier then
                if active(node) then
                    local effects = frame.effects
                    effects[#effects + 1] = node
                    node._effectIndex = #effects
                    if tagged(node) then
                        frame.tagged[#frame.tagged + 1] = node
                    else
                        host(frame, node.parent, node)
                    end
                end
            elseif
                node.visible ~= false
                and not node._layoutCollapsed
                and (not node.ui or ui:layerVisible(node))
            then
                if tagged(node) then
                    frame.targets[#frame.targets + 1] = node
                end
                collect(ui, node.children, frame)
            end
        end
    end
end

-- Whether `target` is the outermost node `effect` reaches: its picture already holds the
-- descendants that inherit the tag, so only this node runs the effect.
function Compositor.isTagRoot(effect, target)
    return Tags.applies(effect, target)
        and not (target.parent and Tags.applies(effect, target.parent))
end

-- Releases the compositor's canvases and shaders with the UI. Kept out of `canvas`, which runs for
-- every effect in every frame: LuaJIT does not compile a function that defines a closure on any of
-- its return paths (bytecode UCLO).
local function releaseWithNode(ui)
    ui._compositorCleanup = true
    ui:onDestroy(function()
        for _, name in ipairs({
            '_sceneCanvas',
            '_postSnapshot',
            '_postUnder',
            '_adjustShader',
            '_skipCoverage',
            '_restoreShader',
        }) do
            if ui[name] then
                ui.resources:releaseOwned(ui[name])
                ui[name] = nil
            end
        end
        for _, pooled in pairs(ui._hostCanvases or {}) do
            ui.resources:releaseOwned(pooled)
        end
        ui._hostCanvases = nil
        for _, mask in pairs(ui._skipMasks or {}) do
            ui.resources:releaseOwned(mask)
        end
        ui._skipMasks = nil
    end)
end

local function canvas(ui, key, w, h, density, msaa)
    density = density or katsa.graphics.getDPIScale()
    msaa = msaa or 0
    if not ui._compositorCleanup then
        releaseWithNode(ui)
    end
    local store = type(key) == 'number' and ui._skipMasks or ui
    local old = store[key]
    if
        not old
        or old:getWidth() ~= w
        or old:getHeight() ~= h
        or old:getDPIScale() ~= density
        or math.max(old:getMSAA(), 1) ~= math.max(msaa, 1)
    then
        if old then
            ui.resources:releaseOwned(old)
        end
        old = ui.resources:own(katsa.graphics.newCanvas(w, h, { dpiscale = density, msaa = msaa }))
        store[key] = old
    end
    return old
end

-- The picture of a host at nesting depth `depth`: hosts side by side share one, nested hosts each
-- need their own while the outer one is being drawn.
local function hostCanvas(ui, depth, w, h, density)
    ui._hostCanvases = ui._hostCanvases or {}
    local pool = ui._hostCanvases
    local old = pool[depth]
    if not old or old:getWidth() ~= w or old:getHeight() ~= h or old:getDPIScale() ~= density then
        if old then
            ui.resources:releaseOwned(old)
        end
        old = ui.resources:own(katsa.graphics.newCanvas(w, h, { dpiscale = density }))
        pool[depth] = old
    end
    return old
end

local function reset()
    local g = katsa.graphics
    g.origin()
    g.setScissor()
    g.setStencilTest()
    g.setDepthMode()
    g.setShader()
    g.setMeshCullMode('none')
    g.setColor(1, 1, 1, 1)
    g.setBlendMode('alpha', 'premultiplied')
end

-- The state the interface is painted in: as reset(), with straight-alpha blending (fonts and
-- images are not premultiplied). Every paint pass of the World2D starts from it.
local function interfaceState()
    reset()
    katsa.graphics.setBlendMode('alpha', 'alphamultiply')
end

-- The plane's Adjustments (World2D Environment), or nil while they are off.
local function adjustments(ui)
    local values = ui.environment and ui.environment.adjustments
    return values and values.enabled == true and values or nil
end

local function adjustShader(ui, values)
    if not ui._adjustShader then
        ui._adjustShader =
            ui.resources:own((Programs.compile('assets/shaders/engine/post/adjust2D.glsl')))
    end
    ui._adjustShader:send('adjust', { values.brightness, values.contrast, values.saturation })
    return ui._adjustShader
end

local itemTemplate = 'assets/shaders/engine/canvas/item.glsl'

local function release(ui, node)
    if node._postShader then
        ui.resources:releaseOwned(node._postShader)
        node._postShader, node._postProgram = nil, nil
    end
end

-- Parses and compiles a Shader2D's file into the canvas_item program.
local function build(ui, node)
    local parsed = Programs.parse(ui.resources:canonical(node.shaderPath), 'canvas_item')
    local compiled, program = Programs.compile(itemTemplate, { shaders = { parsed } })
    ui.resources:own(compiled)
    for name in pairs(node.uniforms) do
        if not program.uniforms['s1_' .. name] then
            error(
                ('Shader2D %s sets uniform "%s" that %s does not declare'):format(
                    tostring(node.name),
                    name,
                    node.shaderPath
                )
            )
        end
    end
    return compiled, program
end

-- Compiles the node's canvas_item shader when its path changes and uploads its uniforms:
-- the engine's frame values, then the node's `uniforms` over the defaults the file declares.
-- Returns nothing while the file does not compile (journaled once, see Programs.attempt).
local function shader(ui, node)
    if node._shaderPath ~= node.shaderPath then
        release(ui, node)
        node._shaderPath = node.shaderPath
        local compiled, program = Programs.attempt(ui.resources, node, build, ui, node)
        if not compiled then
            return nil
        end
        node._postShader = compiled
        node._postProgram = program
        node._postScreenUniform, node._postDepthUniform = nil, nil
        node._postVelocityUniform, node._postHistoryUniform = nil, nil
        node._postLayerUniform, node._postLayerDepthUniform = nil, nil
        for name, meta in pairs(program.uniforms) do
            local hints = meta.info.hints
            if hints.hint_screen_texture then
                node._postScreenUniform = name
            elseif hints.hint_depth_texture then
                node._postDepthUniform = name
            elseif hints.hint_velocity_texture then
                node._postVelocityUniform = name
            elseif hints.hint_history_texture then
                node._postHistoryUniform = name
            elseif hints.hint_layer_texture then
                node._postLayerUniform = name
            elseif hints.hint_layer_depth_texture then
                node._postLayerDepthUniform = name
            end
        end
        node:onDestroy(function()
            release(ui, node)
        end)
    end
    local s = node._postShader
    if not s then
        return nil
    end
    if s:hasUniform('shaderAmount') then
        s:send('shaderAmount', 1 - node.transparency)
    end
    if s:hasUniform('time') then
        s:send('time', ui.time)
    end
    local program = node._postProgram
    for compiled, meta in pairs(program.uniforms) do
        local value = node.uniforms[meta.name]
        if value == nil then
            value = program.defaults[compiled]
        end
        if value ~= nil and s:hasUniform(compiled) then
            if meta.info.sampler then
                value = Samplers.resolve(ui.resources, value, meta.info)
            end
            if value ~= nil then
                s:send(compiled, value)
            end
        end
    end
    return s
end

local function layerWorld(ui)
    return ui._sceneWorld or ui.owner and ui.owner._world
end

-- Layer groups of Shader2D effects. An effect acts on the interface nodes whose layer group
-- interacts with its own `layerGroup` (as a camera sees); a node it skips is left out of its
-- picture and painted over its result. With several effects on one parent a node waits for the last
-- effect that skips it (a group covers the node's descendants). The stage of a node is that
-- effect's index, 0 when every effect takes it; each pass paints one stage (ui/drawing/drawing.lua).
-- Returns nil when every effect takes every group, so the common case draws as before.
local function stageFilter(ui, effects)
    local world = layerWorld(ui)
    local registry = world and world.layerGroups
    if not registry then
        return nil
    end
    local groups, skipping = {}, false
    for i, effect in ipairs(effects) do
        local own = registry:canonical(effect.layerGroup or 'Default')
        groups[i] = own
        for _, name in ipairs(registry.names) do
            if not registry:interacts(own, name) then
                skipping = true
            end
        end
    end
    if not skipping then
        return nil
    end
    return {
        pass = 0,
        inherited = 0,
        stageOf = function(node)
            local group = node.layerGroup
            if not group then
                return 0
            end
            for i = #groups, 1, -1 do
                if not registry:interacts(groups[i], group) then
                    return i
                end
            end
            return 0
        end,
    }
end

local function pushFilter(ui, filter)
    local list = ui._paintFilters or {}
    ui._paintFilters = list
    list[#list + 1] = filter
end

local function popFilter(ui)
    local list = ui._paintFilters
    list[#list] = nil
    if not list[1] then
        ui._paintFilters = nil
    end
end

-- Whether the effect's shader layer reaches the 3D render under the interface.
local function reaches3D(ui, effect)
    local world = layerWorld(ui)
    return world ~= nil
        and world.shaderLayers ~= nil
        and world.shaderLayers:affects3D(effect.shaderLayer, world.shaderNodes)
        and ui._sceneBackground ~= nil
end

-- 3D objects that effects on the World2D skip. An effect whose shader layer reaches the 3D render
-- processes that frame as one picture; the visible opaque objects whose layer group (or an
-- ancestor's) its own does not reach are put back from the unprocessed frame after it. As with
-- interface nodes, an object waits for the last effect that skips it: it is put back after every
-- effect up to that one, and the effects after it process it. The pixels come from a mask of those
-- objects drawn again against the frame's own depth (Prepass.drawVisible): no second render, and
-- nothing at all while no effect skips a group or no skipped object is on screen.
-- Returns { [i] = mask after effect i } or nil.
local function skipped3D(ui, effects)
    local renderer = ui.backgroundRenderer
    local world = renderer and renderer.camera and renderer.world
    local registry = world and world.layerGroups
    if not (registry and renderer.depth and renderer.opaque and ui._sceneBackground) then
        return nil
    end
    local skipping, touches, any = {}, {}, false
    for i, effect in ipairs(effects) do
        local reaches = reaches3D(ui, effect)
        -- After an effect that reaches the 3D render the scene picture holds it, so every later
        -- effect processes it too.
        touches[i] = reaches or touches[i - 1] or false
        if reaches then
            local own = registry:canonical(effect.layerGroup or 'Default')
            for _, name in ipairs(registry.names) do
                if not registry:interacts(own, name) then
                    skipping[i], any = true, true
                    break
                end
            end
        end
    end
    if not any then
        return nil
    end
    local lists, last = {}, 0
    for _, object in ipairs(renderer.opaque) do
        for i = #effects, 1, -1 do
            if skipping[i] and not ShaderNode.reaches(world, effects[i], object) then
                local list = lists[i] or {}
                lists[i] = list
                list[#list + 1] = object
                last = math.max(last, i)
                break
            end
        end
    end
    if last == 0 then
        return nil
    end
    -- After effect i: the objects of its own list and of every later one. The lists only grow
    -- towards the first effect, so a mask is drawn again only where a list adds objects.
    ui._skipMasks = ui._skipMasks or {}
    local w, h = renderer.canvas:getDimensions()
    local masks, objects, current, count = {}, {}, nil, 0
    for i = last, 1, -1 do
        for _, object in ipairs(lists[i] or {}) do
            objects[#objects + 1] = object
            current = nil
        end
        if touches[i] then
            if not current then
                count = count + 1
                current = canvas(
                    ui,
                    count,
                    w,
                    h,
                    renderer.canvas:getDPIScale(),
                    renderer.canvas:getMSAA()
                )
                Prepass.drawVisible(renderer, current, objects)
            end
            masks[i] = current
        end
    end
    return masks
end

-- Puts the skipped 3D objects back over the scene canvas after a root effect: `mask` says where
-- they are visible, `coverage` holds the interface painted over the 3D frame so far.
local function restore3D(ui, mask, coverage)
    local g = katsa.graphics
    if not ui._restoreShader then
        ui._restoreShader =
            ui.resources:own((Programs.compile('assets/shaders/engine/post/restore3D.glsl')))
    end
    local shader = ui._restoreShader
    shader:send('background', ui._sceneBackground)
    shader:send('mask', mask)
    g.push('all')
    g.origin()
    g.setScissor()
    g.setStencilTest()
    g.setShader(shader)
    g.setColor(1, 1, 1, 1)
    g.setBlendMode('alpha', 'premultiplied')
    g.draw(coverage)
    g.flushBatch()
    g.pop()
end

-- Draws `entry.canvas` (pixels mapped to the scene canvas by a, bx, by) into the current canvas,
-- whose pixels map by `into`.
local function drawMapped(entry, into)
    local g = katsa.graphics
    local scale = entry.a / into.a
    local color = entry.color
    if color then
        g.setColor(color[1], color[2], color[3], color[4])
    else
        g.setColor(1, 1, 1, 1)
    end
    g.draw(
        entry.canvas,
        (entry.bx - into.bx) / into.a,
        (entry.by - into.by) / into.a,
        0,
        scale * (entry.sx or 1),
        scale * (entry.sy or 1)
    )
end

-- The picture under the host (`hint_screen_texture`), in the pixels of the current canvas: the 3D
-- render when the effect's layer reaches it, then the scene canvas and the enclosing pictures as
-- they are so far. Built only for shaders that read it.
local function underPicture(ui, w, h, density, with3D)
    local g = katsa.graphics
    local picture = canvas(ui, '_postUnder', w, h, density)
    local into = ui._current
    g.push('all')
    g.setCanvas(picture)
    reset()
    g.clear(0, 0, 0, 0)
    if with3D then
        local background, scene = ui._sceneBackground, ui._sceneColor
        drawMapped({
            canvas = background,
            a = 1,
            bx = 0,
            by = 0,
            sx = scene:getWidth() / background:getWidth(),
            sy = scene:getHeight() / background:getHeight(),
        }, into)
    end
    for _, entry in ipairs(ui._under) do
        drawMapped(entry, into)
    end
    g.flushBatch()
    g.pop()
    return picture
end

-- Appends the nodes below `region` that a tagged `effect` does not reach (subtrees included).
local function excluded(effect, region, out)
    for _, child in ipairs(region.children) do
        if child:isA('UINode') and not child.modifier and child.visible ~= false then
            if Tags.applies(effect, child) then
                excluded(effect, child, out)
            else
                out[#out + 1] = child
            end
        end
    end
end

-- The parts of the host rectangle (canvas pixels) where `effect` runs: the rectangle minus the
-- hosts of effects whose layers win over its own, and, for a tagged effect, minus the descendants
-- its tag leaves out.
local function cuts(ui, frame, effect, region, rect)
    local world = layerWorld(ui)
    local masks = {}
    for _, upper in ipairs(world and frame.effects or {}) do
        if
            upper ~= effect and world.shaderLayers:suppresses(upper.shaderLayer, effect.shaderLayer)
        then
            for _, node in ipairs(frame.regionOf[upper] or {}) do
                masks[#masks + 1] = node
            end
        end
    end
    if tagged(effect) then
        excluded(effect, region, masks)
    end
    local g = katsa.graphics
    local list = { rect }
    for _, node in ipairs(masks) do
        if node == ui or node == ui.owner then
            return {}
        end
        local x1, y1 = g.transformPoint(node._x, node._y)
        local x2, y2 = g.transformPoint(node._x + node._width, node._y + node._height)
        list = Regions.subtract(list, { x1, y1, x2 - x1, y2 - y1 })
    end
    return list
end

-- Sends the engine textures the effect declares: depth, velocity, layer passes, history.
local function sendSceneTextures(ui, effect, program, with3D, input)
    local renderer = with3D and ui.backgroundRenderer
    local camera = renderer and renderer.camera
    local depthUniform = effect._postDepthUniform
    if depthUniform and program:hasUniform(depthUniform) then
        if camera then
            program:send(depthUniform, SceneTextures.depth(renderer))
            CameraUniforms.sendDepth(program, camera)
        else
            program:send(depthUniform, ui.resources:image('white'))
        end
    end
    local velocityUniform = effect._postVelocityUniform
    if velocityUniform and program:hasUniform(velocityUniform) then
        program:send(velocityUniform, camera and Velocity.get(renderer) or Velocity.zero(ui))
    end
    local layerUniform, layerDepthUniform = effect._postLayerUniform, effect._postLayerDepthUniform
    if layerUniform or layerDepthUniform then
        local world = camera and renderer.world
        local mask = world and LayerPass.mask(world, effect.viewLayers)
        local color, depth
        if mask then
            color, depth = LayerPass.get(ui, renderer, mask)
        end
        if layerUniform and program:hasUniform(layerUniform) then
            program:send(layerUniform, color or LayerPass.empty(ui))
        end
        if layerDepthUniform and program:hasUniform(layerDepthUniform) then
            program:send(layerDepthUniform, depth or ui.resources:image('white'))
        end
    end
    local historyUniform = effect._postHistoryUniform
    if historyUniform and program:hasUniform(historyUniform) then
        program:send(historyUniform, EffectHistory.get(effect, input))
    end
end

-- Limits drawing to `part` inside the scissor that was set (cx, cy, cw, ch; none when cx is nil).
-- A module-level function: a closure made for every effect would keep LuaJIT from compiling the
-- effect pass (bytecode UCLO).
local function clipTo(part, cx, cy, cw, ch)
    local g = katsa.graphics
    g.setScissor()
    if cx then
        g.setScissor(cx, cy, cw, ch)
    end
    g.intersectScissor(unpack(part))
end

-- Runs one effect over `rect` (canvas pixels) of `picture`, the host's own picture.
--   root    the host is the World2D: the picture is the scene canvas, and the 3D render belongs to
--           it when the layer reaches Default3D.
--   final   the canvas the host is laid over, for the last effect of a host: the result is blended
--           straight onto it and the rest of the picture is laid over it unchanged. Without it the
--           result replaces the rectangle in the picture.
-- Returns false when the effect did not run (no program, or nothing of it left uncovered).
local function run(ui, frame, effect, region, picture, rect, root, final)
    local program = shader(ui, effect)
    if not program then
        return false
    end
    local list = cuts(ui, frame, effect, region, rect)
    if not list[1] then
        return false
    end
    local g = katsa.graphics
    local w, h = picture:getDimensions()
    local density = picture:getDPIScale()
    local with3D = reaches3D(ui, effect)
    local own3D = root and with3D
    local history = effect._postHistoryUniform ~= nil
    if history then
        final = nil
    end
    -- The input: the picture itself when the result goes to another canvas, otherwise a copy (a
    -- canvas cannot be read while it is drawn into); for the World2D on a layer reaching the 3D
    -- render, the 3D render with the picture over it.
    local input = picture
    if own3D or not final then
        input = canvas(ui, '_postSnapshot', w, h, density)
        g.push('all')
        g.setCanvas(input)
        reset()
        g.clear(0, 0, 0, 0)
        if own3D then
            local background = ui._sceneBackground
            g.draw(background, 0, 0, 0, w / background:getWidth(), h / background:getHeight())
        end
        g.draw(picture)
        g.flushBatch()
        g.pop()
        State.reapplyScissor()
    end
    local screenUniform = effect._postScreenUniform
    local readsUnder = screenUniform ~= nil and program:hasUniform(screenUniform)
    if readsUnder then
        local under = underPicture(ui, w, h, density, with3D)
        program:send(screenUniform, under)
        if program:hasUniform('underTexture') then
            program:send('underTexture', under)
        end
    end
    if program:hasUniform('readsUnder') then
        program:send('readsUnder', readsUnder)
    end
    -- The picture already covers everything (the opaque 3D render under the World2D's interface):
    -- the result needs no coverage limit.
    if program:hasUniform('coverageFree') then
        program:send('coverageFree', own3D)
    end
    sendSceneTextures(ui, effect, program, with3D, input)
    local x, y, rw, rh = rect[1], rect[2], rect[3], rect[4]
    if program:hasUniform('canvasSize') then
        program:send('canvasSize', { w, h })
    end
    if program:hasUniform('regionOrigin') then
        program:send('regionOrigin', { x, y })
    end
    if program:hasUniform('regionExtent') then
        program:send('regionExtent', { rw, rh })
    end
    if program:hasUniform('regionRadius') then
        local radius = region._rounded and region._width > 0 and region._radius * rw / region._width
        program:send('regionRadius', radius or 0)
    end
    effect._effectQuad = effect._effectQuad or effect:own(g.newQuad(x, y, rw, rh, w, h))
    effect._effectQuad:setViewport(x, y, rw, rh, w, h)
    local cx, cy, cw, ch = g.getScissor()
    g.flushBatch()
    g.push('all')
    if not final then
        -- Into the host's own picture: the target's corner masks do not apply there.
        g.setCanvas({ picture, stencil = true })
        g.setStencilTest()
    end
    g.origin()
    g.setColor(1, 1, 1, 1)
    g.setBlendMode(final and 'alpha' or 'replace', 'premultiplied')
    g.setShader(program)
    for _, part in ipairs(list) do
        clipTo(part, cx, cy, cw, ch)
        g.draw(input, effect._effectQuad, x, y)
    end
    g.setShader()
    if final then
        -- The rest of the host's picture (outside the effect, or where a winning layer cut it out).
        local rest = { { 0, 0, w, h } }
        for _, part in ipairs(list) do
            rest = Regions.subtract(rest, part)
        end
        for _, part in ipairs(rest) do
            clipTo(part, cx, cy, cw, ch)
            g.draw(picture)
        end
    end
    g.flushBatch()
    g.pop()
    State.reapplyScissor()
    if history then
        EffectHistory.store(effect, picture, x, y, rw, rh)
    end
    return true
end

-- Draws `node` (a host: some effects act on it) into a picture of its own, runs its effects on it in
-- order, and lays the result over the canvas being drawn. Called by UI:drawNode.
function Compositor.host(ui, node, effects)
    local g = katsa.graphics
    local outer = ui._current
    local target = outer.canvas
    local w, h = target:getDimensions()
    local density = target:getDPIScale()
    local depth = #ui._under + 1
    local picture = hostCanvas(ui, depth, w, h, density)
    local x1, y1 = g.transformPoint(node._x, node._y)
    local x2, y2 = g.transformPoint(node._x + node._width, node._y + node._height)
    g.flushBatch()
    g.push('all')
    g.setCanvas({ picture, stencil = true })
    local sx, sy, sw, sh = g.getScissor()
    g.setScissor()
    g.setStencilTest()
    g.clear(0, 0, 0, 0, 0)
    if sx then
        g.setScissor(sx, sy, sw, sh)
    end
    local level, stack = ui._stencilLevel, ui._stencilStack
    ui._stencilLevel, ui._stencilStack = 0, {}
    ui._under[depth] = outer
    local current = { canvas = picture, a = outer.a, bx = outer.bx, by = outer.by }
    ui._current = current
    local filter = stageFilter(ui, effects)
    if filter then
        pushFilter(ui, filter)
    end
    node._hosting = true
    ui:drawNode(node)
    node._hosting = nil
    ui._stencilLevel, ui._stencilStack = level, stack
    g.flushBatch()
    g.pop()
    -- Masks of rounded ancestors can be lost across target switches: put them back before the
    -- result is laid over the target.
    State.restoreUIStencil(ui)
    local rect = { x1, y1, math.max(0, x2 - x1), math.max(0, y2 - y1) }
    local frame = ui._effectFrame
    local laid = false
    -- While the effects run, the outer canvas stays in the stack: it is part of what is under the
    -- host (hint_screen_texture).
    for i, effect in ipairs(effects) do
        if run(ui, frame, effect, node, picture, rect, false, i == #effects and target or nil) then
            laid = i == #effects and effect._postHistoryUniform == nil
        end
        -- The nodes this effect is the last to skip go over its result, so the effects after it
        -- process them. After the last effect they go over the target, below.
        if filter and i < #effects then
            filter.pass = i
            g.push('all')
            g.setCanvas({ picture, stencil = true })
            g.setStencilTest()
            ui._stencilLevel, ui._stencilStack = 0, {}
            ui._current = current
            node._hosting = true
            ui:drawNode(node)
            node._hosting = nil
            ui._stencilLevel, ui._stencilStack = level, stack
            g.flushBatch()
            g.pop()
            State.restoreUIStencil(ui)
        end
    end
    ui._current = outer
    ui._under[depth] = nil
    if not laid then
        g.push('all')
        g.origin()
        g.setShader()
        g.setColor(1, 1, 1, 1)
        g.setBlendMode('alpha', 'premultiplied')
        g.draw(picture)
        g.flushBatch()
        g.pop()
    end
    if filter then
        filter.pass = #effects
        node._hosting = true
        ui:drawNode(node)
        node._hosting = nil
        popFilter(ui)
    end
end

-- A canvas group drawn offscreen inside a composited frame: its canvas joins the stack, so the
-- hosts inside it see what is under them. `rx, ry` is the group's corner in interface units,
-- `density` its pixels per unit, `color` its fade and tint as it will be laid over the target.
-- Returns the token for `leaveGroup`, or nil outside a composited frame.
function Compositor.enterGroup(ui, groupCanvas, rx, ry, density, color)
    local outer = ui._current
    if not outer then
        return nil
    end
    local g = katsa.graphics
    -- The transform before the group's own: interface units to the outer canvas's pixels.
    local ox, oy = g.transformPoint(0, 0)
    local px = g.transformPoint(1, 0)
    local k = px - ox
    local depth = #ui._under + 1
    ui._under[depth] = outer
    ui._current = {
        canvas = groupCanvas,
        a = k * outer.a / density,
        bx = (rx * k + ox) * outer.a + outer.bx,
        by = (ry * k + oy) * outer.a + outer.by,
        color = color,
    }
    return depth
end

function Compositor.leaveGroup(ui, depth)
    if depth then
        ui._current = ui._under[depth]
        ui._under[depth] = nil
    end
end

-- Effects run by layer priority, then z-index, then creation order. `_effectPriority` is set just
-- before sorting: a comparator closed over the world, made in every frame, would keep LuaJIT from
-- compiling `Compositor.draw` (bytecode FNEW).
local function byOrder(a, b)
    if a._effectPriority ~= b._effectPriority then
        return a._effectPriority < b._effectPriority
    end
    if a.zIndex ~= b.zIndex then
        return a.zIndex < b.zIndex
    end
    return a._effectIndex < b._effectIndex
end

function Compositor.draw(ui, draw)
    local frame = ui._effectFrame or newFrame()
    ui._effectFrame = frame
    clear(frame.effects)
    clear(frame.tagged)
    clear(frame.targets)
    for key in pairs(frame.hosts) do
        frame.hosts[key] = nil
    end
    for key in pairs(frame.regionOf) do
        frame.regionOf[key] = nil
    end
    collect(ui, ui.children, frame)
    for _, effect in ipairs(frame.tagged) do
        for _, target in ipairs(frame.targets) do
            if Compositor.isTagRoot(effect, target) then
                host(frame, target, effect)
            end
        end
    end
    local world = layerWorld(ui)
    if world then
        local layers = world.shaderLayers
        for _, list in pairs(frame.hosts) do
            if list[2] then
                for _, effect in ipairs(list) do
                    effect._effectPriority = layers:priority(effect.shaderLayer)
                end
                table.sort(list, byOrder)
            end
        end
    end
    local alpha = 1 - math.max(0, math.min(1, ui.transparency or 0))
    if alpha <= 0 or ui.visible == false then
        return
    end
    local adjust = adjustments(ui)
    if #frame.effects == 0 and alpha == 1 and not adjust or ui._compositing then
        return draw(ui)
    end
    local g = katsa.graphics
    local target = g.getCanvas()
    local w, h = g.getDimensions()
    if target then
        w, h = target:getDimensions()
    end
    local scene =
        canvas(ui, '_sceneCanvas', w, h, target and target:getDPIScale() or g.getDPIScale())
    g.push('all')
    g.setCanvas({ scene, stencil = true })
    g.clear(0, 0, 0, 0, 0)
    -- The scene canvas holds the interface (and the 2D world) only. The 3D render underneath (the
    -- target, or the UI background) joins the pictures of effects whose layer reaches Default3D.
    interfaceState()
    ui._compositing = true
    ui._sceneColor = scene
    ui._sceneBackground = target or ui.backgroundCanvas
    ui._current = { canvas = scene, a = 1, bx = 0, by = 0 }
    ui._under = {}
    ui._hostEffects = frame.hosts
    -- Effects on the World2D skip the interface nodes of the groups they do not reach: those are
    -- painted after them (stageFilter).
    local rootFilter = frame.hosts[ui.owner or ui] and stageFilter(ui, frame.hosts[ui.owner or ui])
    if rootFilter then
        pushFilter(ui, rootFilter)
    end
    draw(ui)
    -- Effects on the World2D itself process the whole screen.
    local rootEffects = frame.hosts[ui.owner or ui]
    if rootEffects then
        g.flushBatch()
        g.push('all')
        reset()
        g.translate(ui.offsetX, ui.offsetY)
        g.scale(ui.scale)
        local rect = { 0, 0, w, h }
        local masks = skipped3D(ui, rootEffects)
        local coverage
        if masks then
            -- The interface over the 3D frame before the effects run: where it covers a skipped
            -- object, its processed colour stays.
            coverage = canvas(ui, '_skipCoverage', w, h, scene:getDPIScale())
            g.push('all')
            g.setCanvas(coverage)
            g.origin()
            g.setScissor()
            g.setStencilTest()
            g.setShader()
            g.setColor(1, 1, 1, 1)
            g.setBlendMode('replace', 'premultiplied')
            g.draw(scene)
            g.flushBatch()
            g.pop()
        end
        for i, effect in ipairs(rootEffects) do
            if
                run(ui, frame, effect, ui.owner or ui, scene, rect, true, nil)
                and masks
                and masks[i]
            then
                restore3D(ui, masks[i], coverage)
            end
            -- The interface nodes this effect is the last to skip, over its result (and over the
            -- 3D objects put back after a later effect).
            if rootFilter then
                rootFilter.pass = i
                g.push('all')
                interfaceState()
                draw(ui)
                g.flushBatch()
                g.pop()
                if coverage and i < #rootEffects then
                    g.push('all')
                    g.setCanvas({ coverage, stencil = true })
                    interfaceState()
                    draw(ui)
                    g.flushBatch()
                    g.pop()
                end
            end
        end
        g.pop()
    end
    if rootFilter then
        popFilter(ui)
    end
    ui._compositing = false
    ui._sceneColor, ui._sceneBackground = nil, nil
    ui._current, ui._under, ui._hostEffects = nil, nil, nil
    g.flushBatch()
    g.pop()
    State.reapplyScissor()
    g.push('all')
    reset()
    g.setColor(alpha, alpha, alpha, alpha)
    if adjust then
        g.setShader(adjustShader(ui, adjust))
    end
    g.draw(scene)
    g.flushBatch()
    g.pop()
    State.reapplyScissor()
end

return Compositor
