local ipairs = require('../../math.array').ipairs
local PixelGrid = require('./pixelGrid')
local Drawing = {}

function Drawing.install(UI)
    local function drawLaidOut(ui)
        return ui:drawRaw(true)
    end

    -- Clip and corner masks are shared by every node and by the owner of a BillboardUI/SurfaceUI.
    -- Each enter pushes graphics state; the matching leave pops it.
    local function enterClip(n)
        local g = katsa.graphics
        g.push('all')
        -- The frame and its bars use the outer clip; only children use the inset window.
        local c = n.scrollable and n._frameClip or n._childClip
        local x1, y1 = g.transformPoint(c[1], c[2])
        local x2, y2 = g.transformPoint(c[3], c[4])
        g.intersectScissor(x1, y1, math.max(0, x2 - x1), math.max(0, y2 - y1))
    end

    local function stencilRound(ui, n, mode)
        ui._stencilNode = n
        katsa.graphics.stencil(ui._stencilRectangle, mode, 1, true)
    end

    local function enterCorner(ui, n)
        local g = katsa.graphics
        g.push('all')
        ui._stencilStack = ui._stencilStack or {}
        ui._stencilStack[#ui._stencilStack + 1] = n
        stencilRound(ui, n, 'increment')
        ui._stencilLevel = (ui._stencilLevel or 0) + 1
        g.setStencilTest('equal', ui._stencilLevel)
    end

    -- Takes the mask off without leaving the node (children drawn outside the corner).
    local function liftCorner(ui, n)
        stencilRound(ui, n, 'decrement')
        ui._stencilLevel = ui._stencilLevel - 1
        if ui._stencilLevel > 0 then
            katsa.graphics.setStencilTest('equal', ui._stencilLevel)
        else
            katsa.graphics.setStencilTest()
        end
    end

    local function restoreCorner(ui, n)
        stencilRound(ui, n, 'increment')
        ui._stencilLevel = ui._stencilLevel + 1
        katsa.graphics.setStencilTest('equal', ui._stencilLevel)
    end

    local function leaveCorner(ui, n)
        stencilRound(ui, n, 'decrement')
        ui._stencilLevel = ui._stencilLevel - 1
        ui._stencilStack[#ui._stencilStack] = nil
        katsa.graphics.pop()
    end

    -- Draws the text of a label or button, resolving a localisation key first when the node has
    -- one.
    function UI:drawText(n)
        if n.textKey and n.textKey ~= '' then
            n.text = require('source.engine.localization').get():resolve(n)
        end
        if not n.text then
            return
        end
        local g = katsa.graphics
        if n.textScaled or n.richText then
            local x, y = g.transformPoint(n._x, n._y)
            local x2, y2 = g.transformPoint(n._x + n._width, n._y + n._height)
            local sx, sy, sw, sh = g.getScissor()
            -- These labels already clip every glyph and outline to their rectangle.
            -- Do not prepare text which the active scissor rejects completely.
            if
                x2 <= x
                or y2 <= y
                or sx and (x >= sx + sw or y >= sy + sh or x2 <= sx or y2 <= sy)
            then
                return
            end
            g.push('all')
            g.intersectScissor(x, y, math.max(0, x2 - x), math.max(0, y2 - y))
        end
        require('source.engine.ui.drawing.text').drawLabel(self, n)
        if n.textScaled or n.richText then
            g.pop()
        end
    end

    -- Bounds of a group and everything its descendants draw (each node limited by the clip it
    -- inherited), cut to the screen. Cached until the next layout. Returns nil when nothing of
    -- the group can be seen.
    local function expandBounds(list, b)
        for _, child in ipairs(list) do
            if child:isA('Folder') then
                expandBounds(child.children, b)
            elseif
                child:isA('UINode')
                and not child.modifier
                and child.visible ~= false
                and not child._layoutCollapsed
            then
                local x1, y1 = child._x, child._y
                local x2, y2 = x1 + child._width, y1 + child._height
                local clip = child._clip
                if clip then
                    x1, y1 = math.max(x1, clip[1]), math.max(y1, clip[2])
                    x2, y2 = math.min(x2, clip[3]), math.min(y2, clip[4])
                end
                if x2 > x1 and y2 > y1 then
                    b[1], b[2] = math.min(b[1], x1), math.min(b[2], y1)
                    b[3], b[4] = math.max(b[3], x2), math.max(b[4], y2)
                end
                expandBounds(child.children, b)
            end
        end
    end

    -- Returns the bounding rectangle of a node group (a CanvasGroup and its descendants) in screen
    -- pixels.
    function UI:groupBounds(n)
        local revision = self._layoutRevision
        local b = n._groupBounds
        if not b or n._groupBoundsRevision ~= revision then
            b = b or {}
            b[1], b[2], b[3], b[4] = n._x, n._y, n._x + n._width, n._y + n._height
            expandBounds(n.children, b)
            n._groupBounds, n._groupBoundsRevision = b, revision
        end
        local x1, y1 = math.max(b[1], 0), math.max(b[2], 0)
        local x2, y2 = math.min(b[3], self.width), math.min(b[4], self.height)
        if x2 <= x1 or y2 <= y1 then
            return nil
        end
        return x1, y1, x2, y2
    end

    -- Draws a CanvasGroup: its children are rendered together into one picture that is then faded
    -- and tinted as a whole.
    function UI:drawCanvasGroup(n)
        local g = katsa.graphics
        local alpha = 1 - math.max(0, math.min(1, n.transparency or 0))
        if alpha <= 0 then
            return
        end
        -- A fully opaque group that opted out (editor panels) is drawn straight to the target:
        -- the offscreen copy would only cost a full-screen clear and composite every frame.
        local tinted = n:isTinted()
        if alpha >= 1 and n._noOffscreen and not tinted then
            n._drawingGroup = true
            self:drawNode(n)
            n._drawingGroup = nil
            return
        end
        -- Capture in native pixels, then restore logical geometry with one inverse scale.
        -- Snapping the composite prevents a second interpolation of already rasterized glyphs.
        -- Without `clip` the group is an ordinary element: what its descendants draw beyond the
        -- rectangle stays visible, so the canvas covers their bounds (limited to the screen), in
        -- steps of 64 px so a moving or growing subtree does not reallocate it every frame.
        local rx, ry, rw, rh = n._x, n._y, n._width, n._height
        local overflow = not n.clip
        if overflow then
            local x1, y1, x2, y2 = self:groupBounds(n)
            if not x1 then
                return
            end
            rx, ry, rw, rh = x1, y1, x2 - x1, y2 - y1
        end
        local width = math.max(1, math.ceil(rw * self.density))
        local height = math.max(1, math.ceil(rh * self.density))
        if overflow then
            width, height = math.ceil(width / 64) * 64, math.ceil(height / 64) * 64
        end
        if
            not n._groupCanvas
            or n._groupCanvas:getWidth() ~= width
            or n._groupCanvas:getHeight() ~= height
            or n._groupDensity ~= self.density
        then
            if n._groupCanvas then
                self.resources:releaseOwned(n._groupCanvas)
            end
            n._groupCanvas = self.resources:own(g.newCanvas(width, height, { dpiscale = 1 }))
            n._groupDensity = self.density
            if not n._groupCleanup then
                n._groupCleanup = true
                n:onDestroy(function()
                    if n._groupCanvas then
                        self.resources:releaseOwned(n._groupCanvas)
                        n._groupCanvas = nil
                    end
                end)
            end
        end
        g.push('all')
        -- Inside a composited frame the group's canvas joins the stack of pictures, so effects
        -- inside the group see what is under them (with the group's fade and tint).
        local tint = n.groupColor
        local joined = require('source.engine.ui.drawing.compositor').enterGroup(
            self,
            n._groupCanvas,
            rx,
            ry,
            self.density,
            tinted and { alpha * tint[1], alpha * tint[2], alpha * tint[3], alpha }
                or { alpha, alpha, alpha, alpha }
        )
        g.setCanvas({ n._groupCanvas, stencil = true })
        -- Clear the whole offscreen target, not the inherited viewport scissor.
        g.setScissor()
        g.setStencilTest()
        g.setDepthMode()
        g.clear(0, 0, 0, 0, 0)
        g.setShader()
        g.origin()
        g.scale(self.density)
        g.translate(-rx, -ry)
        local level, stack = self._stencilLevel, self._stencilStack
        self._stencilLevel, self._stencilStack = 0, {}
        n._drawingGroup = true
        self:drawNode(n)
        n._drawingGroup = nil
        self._stencilLevel, self._stencilStack = level, stack
        require('source.engine.ui.drawing.compositor').leaveGroup(self, joined)
        g.pop()
        -- Temporary Canvas stencil contents can be lost across target switches.
        -- Restore the ancestor masks in the resumed target before compositing.
        if level and level > 0 then
            g.push('all')
            g.setScissor()
            g.setStencilTest()
            g.setShader()
            g.stencil(self._clearStencil, 'replace', 0, false)
            for _, ancestor in ipairs(stack or {}) do
                self._stencilNode = ancestor
                g.stencil(self._stencilRectangle, 'increment', 1, true)
            end
            g.pop()
        end
        g.push('all')
        g.setShader()
        g.setBlendMode('alpha', 'premultiplied')
        local tint = n.groupColor
        if tinted then
            g.setColor(alpha * tint[1], alpha * tint[2], alpha * tint[3], alpha)
        else
            g.setColor(alpha, alpha, alpha, alpha)
        end
        local x, y = PixelGrid.snap(g, rx, ry)
        g.draw(n._groupCanvas, x, y, 0, 1 / self.density, 1 / self.density)
        g.pop()
    end

    -- Draws one node and its children at x, y: background, own content, then descendants, with
    -- clipping and effects.
    function UI:drawNode(n, x, y)
        if
            not n:isA('UINode')
            or n.visible == false
            or n._layoutCollapsed
            or not self:layerVisible(n)
        then
            return
        end
        -- Shader2D layer groups (ui/drawing/compositor.lua): while a host's effects run, each
        -- paint pass draws only the nodes of its stage; earlier stages are walked through without
        -- painting (their clips and corners still apply) and later ones are left for their pass.
        local filters, stages, quiet = self._paintFilters, nil, false
        if filters then
            for i = 1, #filters do
                local filter = filters[i]
                local stage = math.max(filter.inherited, filter.stageOf(n))
                if stage > filter.pass then
                    return
                end
                quiet = quiet or stage < filter.pass
                stages = stages or {}
                stages[i] = stage
            end
        end
        -- A clipped subtree with an empty intersection cannot contribute any pixels.
        -- Unclipped descendants may extend beyond their parent and stay drawable.
        -- A scrollable node's frame and children both sit inside its outer clip.
        local clip = n.clip and (n.scrollable and n._frameClip or n._childClip)
        if clip and (clip[3] <= clip[1] or clip[4] <= clip[2]) then
            return
        end
        -- Rounded nodes stencil their complete subtree to their own rectangle.
        -- Reject scrolled-out rows before creating masks, binding fonts or drawing
        -- backgrounds. Unclipped containers may have visible overflow children.
        local inheritedClip = n._clip
        if
            n._rounded
            and inheritedClip
            and not n.material
            and not katsa.graphics.getShader()
            and (
                n._x >= inheritedClip[3]
                or n._y >= inheritedClip[4]
                or n._x + n._width <= inheritedClip[1]
                or n._y + n._height <= inheritedClip[2]
            )
        then
            return
        end
        if
            not quiet
            and n:isA('CanvasGroup')
            and not n._drawingGroup
            and ((n.transparency or 0) > 0 or n:isTinted())
        then
            self:drawCanvasGroup(n)
            return
        end
        -- A node some Shader2D effects act on is drawn into a picture of its own first.
        local effects = not quiet and self._hostEffects and self._hostEffects[n]
        if effects and not n._hosting then
            require('source.engine.ui.drawing.compositor').host(self, n, effects)
            return
        end
        x, y = n._x, n._y
        if n.modifier then
            return
        end
        local g = katsa.graphics
        -- `clipMode = 'Ignore'`: the ancestors' scissor is replaced by the clip computed at layout
        -- (the scrollable window or none), not narrowed by it.
        local ignoring = rawget(n, 'clipMode') == 'Ignore'
        local lifted, liftedLevel
        if ignoring then
            g.push('all')
            local c = n._clip
            if c then
                local x1, y1 = g.transformPoint(c[1], c[2])
                local x2, y2 = g.transformPoint(c[3], c[4])
                g.setScissor(x1, y1, math.max(0, x2 - x1), math.max(0, y2 - y1))
            else
                g.setScissor()
            end
            -- Rounded ancestors mask their subtree through the stencil: take their masks off for
            -- this node (nothing to do without rounded ancestors) and put them back afterwards.
            local stack = self._stencilStack
            if stack and stack[1] then
                lifted = stack
                for i = #stack, 1, -1 do
                    stencilRound(self, stack[i], 'decrement')
                end
                liftedLevel = self._stencilLevel
                self._stencilStack, self._stencilLevel = {}, 0
                g.setStencilTest()
            end
        end
        local clipped = n.clip
        if clipped then
            enterClip(n)
        end
        if n._rounded then
            enterCorner(self, n)
        end
        local material = not quiet and n.material
        if material then
            g.push('all')
            if UI.isWorking(n) or n._materialTime == nil then
                n._materialTime = self.time
            end
            material:bind(n._materialTime or self.time)
            g.setShader(material.shader)
        end
        if not quiet then
            n:drawSelf(self)
        end
        if clipped and n.scrollable then
            -- Children use the inset window; `enterClip` above used the outer frame clip.
            g.push('all')
            local c = n._childClip
            local x1, y1 = g.transformPoint(c[1], c[2])
            local x2, y2 = g.transformPoint(c[3], c[4])
            g.intersectScissor(x1, y1, math.max(0, x2 - x1), math.max(0, y2 - y1))
        end
        -- Without `clip` the corner only shapes the node itself: children are drawn outside its
        -- mask, and the mask comes back for the border and the final release below.
        local unmasked = n._rounded and not clipped
        if unmasked then
            liftCorner(self, n)
        end
        local inherited
        if stages then
            inherited = {}
            for i, filter in ipairs(filters) do
                inherited[i], filter.inherited = filter.inherited, stages[i]
            end
        end
        for _, child in ipairs(require('source.engine.ui.layout.order').get(n.children)) do
            self:drawNode(child, x, y)
        end
        if inherited then
            for i, filter in ipairs(filters) do
                filter.inherited = inherited[i]
            end
        end
        if unmasked then
            restoreCorner(self, n)
        end
        if clipped and n.scrollable then
            g.pop()
        end
        if not quiet then
            if n.drawScrollBar then
                n:drawScrollBar(self)
            end
            require('source.engine.ui.drawing.modifiers').drawBorders(n)
        end
        if material then
            g.pop()
        end
        if n._rounded then
            leaveCorner(self, n)
        end
        if clipped then
            g.pop()
        end
        if lifted then
            for i = 1, #lifted do
                stencilRound(self, lifted[i], 'increment')
            end
            self._stencilStack, self._stencilLevel = lifted, liftedLevel
        end
        if ignoring then
            g.pop()
        end
    end

    -- Draws the UI tree without the compositor passes (shader layers); layoutReady skips the layout
    -- step.
    function UI:drawRaw(layoutReady)
        if not layoutReady then
            self:layout()
        end
        local g = katsa.graphics
        g.push('all')
        self._stencilLevel, self._stencilStack = 0, {}
        if self.hasCorners then
            g.stencil(self._clearStencil, 'replace', 0, false)
        end
        g.setStencilTest()
        g.translate(self.offsetX, self.offsetY)
        g.scale(self.scale)
        do
            g.push()
            if self.currentCamera then
                self.currentCamera:apply(self.width, self.height)
            else
                g.translate(0, self.height)
                g.scale(1, -1)
            end
            require('source.engine.ui.spatial.plane').draw(self, self.children)
            if self.particles then
                self.particles:draw(self.currentCamera)
            end
            if self.physics then
                self.physics:drawDebug()
            end
            g.pop()
        end
        -- The owner of a BillboardUI/SurfaceUI draws nothing itself; its `clip` and UICorner
        -- shape the whole canvas.
        local owner = self.owner
        local clipOwner = owner and owner.clip
        if clipOwner then
            enterClip(owner)
            if owner._rounded then
                enterCorner(self, owner)
            end
        end
        for _, node in ipairs(require('source.engine.ui.layout.order').get(self.children)) do
            self:drawNode(node, 0, 0)
        end
        if clipOwner then
            if owner._rounded then
                leaveCorner(self, owner)
            end
            g.pop()
        end
        g.pop()
    end

    -- Draws the whole UI of this world: lays it out when needed and paints every visible node.
    function UI:draw()
        -- A World2D may sit inside any node; it must still have a World3D above it.
        local holder = self.parent
        while not self.owner and holder and not holder:isA('World3D') do
            holder = holder.parent
        end
        assert(self.owner or holder, 'Screen UI must belong to World3D -> World2D')
        self:layout()
        return require('source.engine.ui.drawing.compositor').draw(self, drawLaidOut)
    end
end

return Drawing
