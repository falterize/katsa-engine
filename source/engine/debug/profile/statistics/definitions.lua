local Panel = require('./panel')

local Statistics = {}
Statistics.__index = Statistics

local rendererFields = {
    { 'objects', 'Mesh candidates' },
    { 'lights', 'Light candidates' },
    { 'shadowDrawCalls', 'Shadow draw calls' },
    { 'shadowFaces', 'Shadow faces' },
    { 'shadowPendingFaces', 'Shadow pending faces' },
    { 'shadowOldestMilliseconds', 'Oldest pending shadow', 'ms' },
    { 'shadowSkippedFaces', 'Shadow skipped faces' },
    { 'shadowLights', 'Shadow sources' },
    { 'shadowBuildMilliseconds', 'Shadow CPU build', 'ms' },
    { 'shadowDepthBytes', 'Shadow atlas', 'MB', 1048576 },
    { 'cullingMilliseconds', 'Render preparation', 'ms' },
    { 'mainSubmissionMilliseconds', 'Main CPU submission', 'ms' },
    { 'cacheCheckMilliseconds', '3D cache checks', 'ms' },
    { 'reusedFrames', 'Reused frames' },
    { 'renderedFrames', 'Rendered frames' },
    { 'updatedMeshes', 'Updated meshes' },
    { 'meshRefreshMilliseconds', 'Mesh refresh CPU (updated meshes)', 'ms' },
    { 'cacheCheckAverageMilliseconds', 'Checks average (1s)', 'ms' },
    { 'cacheCheckMaxMilliseconds', 'Checks maximum (1s)', 'ms' },
    { 'scalarGroupsSkipped', 'Scalar groups reused' },
    { 'scalarGroupsChecked', 'Scalar groups checked' },
    { 'meshTrianglesBeforeOcclusion', 'Triangles before occlusion' },
    { 'meshTrianglesAfterOcclusion', 'Triangles after occlusion' },
    { 'occlusionSavedTriangles', 'Occlusion saved triangles' },
    { 'occlusionCulled', 'Occlusion whole objects' },
    { 'occlusionPartialObjects', 'Occlusion partial objects' },
    { 'occlusionMilliseconds', 'Occlusion CPU', 'ms' },
    { 'mainTriangles', 'Main submitted triangles' },
    { 'shadowTriangles', 'Shadow triangles' },
    { 'depthPrepassMilliseconds', 'Early depth CPU', 'ms' },
    { 'depthPrepassTriangles', 'Early depth triangles' },
    { 'depthPrepassDrawCalls', 'Early depth draws' },
}
local physicsFields = {
    { 'updateMilliseconds', 'Physics total', 'ms' },
    { 'solverMilliseconds', 'Physics solver/adapter', 'ms' },
    { 'nativeSolverMilliseconds', 'Native solver', 'ms' },
    { 'triggerMilliseconds', 'Physics triggers', 'ms' },
    { 'steps', 'Physics steps' },
    { 'triggerQueries', 'BVH queries' },
    { 'triggerCandidates', 'BVH candidates' },
    { 'triggerPairs', 'Exact trigger pairs' },
    { 'workerThreads', 'Configured workers' },
    { 'workerContactCallbacks', 'Worker contact callbacks' },
    { 'droppedTime', 'Dropped simulation time', 's' },
}

