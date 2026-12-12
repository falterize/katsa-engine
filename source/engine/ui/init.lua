local ipairs = require('../math.array').ipairs
local pairs = require('../math.array').pairs
local unpack = require('../math.array').unpack
local Node = require('../nodes')
local Clock = require('../world.simulation.clock')
require('./nodes')

local UI = Node.getClass('World2D')
UI.__index = UI

function UI.new(width, height, resources)
    assert(
        width > 0 and height > 0 and resources,
        'UI requires positive dimensions and a resource scope'
    )
    local self = setmetatable({
        width = width,
        height = height,
        resources = resources,
        children = {},
        fonts = {},
        scale = 1,
        offsetX = 0,
        offsetY = 0,
        density = 1,
        layoutMode = 'Viewport',
        time = 0,
        revision = 0,
        animated = false,
    }, UI)
    self._stencilRectangle = function()
        local n = self._stencilNode
        katsa.graphics.rectangle('fill', n._x, n._y, n._width, n._height, n._radius)
    end
    self._clearStencil = function() end
    Node.adopt(self, 'World2D')
    Node.instantiate('Environment', {}, self, self)
    self.content = self:canvasGroup({ name = 'HUD', size = { 1, 0, 1, 0 } })
    return self
end

function UI.newBillboard(world, settings)
    return require('source.engine.ui.spatial.billboard').new(world, settings)
end

function UI:invalidate()
    self.revision = self.revision + 1
end

function UI:invalidatePaint()
    local arranged = self._layoutRevision == self.revision
    self.revision = self.revision + 1
    if arranged then
        self._layoutRevision = self.revision
    end
end

function UI:layerVisible(node)
    local Layers = require('source.engine.world.rendering.visibilityLayers')
    local world = self._sceneWorld or self.owner and (self.owner._world or self.owner._sceneWorld)
    return Layers.visible(world, node, Layers.viewer(self, node))
end

function UI:validateParent(node, parent)
    assert(
        parent and parent._node and not parent.destroyed,
        'UI nodes require an explicit live parent'
    )
    local class = node._registeredClass
        or node._class
        or Node.getClass(node.className or 'Frame', self)
    if class.modifier then
        assert(
            (parent:isA('UINode') or parent == self.owner) and not parent.modifier,
            'UI modifiers require a visual UI element parent'
        )
    end
    local spatial = parent
    while spatial and not spatial:isA('Node2D') and not spatial:isA('World2D') do
        spatial = spatial.parent
    end
    if spatial and spatial:isA('Node2D') then
        assert(spatial._plane == self, 'Spatial widgets must retain their World2D owner')
        return
    end
    if node.className == 'CanvasGroup' then
        assert(
            parent == self
                or parent == self.owner
                or (parent.ui == self and parent:isA('UINode') and not parent.modifier),
            'CanvasGroup requires its World2D owner or another CanvasGroup'
        )
    else
        local root = parent
        while
            root
            and not root:isA('CanvasGroup')
            and not (root:isA('BillboardUI') or root:isA('SurfaceUI'))
        do
            root = root.parent
        end
        assert(
            root and (root == self.owner or root.ui == self),
            'UI widgets require a CanvasGroup or BillboardUI ancestor from their UI owner'
        )
    end
end

function UI:add(node, parent)
    self:validateParent(node, parent)
    self.order = (self.order or 0) + 1
    node._order = self.order
    node.zIndex = node.zIndex or 0
    Node.adopt(node, node.className or 'Frame')
    assert(node:isA('UINode'), 'UI:add requires a UINode instance')
    node.children = node.children or {}
    node.enabled = node.enabled ~= false
    require('source.engine.ui.layout.metrics').resolve(
        node.size,
        0,
        0,
        node.sizeRelativeTo or node.relativeTo
    )
    node.ui = self
    node.parent = parent
    if node:isA('UICorner') or node:isA('UIStroke') then
        self.hasCorners = true
    end
    if node.material and node.material.animated then
        self.animated = true
    end
    self:invalidate()
    return node
end

function UI:canvasGroup(settings, parent)
    return self:create('CanvasGroup', settings, parent or self)
end

function UI:bindBillboard(owner)
    assert(
        owner:isA('BillboardUI') or owner:isA('SurfaceUI'),
        'UI owner must be a BillboardUI or SurfaceUI'
    )
    self.content:destroy()
    -- World-space UI retains a flattened visual hierarchy for compatibility.
    -- Its required Environment belongs to the host while the World2D owns its settings.
    self.environment._environmentOwner = owner
    self.environment.parent = owner
    self.owner, self.content, self.children = owner, owner, owner.children
end

function UI:container(settings, parent)
    return self:create('Frame', settings, parent)
end

function UI:text(settings, parent)
    return self:create('Label', settings, parent)
end

function UI:image(settings, parent)
    return self:create('ImageRect', settings, parent)
end

function UI:video(settings, parent)
    return self:create('VideoFrame', settings, parent)
end

