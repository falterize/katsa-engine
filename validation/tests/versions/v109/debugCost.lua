-- Diagnostic probe (not a pass/fail suite): what each debug view costs per frame in a scene.
-- KATSA_SCENE=<id[,id...]> picks the scenes (default combined,physics,physics2D), KATSA_FRAMES the
-- frames per mode. The software GL of the sandbox makes the GPU part unreliable; draw calls and
-- Lua time are the useful numbers.
local Tests = {}
Tests.__index = Tests

local WARMUP = 20

local modes = {
    { 'baseline', function() end },
    {
        'wireframe',
        function(world)
            world.debug.wireframe = true
        end,
    },
    {
        'bones',
        function(world)
            world.debug.bones = true
            for _, animator in ipairs(world.animators or {}) do
                animator.debugEnabled = true
            end
        end,
    },
    {
        'light gizmos',
        function(world)
            world.lighting.debug.gizmos.enabled = true
        end,
    },
    {
        'physics',
        function(world)
            world.environment.debug.physics.enabled = true
        end,
    },
}

local function reset(world)
    world.debug.wireframe, world.debug.bones = false, false
    for _, animator in ipairs(world.animators or {}) do
        animator.debugEnabled = false
    end
    world.lighting.debug.gizmos.enabled = false
    world.environment.debug.physics.enabled = false
end

function Tests.new(manager)
    io.stdout:setvbuf('no')
    katsa.errorhandler = function(message)
        print('FAILED debug cost ' .. tostring(message))
        os.exit(1)
    end
    katsa.window.setMode(960, 540, { vsync = 0, depth = 24, stencil = 8 })
    local self = setmetatable({ manager = manager, frame = 0, plan = {} }, Tests)
    for id in (os.getenv('KATSA_SCENE') or 'combined,physics,physics2D'):gmatch('[^,]+') do
        self.plan[#self.plan + 1] = id
    end
    self.frames = tonumber(os.getenv('KATSA_FRAMES')) or 60
    return self
end

function Tests:update() end

-- One measured stretch of frames in the current state of the scene.
function Tests:run(host, label)
    local update, draw, submit, calls, finish = 0, 0, 0, 0, 0
    local gl = require('source.katsa.graphics.gl.core').gl
    local stats = host.renderer and host.renderer.stats
    for frame = 1, WARMUP + self.frames do
        local a = katsa.timer.getTime()
        host:update(1 / 60, 1 / 60)
        local b = katsa.timer.getTime()
        local drawn = katsa.graphics.getStats().drawcalls
        host:draw()
        local c = katsa.timer.getTime()
        -- What the GPU still has to do after the CPU has queued the frame.
        gl.glFinish()
        local d = katsa.timer.getTime()
        if frame > WARMUP then
            update, draw, finish = update + (b - a), draw + (c - b), finish + (d - c)
            calls = calls + (katsa.graphics.getStats().drawcalls - drawn)
            submit = submit + (stats and stats.mainSubmissionMilliseconds or 0)
        end
    end
    local n = self.frames
    return {
        label = label,
        update = update / n * 1000,
        draw = draw / n * 1000,
        submit = submit / n,
        finish = finish / n * 1000,
        calls = calls / n,
    }
end

-- Every mode runs between two baseline stretches, so drift (caches warming up, the machine
-- slowing down) shows in the baselines instead of being blamed on a debug view.
function Tests:measure(id)
    local host = require('game.runtime.application').new(self.manager, id)
    host:load()
    local world = host.world
    if world.environment and world.environment.render then
        world.environment.render.frameCache = false
    end
    print(('SCENE %s'):format(id))
    local function show(row, reference)
        local total = row.update + row.draw + row.finish
        print(
            ('MODE %-13s update %6.2f  draw %7.2f  submit %6.2f  gpu-wait %7.2f ms  total %7.2f (%+5.0f%%)  draws %5.0f'):format(
                row.label,
                row.update,
                row.draw,
                row.submit,
                row.finish,
                total,
                reference and (total / reference - 1) * 100 or 0,
                row.calls
            )
        )
    end
    reset(world)
    local first = self:run(host, 'baseline')
    show(first)
    local reference = first.update + first.draw + first.finish
    for index = 2, #modes do
        reset(world)
        modes[index][2](world)
        show(self:run(host, modes[index][1]), reference)
        reset(world)
        local again = self:run(host, 'baseline')
        show(again, reference)
        reference = (reference + again.update + again.draw + again.finish) / 2
    end
    reset(world)
end

function Tests:draw()
    if self.done then
        return
    end
    self.done = true
    for _, id in ipairs(self.plan) do
        local ok, message = pcall(self.measure, self, id)
        if not ok then
            print(('SCENE %s failed: %s'):format(id, tostring(message)))
        end
    end
    print('DONE')
    os.exit(0)
end

return Tests