local function add(list, id, label, unit, read)
    list[#list + 1] = { id = id, label = label, unit = unit, read = read }
end

local function fields(list, prefix, entries, source)
    for _, entry in ipairs(entries) do
        local key, divisor = entry[1], entry[4] or 1
        add(list, prefix .. key, entry[2], entry[3], function(context)
            local values = source(context)
            return values and values[key] and values[key] / divisor
        end)
    end
end

function Statistics.new(scene, parent)
    local definitions = {}
    add(definitions, 'update.cpu', 'Scene update CPU', 'ms', function(c)
        return c.scene.manager.focused ~= false and c.scene.updateMilliseconds or nil
    end)
    add(definitions, 'ui.cpu.previous', 'Screen UI CPU (previous frame)', 'ms', function(c)
        return c.scene.uiMilliseconds
    end)
    add(definitions, 'fps', 'FPS', 'frames/s', function(c)
        local dt = c.scene.manager.frameDelta
        return dt > 0 and 1 / dt or nil
    end)
    definitions[#definitions].aggregation = 'rate'
    add(definitions, 'stats.visible', 'Stats visible', '0/1', function(c)
        return c.scene.showStats and 1 or 0
    end)
    add(definitions, 'frame.limit', 'Configured frame ceiling', 'frames/s', function(c)
        local scene = c.scene
        local limit = scene.settings.frameRateLimit
        return limit ~= nil and limit or require('source.engine.core.loop.runtime').frameRateLimit or 0
    end)
    add(definitions, 'frame', 'Frame delta', 'ms', function(c)
        return c.scene.manager.frameDelta * 1000
    end)
    add(definitions, 'frame.gap', 'Between-frame wait / events', 'ms', function(c)
        return c.scene.manager.frameGapMilliseconds
    end)
    add(definitions, 'focus', 'Window focused', '0/1', function(c)
        return c.scene.manager.focused and 1 or 0
    end)
    add(definitions, 'scale', 'Simulation speed', 'x', function(c)
        return c.scene.manager.time.scale
    end)
    add(definitions, 'scale.world2D', 'World2D time scale', 'x', function(c)
        return c.scene.root:find('World3D/World2D').timeScale
    end)
    add(definitions, 'scale.world3D', 'World3D time scale', 'x', function(c)
        return c.scene.world._node.timeScale
    end)
    add(definitions, 'drawcalls', 'Draw calls', nil, function(c)
        return c.graphics.drawcalls
    end)
    add(definitions, 'gpu', 'GPU frame time (timer query)', 'ms', function(c)
        return c.graphics.gpumilliseconds
    end)
    add(definitions, 'texture', 'Texture memory', 'MB', function(c)
        return c.graphics.texturememory / 1048576
    end)
    add(definitions, 'lua', 'Lua memory', 'MB', function()
        return collectgarbage('count') / 1024
    end)
    add(definitions, 'meshes', 'Scene meshes', nil, function(c)
        return #c.scene.world.objects
    end)
    add(definitions, 'lights', 'Scene lights', nil, function(c)
        return #c.scene.world.lights
    end)
    add(definitions, 'width', 'Render width', 'px', function(c)
        return c.scene.renderer.canvas and c.scene.renderer.canvas:getPixelWidth()
    end)
    add(definitions, 'height', 'Render height', 'px', function(c)
        return c.scene.renderer.canvas and c.scene.renderer.canvas:getPixelHeight()
    end)
    add(definitions, 'buffers', 'Instance buffer allocations', nil, function(c)
        return c.scene.renderer.batches.totalMeshAllocations
    end)
    add(definitions, 'variants', 'Shader variants', nil, function(c)
        return c.scene.renderer.shaderVariantCount
    end)
    add(definitions, 'early', 'Early depth active', '0/1', function(c)
        return c.scene.renderer.depthPrepassActive and 1 or 0
    end)
    add(definitions, 'reuse', '3D frame reused', '0/1', function(c)
        return c.scene.renderer.stats.frameReused and 1 or 0
    end)
    fields(definitions, 'render.', rendererFields, function(c)
        return c.scene.renderer.stats
    end)
    fields(definitions, 'physics.', physicsFields, function(c)
        local physics = c.scene.world.physics
        return c.scene.manager.focused ~= false and physics and physics.stats or nil
    end)
    fields(definitions, 'physics2D.', {
        { 'updateMilliseconds', '2D physics total', 'ms' },
        { 'solverMilliseconds', '2D Box2D solver', 'ms' },
        { 'steps', '2D physics steps' },
        { 'bodies', '2D bodies' },
        { 'fixtures', '2D fixtures' },
        { 'contacts', '2D contacts' },
        { 'joints', '2D joints' },
        { 'sleeping', '2D sleeping bodies' },
        { 'droppedTime', '2D dropped time', 's' },
    }, function(c)
        return c.scene.root:find('World3D/World2D').physics
            and c.scene.root:find('World3D/World2D').physics.stats
    end)
    fields(definitions, 'actors.', {
        { 'pools', 'Actors' },
        { 'threads', 'Actor workers on threads' },
        { 'inline', 'Actor workers on the MAIN thread (no threads)' },
        { 'outstanding', 'Actor requests in flight' },
        { 'queued', 'Actor messages queued' },
        { 'sent', 'Actor messages sent' },
        { 'received', 'Actor messages received' },
    }, function()
        local summary = require('source.engine.core.resources.pool').summary()
        return summary.pools > 0 and summary or nil
    end)
    fields(definitions, 'net.', {
        { 'ping', 'Network ping', 'ms' },
        { 'loss', 'Network packet loss', '%' },
        { 'snapshotsPerSecond', 'Snapshots received', '/s' },
        { 'snapshotAge', 'Newest snapshot age', 'ms' },
        { 'jitter', 'Snapshot arrival jitter', 'ms' },
        { 'interpolationDelay', 'Interpolation delay', 'ms' },
        { 'extrapolated', 'Entities extrapolated' },
    }, function(c)
        local provider = c.scene.netStats
        return provider and provider()
    end)
    fields(definitions, 'checks.', {
        { 'objects', 'Checks: meshes', 'ms' },
        { 'lights', 'Checks: point lights', 'ms' },
        { 'directionalLights', 'Checks: directional lights', 'ms' },
        { 'guards', 'Checks: guards', 'ms' },
        { 'shaderNodes', 'Checks: shaders', 'ms' },
        { 'other', 'Checks: other', 'ms' },
    }, function(c)
        return c.scene.renderer.stats.cacheCheckPhases
    end)
    fields(definitions, 'probe.', {
        { 'withoutSampling', 'Shadow A/B without sampling', 'ms' },
        { 'withSampling', 'Shadow A/B with sampling', 'ms' },
        { 'difference', 'Shadow A/B sampling delta', 'ms' },
        { 'buildDifference', 'Shadow A/B rebuild delta', 'ms' },
        { 'buildCPUMilliseconds', 'Shadow A/B rebuild CPU', 'ms' },
    }, function(c)
        return c.scene.shadowProbe
    end)
    fields(definitions, 'loop.', {
        { 'events', 'Loop events (previous frame)', 'ms' },
        { 'update', 'Loop update (previous frame)', 'ms' },
        { 'draw', 'Loop draw (previous frame)', 'ms' },
        { 'present', 'Loop present (previous frame)', 'ms' },
        { 'sleep', 'Loop sleep (previous frame)', 'ms' },
    }, function()
        return require('source.engine.core.loop.runtime').timings
    end)
    for _, definition in ipairs(definitions) do
        local id = definition.id
        definition.background = id == 'fps'
            or id == 'frame'
            or id == 'focus'
            or id == 'stats.visible'
            or id == 'frame.limit'
            or id == 'update.cpu'
            or id == 'ui.cpu.previous'
            or id:sub(1, 5) == 'loop.'
    end
    local self = setmetatable({
        scene = scene,
        graphics = {},
        panel = Panel.new(scene.root:find('World3D/World2D'), parent, definitions),
    }, Statistics)
    self.context = { scene = scene, graphics = self.graphics }
    return self
end

-- Saves the recorded history (default: last 30 s) as CSV. Works while the panel is hidden:
-- frame, loop and update histories are recorded in the background.
function Statistics:export(seconds)
    local ok, path, rows = self.panel:export('all', seconds == 5 and 5 or 30)
    if ok then
        katsa.log.log(('Stats exported: %d rows -> %s'):format(rows, path), 'Stats', false)
    else
        katsa.log.warn('Stats export failed: ' .. tostring(path), 'Stats', false)
    end
    return ok, path
end

function Statistics:sample()
    local scene = self.scene
    if scene.showStats and scene.manager.frameTime >= self.panel.nextRefresh then
        katsa.graphics.getStats(self.graphics)
        local physics = scene.world.physics
        self.panel.exportMetadata = self.panel.exportMetadata or {}
        self.panel.exportMetadata.scene = scene.zone
        self.panel.exportMetadata.backend = (physics and physics.backendName or 'none')
            .. (scene.root:find('World3D/World2D').physics and ' + Box2D (2D)' or '')
        self.panel.header.text = string.format(
            '%s | Physics: %s | requested: %s%s\nRuntime: %s (%s, %s) | Light loop: %s\nClick '
                .. 'any numeric row for history. %s',
            scene.zone,
            (physics and physics.backendName or 'none')
                .. (scene.root:find('World3D/World2D').physics and ' + Box2D (2D)' or ''),
            scene.options.physicsBackend or (scene.options.physics or {}).backend or 'default',
            physics and physics.backendFallback and ' (auto fallback)' or '',
            jit and jit.version or _VERSION,
            jit and jit.status() and 'JIT ON' or 'JIT OFF',
            jit and jit.arch or 'Lua',
            scene.world.environment.render.lightLoop,
            scene.statsHelp or 'WASD + Q/E; drag to look.'
        )
    end
    -- `replaced`: another UI (the ImGui Stats window) shows the same numbers.
    self.panel:sample(
        self.context,
        scene.manager.frameTime,
        scene.showStats and not self.replaced
    )
end

return Statistics
