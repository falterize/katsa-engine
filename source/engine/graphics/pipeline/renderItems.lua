local Lighting = require('../../components.illumination.lighting')
local Brightness = require('../../components.rendering.brightness')
local Describe = require('../../core.util.describe')
local white = { 1, 1, 1, 1 }
local RenderItems = {}

function RenderItems.install(Renderer)
    -- `unlit` is a compile-time constant in unlit variants; `lightDetach` (1 - influence) blends the
    -- shaded result toward the flat colour and defaults to 0 (fully lit) when it is never sent.
    function Renderer:sendLighting(shader, o)
        local influence = Lighting.influence(o)
        if shader:hasUniform('unlit') then
            shader:send('unlit', influence <= 0)
        end
        if shader:hasUniform('lightDetach') then
            shader:send('lightDetach', 1 - influence)
        end
        -- A shader layer switched the engine lighting off, and the shaders' light() replaces it:
        -- no ambient term (light() already replaces the light model).
        if shader:hasUniform('systemLightingOff') then
            shader:send('systemLightingOff', Lighting.systemOff(o))
        end
    end

    -- Cull mode of a draw: a material's render_mode wins over the object's doubleSided.
    local function cullMode(o)
        local material = o._resolvedMaterial
        if o._decalMode ~= nil then
            -- A decal's quad winds the other way round from its outward normal; the side test
            -- (Faces.update, `doubleSided`) already decides whether it is drawn at all.
            return material and material.cull or 'none'
        end
        return material and material.cull or (o.doubleSided == false and 'back' or 'none')
    end

    -- render_mode blend_add / blend_mul / depth_draw_never apply to one draw and are undone
    -- right after it, so the next object starts from the pass defaults.
    local function beginModes(self, o)
        local material = o._resolvedMaterial
        if not material then
            return nil
        end
        if material.blend then
            katsa.graphics.setBlendMode(material.blend)
        end
        if not material.depthWrite and not self.drawingTransparent then
            katsa.graphics.setDepthMode('less', false)
        end
        return material
    end

    local function endModes(self, material)
        if not material then
            return
        end
        if material.blend then
            katsa.graphics.setBlendMode('alpha')
        end
        if not material.depthWrite and not self.drawingTransparent then
            katsa.graphics.setDepthMode('less', true)
        end
    end

    function Renderer:drawItem(o)
        if self.world.debug and self.world.debug.wireframe then
            return require('source.engine.graphics.debug.wireframe').draw(self, o)
        end
        local wire = false
        if o:isA('ParticleEmitter3D') then
            local before = self.world.particles.stats.rendered
            self.world.particles:draw(self.camera, o)
            self.stats.mainTriangles = self.stats.mainTriangles
                + (self.world.particles.stats.rendered - before) * 2
            return
        end
        if o.ribbonKind then
            local before = self.world.ribbons.stats.rendered
            self.world.ribbons:draw(self.camera, o)
            self.stats.mainTriangles = self.stats.mainTriangles
                + self.world.ribbons.stats.rendered
                - before
            return
        end
        local s, g = self:bindMaterial(o), katsa.graphics
        if s:hasUniform('debugWireframe') then
            s:send('debugWireframe', wire)
        end
        if s:hasUniform('objectLights1') then
            local palette = o._lightPalette
                or require('source.engine.graphics.pipeline.lightMasks').all
            s:send('objectLights1', palette)
        end
        local billboard = o.canvas ~= nil
        if s:hasUniform('instanced') then
            s:send('instanced', false)
        end
        if s:hasUniform('model') then
            s:send('model', 'row', billboard and o.matrix or o.combined or o.matrix)
        end
        if s:hasUniform('objectNormalMatrix') then
            s:send('objectNormalMatrix', 'row', o.normal)
        end
        if s:hasUniform('receiveShadow') then
            s:send(
                'receiveShadow',
                o.receiveShadow ~= false
                    and not self.shadows.samplingDisabled
                    and (not o._systemEffects or o._systemEffects.shadows)
            )
        end
        self:sendLighting(s, o)
        if s:hasUniform('canvasTexture') then
            s:send('canvasTexture', billboard)
        end
        require('source.engine.components.media.image').bindUV(
            s,
            o._surfaceAppearance or o,
            o.textureImage or o.image or o.canvas
        )
        require('source.engine.graphics.shaders.systemLayers').bind(s, o)
        self:sendDecal(s, o)
        local c = o.color or white
        local t = self.tint
        t[1], t[2], t[3], t[4] =
            c[1], c[2], c[3], (c[4] or 1) * (o._renderOpacity or o:getEffectiveOpacity())
        if billboard or o:isA('Decal3D') then
            local brightness = o.brightness or 1
            Brightness.check(brightness, 'Adornment')
            for i = 1, 3 do
                t[i] = t[i] * brightness
            end
        end
        if s:hasUniform('tint') then
            s:send('tint', t)
        end
        if s:hasUniform('alphaCutoff') then
            s:send('alphaCutoff', o._effectiveCutoff or o.alphaCutoff or 0)
        end
        require('source.engine.animation.skeleton.skinning').bind(s, o)
        require('source.engine.graphics.materials.surface').bind(s, self.world, o)
        local mesh = billboard and self.quad.mesh
            or self.occlusionMeshes and self.occlusionMeshes[o]
            or o.geometry.mesh
        if wire then
            mesh = require('source.engine.graphics.debug.wireframe').mesh(self, o.geometry)
        end
        mesh:setTexture(billboard and o.canvas or o.textureImage or o.image)
        g.setMeshCullMode(cullMode(o))
        g.setColor(1, 1, 1, 1)
        self.stats.mainTriangles = self.stats.mainTriangles
            + require('source.engine.graphics.debug.triangles').mesh(mesh)
        local modes = beginModes(self, o)
        g.draw(mesh)
        endModes(self, modes)
    end

    function Renderer:sendDecal(shader, node)
        if not shader:hasUniform('decalTexture') then
            return
        end
        local decal = node and node:isA('Decal3D')
        shader:send('decalTexture', decal == true)
        if decal then
            local sx, sy, ox, oy = 1, 1, node.imageOffset[1], node.imageOffset[2]
            local repeatImage = node.imageMode == 'Texture' or node.imageMode == 'Tiles'
            local width, height = node.worldWidth, node.worldHeight
            if node.imageMode == 'Tiles' then
                width, height = width * node.canvasPixelsPerUnit, height * node.canvasPixelsPerUnit
            end
            local iw, ih = node.textureImage:getDimensions()
            ox, oy, sx, sy =
                require('source.engine.components.media.image').uv(node, iw, ih, width, height)
            if node.imageMode == 'Decal' then
                ox, oy = node.imageOffset[1], node.imageOffset[2]
            end
            shader:send('decalRepeat', repeatImage)
            shader:send('decalUVScale', { sx, sy })
            shader:send('decalUVOffset', { ox, oy })
            shader:send('decalUVRotation', math.rad(node.imageRotation))
        end
    end

    function Renderer:drawBatch(group, count)
        local o, g = group.example, katsa.graphics
        if o.geometry.eightWeights then
            if not (count == 1) then
                error('Extended skins require individual draws, got ' .. Describe.value(count))
            end
            return self:drawItem(group.members[1])
        end
        local s = self:bindMaterial(o)
        if s:hasUniform('debugWireframe') then
            s:send('debugWireframe', false)
        end
        require('source.engine.components.media.image').bindUV(
            s,
            o._surfaceAppearance or o,
            o.image
        )
        require('source.engine.graphics.shaders.systemLayers').bind(s, o)
        self:sendDecal(s)
        require('source.engine.animation.skeleton.skinning').bind(s, o)
        require('source.engine.graphics.materials.surface').bind(s, self.world, o)
        local mesh = self.batches:upload(group)
        if s:hasUniform('instanced') then
            s:send('instanced', true)
        end
        if s:hasUniform('receiveShadow') then
            s:send(
                'receiveShadow',
                o.receiveShadow ~= false
                    and not self.shadows.samplingDisabled
                    and (not o._systemEffects or o._systemEffects.shadows)
            )
        end
        self:sendLighting(s, o)
        if s:hasUniform('canvasTexture') then
            s:send('canvasTexture', false)
        end
        if s:hasUniform('tint') then
            local c = o.color
            self.tint[1], self.tint[2], self.tint[3], self.tint[4] =
                c[1], c[2], c[3], (c[4] or 1) * (o._renderOpacity or 1)
            s:send('tint', self.tint)
        end
        if s:hasUniform('alphaCutoff') then
            s:send('alphaCutoff', o._effectiveCutoff or o.alphaCutoff or 0)
        end
        g.setMeshCullMode(cullMode(o))
        g.setColor(1, 1, 1, 1)
        mesh:setTexture(o.image)
        self.stats.mainTriangles = self.stats.mainTriangles
            + require('source.engine.graphics.debug.triangles').mesh(mesh) * count
        local modes = beginModes(self, o)
        g.drawInstanced(mesh, count)
        endModes(self, modes)
        self.batches:detach(mesh)
    end
end

return RenderItems
