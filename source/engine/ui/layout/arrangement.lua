-- UI layout walks mixed node classes: traced code never pays off here (see changelog).
jit.off(true, true)

local ipairs = require('../../math.array').ipairs
local Metrics = require('./metrics')
local Length = require('./scrollLength')
local Canvas = require('./scrollCanvas')
local Display = require('source.katsa.host.displayDpi')
local Managed = require('../../math.managedValue')
local Arrangement = {}

function Arrangement.install(UI)
    -- Records the inherited clip, the clip handed to children and the modifier results (corner
    -- radius, gradients) of a node whose rectangle (`_x/_y/_width/_height`) is already set. The
    -- owner of a BillboardUI/SurfaceUI goes through the same code as any container.
    -- `hard` is the clip of the nearest scrollable ancestor (or the canvas owner): a node with
    -- `clipMode = 'Ignore'` drops every other ancestor clip but never leaves that window.
    local function place(n, clip, hard)
        if rawget(n, 'clipMode') == 'Ignore' then
            clip = hard
        end
        n._clip = clip
        local childClip = clip
        if n.clip then
            n._childClip = n._childClip or {}
            local c = n._childClip
            c[1], c[2], c[3], c[4] = n._x, n._y, n._x + n._width, n._y + n._height
            if clip then
                c[1] = math.max(c[1], clip[1])
                c[2] = math.max(c[2], clip[2])
                c[3] = math.min(c[3], clip[3])
                c[4] = math.min(c[4], clip[4])
            end
            childClip = c
        end
        n._radius = n.radius or 0
        n._rounded = false
        n._backgroundGradient, n._textGradient, n._imageGradient = nil, nil, nil
        for _, child in ipairs(n.children) do
            if child.applyLayout and UI.isWorking(child) then
                child:applyLayout(n)
            end
        end
        return childClip
    end

    local function arrange(list, px, py, pw, ph, clip, hard)
        list = require('source.engine.ui.layout.order').refresh(list)
        for _, n in ipairs(list) do
            if n:isA('Folder') then
                arrange(n.children, px, py, pw, ph, clip, hard)
            elseif n:isA('Node2D') then
                arrange(n.children, 0, 0, n.size[1], n.size[2], nil, nil)
            elseif n.modifier then
                -- Modifiers have no rectangle: `place` hands them their parent's (applyLayout).
                n._x, n._y, n._width, n._height = nil, nil, nil, nil
            elseif n:isA('UINode') then
                local x, y, w, h = Metrics.rect(n, pw, ph)
                n._x, n._y, n._width, n._height = px + x, py + y, w, h
                local childClip = place(n, clip, hard)
                local class = rawget(n, '_class')
                local scrollable = rawget(n, 'scrollable')
                if scrollable == nil and class then
                    scrollable = class.scrollable
                end
                local childHard = scrollable and n.clip and childClip or hard
                if class and class.canvasGroup and n.clip then
                    -- A clipping group renders into a canvas of its own size: nothing can leave it.
                    local r = n._groupRect or {}
                    n._groupRect = r
                    r[1], r[2], r[3], r[4] = n._x, n._y, n._x + w, n._y + h
                    if hard then
                        r[1], r[2] = math.max(r[1], hard[1]), math.max(r[2], hard[2])
                        r[3], r[4] = math.min(r[3], hard[3]), math.min(r[4], hard[4])
                    end
                    childHard = r
                end
                if not scrollable then
                    -- Ordinary widgets have no canvas/window state or convergence passes.
                    arrange(
                        n.children,
                        n._x + n:getChildOffsetX(),
                        n._y + n:getChildOffset(),
                        w,
                        h,
                        childClip,
                        childHard
                    )
                else
                    if n.clip then
                        local c = n._childClip
                        local frame = n._frameClip or {}
                        n._frameClip = frame
                        frame[1], frame[2], frame[3], frame[4] = c[1], c[2], c[3], c[4]
                    end
                    Length.prepare(n)
                    for pass = 1, 3 do
                        if n.clip then
                            local c = n._childClip
                            c[1], c[2] = n._x + n._windowX, n._y
                            c[3], c[4] = c[1] + n._windowWidth, c[2] + n._windowHeight
                            if clip then
                                c[1], c[2] = math.max(c[1], clip[1]), math.max(c[2], clip[2])
                                c[3], c[4] = math.min(c[3], clip[3]), math.min(c[4], clip[4])
                            end
                        end
                        arrange(
                            n.children,
                            n._x + n:getChildOffsetX(),
                            n._y + n:getChildOffset(),
                            n._windowWidth or w,
                            n._windowHeight or h,
                            childClip,
                            childHard
                        )
                        if not Length.update(n) then
                            break
                        end
                    end
                end
            end
        end
    end

    -- Computes the position and size of every node when the layout is dirty. Drawing and picking
    -- call it; scripts rarely need to.
    function UI:layout()
        local world = self._sceneWorld or self.owner and self.owner._world
        if world and self._shaderRevision ~= world.shaderLayers.revision then
            self._shaderRevision = world.shaderLayers.revision
            self:invalidate()
        end
        local groupRevision = world and world.layerGroups.revision or 0
        local cameraGroup = self.currentCamera and self.currentCamera.layerGroup or ''
        local materialViewer = world and world._materialCamera
        local viewerGroup = materialViewer and materialViewer.layerGroup or ''
        if
            self._layerRevision ~= groupRevision
            or self._cameraLayer ~= cameraGroup
            or self._hudLayer ~= self.layerGroup
            or self._viewerLayer ~= viewerGroup
        then
            self._layerRevision, self._cameraLayer = groupRevision, cameraGroup
            self._hudLayer, self._viewerLayer = self.layerGroup, viewerGroup
            self:invalidate()
        end
        local revision = self:changed()
        if
            self._layoutRevision == revision
            and self._layoutWidth == self.width
            and self._layoutHeight == self.height
        then
            return
        end
        local rootClip
        if self.owner then
            local owner = self.owner
            owner._x, owner._y, owner._width, owner._height = 0, 0, self.width, self.height
            rootClip = place(owner, nil, nil)
        end
        -- A BillboardUI/SurfaceUI renders into a canvas: nothing, an ignoring node included, can
        -- leave it.
        local hard = rootClip
        if self.owner then
            local r = self._canvasRect or {}
            self._canvasRect = r
            r[1], r[2], r[3], r[4] = 0, 0, self.width, self.height
            if rootClip then
                r[1], r[2] = math.max(r[1], rootClip[1]), math.max(r[2], rootClip[2])
                r[3], r[4] = math.min(r[3], rootClip[3]), math.min(r[4], rootClip[4])
            end
            hard = r
        end
        arrange(self.children, 0, 0, self.width, self.height, rootClip, hard)
        self._layoutRevision, self._layoutWidth, self._layoutHeight =
            self.revision, self.width, self.height
        self.layoutPasses = (self.layoutPasses or 0) + 1
    end

    -- Lays out at most once per frame unless something known changed (a vector write, a
    -- structural change: `epoch` and `revision`). The absolute getters use it, so reading the
    -- layout of many nodes costs one scan instead of one per call. A plain scalar write
    -- (`node.text = ...`) is seen by the next frame's scan, or at once with `ui:layout()`.
    function UI:layoutOnce()
        local frame = self._frame
        if
            frame
            and self._onceFrame == frame
            and self._onceEpoch == Managed.epoch
            and self._onceRevision == self.revision
        then
            return
        end
        self:layout()
        self._onceFrame, self._onceEpoch, self._onceRevision = frame, Managed.epoch, self.revision
    end

    -- Scrolls a ScrollFrame by deltaY (and deltaX) pixels, clamped to its canvas. Stops a running
    -- glide.
    function UI:scrollBy(node, deltaY, deltaX)
        self:layout()
        if not node.scrollingEnabled then
            return
        end
        if node.stopMotion then
            node:stopMotion()
            node._exX, node._exY, node._overX, node._overY = 0, 0, 0, 0
        end
        local x, y = Canvas.axes(node)
        deltaX = deltaX or (x and not y and deltaY or 0)
        node.scrollX = node.scrollX + (x and deltaX or 0)
        node.scrollY = node.scrollY + (y and deltaY or 0)
        if Canvas.clamp(node) or deltaX ~= 0 or deltaY ~= 0 then
            self:invalidate()
        end
    end

    -- Delivers a mouse wheel turn at x, y to the scrollable node under the pointer.
    function UI:wheel(x, y, deltaY, deltaX)
        local node = self:hit(x, y)
        while node and node ~= self do
            if node.scrollable and node.scrollingEnabled then
                local horizontal, vertical = Canvas.axes(node)
                local dx = deltaX or 0
                if horizontal and (not vertical or katsa.keyboard.isDown('lshift', 'rshift')) then
                    dx, deltaY = dx + deltaY, 0
                end
                self:scrollBy(node, -deltaY * 48, -dx * 48)
                return true
            end
            node = node.parent
        end
    end

    -- Sets the render density, the scale of the render resolution (0.25 to 4).
    function UI:setDensity(density)
        -- Rasterize at the actual target density (including 125%/175% DPI).
        -- Rounding up to half steps resampled every glyph at fractional DPI.
        density = math.max(0.25, math.min(4, density))
        if density ~= self.density then
            self.density = density
            self:invalidate()
        end
    end

    -- Fits the UI to a window of width x height: applies the safe area and the layout mode
    -- (Viewport or Canvas), then marks the layout dirty.
    function UI:fit(width, height)
        local x, y, w, h = katsa.window.getSafeArea()
        if not w or w <= 0 or h <= 0 then
            x, y, w, h = 0, 0, width, height
        end
        if self.layoutMode == 'Viewport' then
            local scale = Display.uiScale()
            self.width, self.height = w / scale, h / scale
            if self.content ~= self.owner then
                self.content.size = { 1, 0, 1, 0 }
            end
            self.scale, self.offsetX, self.offsetY = scale, x, y
            self:setDensity(scale * katsa.graphics.getDPIScale())
            return
        end
        self.scale = math.min(w / self.width, h / self.height)
        self.offsetX = math.floor(x + (w - self.width * self.scale) / 2 + 0.5)
        self.offsetY = math.floor(y + (h - self.height * self.scale) / 2 + 0.5)
        self:setDensity(self.scale * katsa.graphics.getDPIScale())
    end
end

return Arrangement