-- A clickable text: a Label with the theme's button look and a Button2D inside. Connect
-- `press`/`click` on the returned Label, or on its Button2D child (`node._button2D`).
function UI:labelButton(settings, parent)
    settings = settings or {}
    if settings.backgroundColor == nil then
        settings.backgroundColor = { unpack(require('source.engine.ui.style.theme').button) }
        if settings.backgroundTransparency == nil then
            settings.backgroundTransparency = 0
        end
    end
    local node = self:create('Label', settings, parent)
    self:create('Button2D', {}, node)
    return node
end

function UI:slider(settings, parent)
    return self:create('Slider', settings, parent)
end

function UI:scroll(settings, parent)
    return self:create('ScrollFrame', settings, parent)
end

function UI:set(node, values)
    for key, value in pairs(values) do
        node[key] = value
    end
    self:invalidate()
    return node
end

function UI:remove(node)
    node:destroy()
    self:invalidate()
end

function UI.udim2(scaleX, offsetX, scaleY, offsetY)
    return require('source.engine.math.udim2').new(scaleX, offsetX, scaleY, offsetY)
end

function UI:bindWorld(world)
    assert(not self._sceneWorld or self._sceneWorld == world, 'UI cannot move between scene scopes')
    world.uis = world.uis or {}
    local found = false
    for _, ui in ipairs(world.uis) do
        if ui == self then
            found = true
        end
    end
    if not found then
        world.uis[#world.uis + 1] = self
        self:onDestroy(function()
            for i, ui in ipairs(world.uis) do
                if ui == self then
                    table.remove(world.uis, i)
                    break
                end
            end
        end)
    end
    if not self.owner then
        self.parent = world._node
    end
    self.nodeTypes = world.nodeTypes or {}
    world.nodeTypes = self.nodeTypes
    require('source.engine.nodes.core.hierarchy').bind(self, world.nodeTree, world)
    return self
end

function UI:create(className, properties, parent)
    properties = properties or {}
    local class = Node.getClass(className, self)
    if class._types.Node2D or class._types.Constraint2D then
        parent = parent or self
    end
    local node = Node.instantiate(className, properties, parent, self)
    if node._class.registrationWorld and node._class.scriptUpdate then
        node:setProcess(true)
    end
    return node
end

function UI:setCurrentCamera(camera)
    assert(
        camera == nil or camera:isA('Camera2D') and camera._plane == self and not camera.destroyed,
        'Camera2D must belong to this World2D'
    )
    rawset(self, '_currentCamera', camera)
    return camera
end

UI.setCamera2D = UI.setCurrentCamera

function UI:screenToWorld2D(x, y)
    x, y = (x - self.offsetX) / self.scale, (y - self.offsetY) / self.scale
    if self.currentCamera then
        return self.currentCamera:screenToWorld(x, y, self.width, self.height)
    end
    return x, self.height - y
end

function UI:worldToScreen2D(x, y)
    if self.currentCamera then
        x, y = self.currentCamera:worldToScreen(x, y, self.width, self.height)
    else
        y = self.height - y
    end
    return x * self.scale + self.offsetX, y * self.scale + self.offsetY
end

-- Nearest hit of a segment against this world's bodies: `hit.node`, `hit.collider`,
-- `hit.position`, `hit.normal`, `hit.fraction`; nil when nothing was hit.
function UI:raycast(from, to, filter, out)
    assert(self.physics, 'World2D has no physics; call createPhysics first')
    return self.physics:raycast(from, to, filter, out)
end

function UI:createPhysics(options)
    assert(not self.owner, 'Physical World2D must be a screen world')
    assert(not self.physics, 'World2D physics is already configured')
    options = options or {}
    if options.debug ~= nil then
        self.environment.debug.physics.enabled = options.debug == true
    end
    options.debugSettings = self.environment.debug.physics
    self.physics = require('source.engine.physics.2d').new(options)
    self.physics.resources = self.resources
    require('source.engine.world.simulation.gravity').bind(self, self.physics)
    self:onDestroy(function()
        self.physics:release()
    end)
    return self.physics
end

-- Resolves a font property such as 'shared://fonts/name' (extension optional) to file data.
function UI:fontData(path)
    local resources = self.resources
    local base = resources and resources.canonical and resources:canonical(path) or path
    local fs = katsa.filesystem
    local candidates = { base, base .. '.ttf', base .. '.otf' }
    -- 'shared://assets/fonts/x' is accepted as a spelling of 'shared://fonts/x'.
    local collapsed = base:gsub('^assets/assets/', 'assets/')
    if collapsed ~= base then
        candidates[#candidates + 1] = collapsed
        candidates[#candidates + 1] = collapsed .. '.ttf'
        candidates[#candidates + 1] = collapsed .. '.otf'
    end
    for _, candidate in ipairs(candidates) do
        if fs.isFile(candidate) then
            return fs.read(candidate), candidate
        end
    end
    error('Font file not found: ' .. path)
end

function UI:rasterFont(size, path)
    local density = self.density
    local pixels = math.max(1, math.floor((size or 22) * density + 0.5))
    local key = (path and path ~= '' and path .. '@' or '') .. 'pixels:' .. pixels
    local font = self.fonts[key]
    if not font then
        -- Keep glyph advances and atlas quads in physical pixels; fractional-DPI
        -- metrics would otherwise be rounded in logical units before drawing.
        if path and path ~= '' then
            self.fontFiles = self.fontFiles or {}
            local data = self.fontFiles[path]
            if not data then
                local ok, loaded = pcall(self.fontData, self, path)
                if ok then
                    data = katsa.filesystem.newFileData(loaded, 'font')
                else
                    -- A missing font is reported once and falls back to the default.
                    katsa.log.warn(tostring(loaded), 'UI', false)
                    data = false
                end
                self.fontFiles[path] = data
            end
            if data then
                font = self.resources:own(katsa.graphics.newFont(data, pixels, 'normal', 1))
            end
        end
        font = font or self.resources:own(katsa.graphics.newFont(pixels, 'normal', 1))
        font:setFilter('linear', 'linear')
        self.fonts[key] = font
    end
    return font, 1 / density
end

function UI.isWorking(node)
    while node do
        if
            node.enabled == false
            or node.ui and node.layerGroup and not node.ui:layerVisible(node)
        then
            return false
        end
        node = node.parent
    end
    return true
end

function UI.canInteract(node)
    while node do
        if
            node.destroyed
            or node:isA('UINode') and node.ui and not node.ui:layerVisible(node)
            or node.visible == false
            or node.enabled == false
            or node.interactable == false
            or (node:isA('CanvasGroup') or node:isA('World2D') or node:isA('Node2D'))
                and (node.transparency or 0) >= 1
        then
            return false
        end
        node = node.parent
    end
    return true
end

-- The scene's per-frame step of this world, like World3D:updateNodes: the world's processed nodes
-- and particles. `dt` is ALREADY scaled by the world's TimeScale (`scene.time:scaled(world2D)`).
-- Call `physics:update(dt)` first so emitter poses are sampled after the bodies have advanced.
-- The engine never steps a scene's physics, nodes or particles by itself.
function UI:updateNodes(dt)
    if self._tree then
        self._tree:update(dt, self)
    end
    if self.particles then
        self.particles:update(dt)
    end
end

-- Camera follow, after the scene stepped the world: the 2D counterpart of World3D:updateCameras.
-- Camera2D has no smoothing, so it needs no delta.
function UI:updateCameras()
    if self.currentCamera then
        self.currentCamera:updateFollow()
    end
end

-- What runs in wall time (scrolling, video, nested viewports). The engine calls it every focused
-- frame for the scene's own World2D, before the scene's `update`. `simulationDt` is the application
-- delta that crosses into nested viewport worlds, which own their own World3D clock.
function UI:update(realDt, simulationDt)
    self._frame = (self._frame or 0) + 1 -- see UI:layoutOnce
    local sceneDt = simulationDt == nil and realDt or simulationDt
    self.time = self.time + Clock.delta(self, realDt)
    if self._moving and next(self._moving) then
        self:updateScrolling(realDt)
    end
    if self._videos then
        for node in pairs(self._videos) do
            if node.destroyed then
                self._videos[node] = nil
            else
                node:tickVideo(self)
            end
        end
    end
    -- Each nested viewport owns a World3D clock; the enclosing UI clock must not
    -- multiply it. Only the application's common simulation delta crosses worlds.
    require('source.engine.ui.spatial.viewportUpdate').update(self.children, sceneDt)
end

-- A World2D with no scene to step it (billboards, windows, interface scenes): wall-time update,
-- then its own physics, nodes and cameras by its own TimeScale, like the World3D node's `update`
-- does for a nested World3D. Scenes call the three steps themselves instead.
function UI:advance(dt)
    self:update(dt, dt)
    local worldDt = Clock.delta(self, dt)
    if self.physics then
        self.physics:update(worldDt)
    end
    self:updateNodes(worldDt)
    self:updateCameras()
end

-- Scroll frames that still glide or spring back are stepped here until they settle.
function UI:wake(node)
    self._moving = self._moving or {}
    self._moving[node] = true
end

function UI:updateScrolling(dt)
    for node in pairs(self._moving) do
        if node.destroyed or not node:hasMotion() then
            self._moving[node] = nil
        elseif node._scrollPointer == nil then
            node:stepMotion(self, dt)
        end
    end
end

function UI:release()
    if self.physics then
        self.physics:release()
    end
    local destroying = self._destroying
    self._destroying = true
    while #self.children > 0 do
        self.children[#self.children]:destroy()
    end
    self._destroying = destroying
    self.fonts = {}
    require('source.engine.graphics.pipeline.layerPass').release(self)
    self:invalidate()
    -- Fonts and canvases belong to the explicit resource scope, released by its owner.
end
require('./layout.arrangement').install(UI)
require('./drawing.drawing').install(UI)
require('./input.interaction').install(UI)
require('./layout.changeTracking').install(UI)
return UI
