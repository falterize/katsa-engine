local Node = require('../core.baseNode')
local ParticleSettings = require('../../particles.settings')
local Debug2DSettings = require('../../physics.2d.debugSettings')
local Describe = require('../../core.util.describe')
local Properties = require('source.engine.nodes.core.properties')

local C = Node.define('Environment', 'Node')
-- What only a 3D scene's Environment has.
local function in3D(node)
    return node._dimension ~= 2
end

Properties.define(C, {
    { 'ambient', type = 'table' },
    { 'toneMapping', type = 'string', visibleWhen = in3D },
    { 'exposure', type = 'number', min = 0.001, visibleWhen = in3D },
    { 'systemLayers', type = 'table', kind = 'bindings', visibleWhen = in3D },
})

function C.initialize(self)
    self.particles = self.particles or ParticleSettings.create(self._dimension or 3)
    if self._dimension == 2 then
        self.ambient = self.ambient or { 255, 255, 255 }
        require('source.engine.graphics.post.settings').install2D(self)
        self.debug = self.debug or { orientation2D = false }
        self.debug.physics = self.debug.physics or Debug2DSettings.create(false)
        return
    end
    self.debug = self.debug or {}
    self.debug.physics = self.debug.physics
        or {
            enabled = false,
            wireframe = true,
            drawShapes = true,
            drawAabbs = false,
            drawBases = false,
            drawContacts = false,
            drawContactBases = false,
            drawPairs = false,
            drawJoints = true,
            drawJointLimits = false,
            drawBvh = false,
            poseMode = 'Render',
        }
    self.debug.physics._settingsKind = 'PhysicsDebug'
    self.sun = nil
    self.debug.bones = self.debug.bones == true
    self.debug.wireframe = self.debug.wireframe == true
    self.debug.gizmos = self.debug.gizmos
        or require('source.engine.graphics.lighting.defaults').gizmos()
    self.systemLayers = self.systemLayers
        or {
            lighting = 'Default3D',
            shadows = 'Default3D',
            fog = 'Default3D',
            toneMapping = 'Default3D',
        }
    -- Global texture filtering is intentionally unsupported.
    self.pixelate = nil
    self.render = self.render
        or {
            surfaceBlendResolution = 256,
            renderDensity = math.max(1, math.min(3, katsa.graphics.getDPIScale())),
            msaa = require('source.engine.graphics.quality.renderQuality').defaultSamples(),
            maxMeshDistance = 0,
            maxRenderPixels = require('source.engine.graphics.quality.renderQuality').defaultPixels(),
            maxRenderBytes = 402653184,
        }
    if self.render.vsync == nil then
        self.render.vsync = (katsa.window.getVSync() or 0) ~= 0
    end
    if self.render.depthPrepass == nil then
        self.render.depthPrepass = true
    end
    if self.render.occlusionCulling == nil then
        self.render.occlusionCulling = false
    end
    self.render.occlusionMaxOccluders = self.render.occlusionMaxOccluders or 24
    self.render.occlusionTriangleBudget = self.render.occlusionTriangleBudget or 192
    self.render.occlusionMinArea = self.render.occlusionMinArea or 256
    -- Direct uniform-slot iteration avoids driver-dependent bit/index overhead on GLES.
    self.render.lightLoop = self.render.lightLoop or 'Direct'
    if self.render.frameCache == nil then
        self.render.frameCache = true
    end
    require('source.engine.graphics.post.settings').install(self)
end

-- Applies 'Low' | 'Medium' | 'High' (see graphics/quality/profiles.lua). Only numeric
-- render and shadow settings change; no feature is disabled.
function C:applyQualityProfile(name)
    if not (self._dimension ~= 2) then
        error(Describe.node(self) .. ': ' .. 'Quality profiles belong to the 3D Environment')
    end
    return require('source.engine.graphics.quality.profiles').apply(self, name)
end

function C.mount(context, properties, parent)
    local plane = parent and parent:isA('World2D') and parent or nil
    assert(
        parent and (plane or parent == context._node),
        'Environment belongs directly to its world'
    )
    local owner = plane or context
    assert(not owner.environment, 'Each world has exactly one required Environment')
    properties.name = 'Environment'
    properties._dimension = plane and 2 or 3
    properties._environmentOwner = parent
    properties._settingsOwner = owner
    properties._ownerUI = plane
    local node = Node.new('Environment', properties, parent)
    owner.environment = node
    if plane then
        owner.debug = node.debug
    else
        context.lighting = node
    end
    return node
end

-- Refuses to destroy the Environment of a live world: every world has exactly one. Configure it
-- instead.
function C:destroy()
    assert(
        self.destroyed
            or self.parent and self.parent._destroying
            or self._ownerUI and self._ownerUI._destroying,
        'Environment is required; configure it instead of destroying it'
    )
    return Node.destroy(self)
end

return C
