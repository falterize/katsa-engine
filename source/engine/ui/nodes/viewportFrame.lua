local Capture = require('../../input.pointers.uiCapture')
local ipairs = require('../../math.array').ipairs
local Node = require('../../nodes')
local PixelGrid = require('../drawing.pixelGrid')
local ContentScale = require('../../components.media.contentScale')
local Properties = require('source.engine.nodes.core.properties')

local Class = Node.define('ViewportFrame', 'Frame')
Class.interactive = true
-- canvasSize is the base size of the picture; contentAspect, contentScaleMode and contentFactor
-- say how it fits the frame. The defaults (ignore, fractional, 1) stretch it over the whole frame.
local CONTENT = { contentAspect = { default = 'Ignore' } }
local properties = {
    { 'canvasSize', type = 'udim2' },
    { 'autoUpdate', type = 'boolean' },
    {
        'pixelate',
        type = 'boolean',
        get = function(node)
            return require('source.engine.components.media.image').pixelate(
                node,
                node._sceneWorld.environment
            )
        end,
    },
}
for _, entry in ipairs(ContentScale.properties(CONTENT)) do
    properties[#properties + 1] = entry
end
Properties.define(Class, properties)

function Class.initialize(self)
    ContentScale.initialize(self, CONTENT)
    self.clip = self.clip ~= false
    local scale = self.renderScale or 1
    self.canvasSize = self.canvasSize or { scale, 0, scale, 0 }
    self.renderScale = nil
    self.autoUpdate = self.autoUpdate ~= false
end

-- Returns the world of the World3D child, or nil when there is none.
function Class:getWorld()
    for _, node in ipairs(self.children) do
        if node:isA('World3D') and not node.destroyed then
            return node._world
        end
    end
end

-- The canvas the 3D world rendered into last frame (nil before the first draw or without a
-- camera); a Shader3D / Shader2D `sampler2D` uniform can take this node as its value.
function Class:getTexture()
    return self._renderCanvas
end

-- Advances the world inside the frame by dt seconds when autoUpdate is on.
function Class:updateContents(dt)
    local world = self:getWorld()
    if world and self.autoUpdate then
        world._node:advance(dt)
    end
end

-- Draws the background and renders the World3D child into a canvas that is drawn inside the frame.
function Class:drawSelf(ui)
    Class.base.drawSelf(self, ui)
    local world = self:getWorld()
    if not world or self._width <= 0 or self._height <= 0 then
        return
    end
    local w, h = require('source.engine.ui.layout.metrics').resolve(
        self.canvasSize,
        self._width,
        self._height
    )
    assert(w > 0 and h > 0, 'ViewportFrame.CanvasSize must resolve to positive dimensions')
    -- Where the picture goes in the frame, and the size it is rendered at (it differs from the
    -- canvas size when the aspect shows more of the world).
    local fit = ContentScale.fit(self, w, h, self._width, self._height)
    self._fit = fit
    w, h = fit.lw, fit.lh
    local limits = katsa.graphics.getSystemLimits()
    local budget = world.environment.render.maxRenderPixels
    local ratio = math.min(1, limits.texturesize / math.max(w, h), math.sqrt(budget / (w * h)))
    w, h = math.max(1, math.floor(w * ratio)), math.max(1, math.floor(h * ratio))
    self._canvasWidth, self._canvasHeight = w, h
    local filter = require('source.engine.components.media.image').pixelate(self, world.environment)
            and 'nearest'
        or 'linear'
    local canvas
    if world.activeCamera then
        if not world.renderer then
            world.renderer =
                require('source.engine.graphics.pipeline.renderer').new(world.resources)
        end
        world.renderer.targetWidth, world.renderer.targetHeight = w, h
        canvas = world.renderer:draw(world, world.activeCamera, world.viewportTime or 0, true)
    end
    self._renderCanvas = canvas
    local g = katsa.graphics
    -- UI density follows the displayed frame independently of the 3D render resolution.
    local density = math.max(
        0.25,
        math.min(
            4,
            ui.density * math.max(fit.rw / w, fit.rh / h),
            limits.texturesize / math.max(w, h),
            math.sqrt(budget / (w * h))
        )
    )
    local pixelWidth, pixelHeight =
        math.max(1, math.ceil(w * density)), math.max(1, math.ceil(h * density))
    if
        not world.overlayCanvas
        or world.overlayCanvas:getWidth() ~= pixelWidth
        or world.overlayCanvas:getHeight() ~= pixelHeight
    then
        if world.overlayCanvas then
            world.resources:releaseOwned(world.overlayCanvas)
        end
        world.overlayCanvas =
            world.resources:own(g.newCanvas(pixelWidth, pixelHeight, { dpiscale = 1 }))
    end
    self._overlayDensity = density
    world.overlayCanvas:setFilter(filter, filter)
    if canvas then
        canvas:setFilter(filter, filter)
    end
    g.push('all')
    g.setCanvas({ world.overlayCanvas, stencil = true })
    g.origin()
    g.setScissor()
    g.setStencilTest()
    g.setShader()
    g.setDepthMode()
    g.setMeshCullMode('none')
    g.setBlendMode('alpha', 'alphamultiply')
    g.clear(0, 0, 0, 0, 0)
    for _, inner in ipairs(world.uis) do
        inner.width, inner.height, inner.scale, inner.offsetX, inner.offsetY = w, h, density, 0, 0
        inner:setDensity(density)
        inner:draw()
    end
    g.flushBatch()
    g.pop()
    -- Canvas switches can retain a driver scissor converted for the old target.
    require('source.engine.graphics.state').reapplyScissor()
    require('source.engine.graphics.state').restoreUIStencil(ui)
    g.push('all')
    g.setShader()
    g.setStencilTest()
    g.setDepthMode()
    g.setMeshCullMode('none')
    g.setColor(1, 1, 1, 1)
    g.setBlendMode('alpha', 'premultiplied')
    local sx, sy = fit.rw / w, fit.rh / h
    local px, py = self._x + fit.rx, self._y + fit.ry
    if canvas then
        g.draw(canvas, px, py, 0, sx, sy)
    end
    local x, y = PixelGrid.snap(g, px, py)
    g.draw(world.overlayCanvas, x, y, 0, sx / density, sy / density)
    g.flushBatch()
    g.pop()
end

-- Forwards a pointer phase to the viewport world, converted to its canvas coordinates.
function Class:pointer(ui, phase, x, y, id)
    local world = self:getWorld()
    if not world or not self._canvasWidth then
        self._captures = {}
        return
    end
    local fit = self._fit
    local lx = ((x - ui.offsetX) / ui.scale - self._x - fit.rx)
        * self._canvasWidth
        / math.max(1, fit.rw)
    local ly = ((y - ui.offsetY) / ui.scale - self._y - fit.ry)
        * self._canvasHeight
        / math.max(1, fit.rh)
    self._captures = self._captures or {}
    if phase == 'press' then
        for i = #world.uis, 1, -1 do
            local inner = world.uis[i]
            local hit = inner:hit(lx * inner.scale, ly * inner.scale)
            if hit then
                local capture = Capture.new(hit, lx * inner.scale, ly * inner.scale)
                capture.ui = inner
                self._captures[id] = capture
                Capture.press(capture, lx * inner.scale, ly * inner.scale, id)
                return
            end
        end
        local click = world.activeCamera
            and require('source.engine.world.simulation.picking').detectors(
                world,
                world.activeCamera,
                lx,
                ly
            )
        self._captures[id] = { click = click, x = lx, y = ly }
        if click then
            require('source.engine.world.simulation.picking').each(click, 'pointerDown', id)
        end
    else
        local capture = self._captures[id]
        if not capture then
            return
        end
        if capture.node then
            local px, py = lx * capture.ui.scale, ly * capture.ui.scale
            if phase == 'move' then
                Capture.move(capture, px, py, id)
            elseif phase == 'release' then
                Capture.release(capture, px, py, id)
            else
                capture.ui:pointer(capture.node, phase, px, py, id)
            end
        elseif capture.click then
            local Picking = require('source.engine.world.simulation.picking')
            local under = phase == 'release'
                    and (lx - capture.x) ^ 2 + (ly - capture.y) ^ 2 < 64
                    and world.activeCamera
                    and Picking.detectors(world, world.activeCamera, lx, ly)
                or {}
            for _, detector in ipairs(capture.click) do
                local stays = false
                for _, other in ipairs(under) do
                    stays = stays or other == detector
                end
                if stays then
                    detector:pointerUp(id)
                end
            end
            if phase == 'release' or phase == 'cancel' then
                Picking.each(capture.click, 'pointerCancel', id)
            end
        end
        if phase == 'release' or phase == 'cancel' then
            self._captures[id] = nil
        end
    end
end

return Class
