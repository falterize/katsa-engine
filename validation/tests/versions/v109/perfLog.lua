-- The Android frame log: it keeps the frame's draw statistics, and it starts no sampling profile
-- unless asked (stopping one flushes every compiled trace). The perf line splits the draw phase
-- into the 3D render and the interface, and gives the GPU time (n/a where no timer query exists).
-- A second line lists the 3D render's phases. Once per scene it times every GL call for one
-- window and logs the heaviest.
local PerfLog = require('source.engine.debug.profile.perfLog')
local Module = {}

function Module.run(self)
    local perf = PerfLog.new()
    self:check(pcall(perf.capture, perf), 'PerfLog:capture exists (the frame loop calls it)')
    self:check(
        type(perf.stats) == 'table' and perf.stats.drawcalls ~= nil,
        'PerfLog:capture keeps the draw statistics for the perf line'
    )
    perf.profiles = os.getenv('KATSA_PERFLOG') == 'profile'
    perf:trackScene(1000, nil)
    perf:trackScene(1010, 1) -- a slow window, well past the profile delay
    self:check(
        perf.profiles or perf.profile == nil,
        'Without KATSA_PERFLOG=profile a slow window starts no sampling profile'
    )
    if perf.profile then
        perf:finishProfile()
    end

    local lines = {}
    local write = katsa.log.write
    katsa.log.write = function(_, text, tag)
        if tag == 'perf' then
            lines[#lines + 1] = text
        end
    end
    local line = PerfLog.new()
    line.stats = { drawcalls = 1, drawcallsbatched = 0, canvasswitches = 0, shaderswitches = 0 }
    line.sum.gpu, line.gpuFrames = 24, 2
    local timings = {
        events = 1,
        update = 2,
        draw = 9,
        render3D = 6,
        interface = 3,
        present = 0,
        sleep = 0,
        render3DPhases = { shadowBuild = 4, main = 1 },
    }
    local ok, message = pcall(function()
        line:sample(timings, 12)
        line.started = line.started - 10
        line:sample(timings, 12)
    end)
    katsa.log.write = write
    local text = lines[1] or tostring(message)
    self:check(
        ok
            and text:find('draw 9.0 (3d 6.0, ui 3.0)', 1, true) ~= nil
            and text:find('gpu 12.0 ms', 1, true) ~= nil,
        'The perf line splits the draw into 3D and interface and gives the GPU time: ' .. text
    )
    local phases = lines[2] or ''
    self:check(
        phases:find('3d phases:', 1, true) ~= nil
            and phases:find('shadowBuild 4.0', 1, true) ~= nil
            and phases:find('main 1.0', 1, true) ~= nil,
        'A second line lists the 3D render phases: ' .. phases
    )

    local GL = require('source.katsa.graphics.gl.gl')
    local gl = require('source.katsa.graphics.gl.core').gl
    GL.stopProfile() -- the frame loop's own perf log may be timing a window right now
    local raw = gl.glGetError
    GL.startProfile(gl)
    local wrapped = gl.glGetError ~= raw
    gl.glGetError()
    GL.report()
    local summary = GL.stopProfile(5) or ''
    self:check(
        wrapped
            and gl.glGetError == raw
            and not GL.profiling()
            and summary:find('GL calls per frame', 1, true) ~= nil
            and summary:find('glGetError', 1, true) ~= nil,
        'GL call timing wraps the entry points, names the calls and takes the wrappers out: '
            .. summary
    )
    local timed = PerfLog.new()
    timed.sceneStarted = 0
    timed:timeGL(100, false)
    local started = GL.profiling()
    gl.glGetError()
    GL.report()
    lines = {}
    katsa.log.write = function(_, text, tag)
        if tag == 'perf' then
            lines[#lines + 1] = text
        end
    end
    timed:timeGL(110, false)
    katsa.log.write = write
    timed:timeGL(200, false)
    self:check(
        started and not GL.profiling() and lines[1] ~= nil and lines[1]:find('GL calls', 1, true),
        'The perf log times the GL calls for one window per scene and logs them: '
            .. tostring(lines[1])
    )
    -- A slow event phase names its largest parts with their time and count.
    local Parts = require('source.engine.core.loop.frameLoop').EventParts
    local parts = Parts.new()
    parts:add('pump', 0.002)
    parts:add('touchmoved', 0.004)
    parts:add('touchmoved', 0.009)
    parts:add('reading events', 0.030)
    parts:add('keypressed', 0.001)
    local text = parts:describe(3)
    self:check(
        text == 'reading events 30 ms (1), touchmoved 13 ms (2), pump 2 ms (1)',
        'A slow event phase is split into its largest parts: ' .. text
    )
    parts:clear()
    parts:add('pump', 0.001)
    self:check(parts:describe(3) == 'pump 1 ms (1)', 'Each frame starts the parts afresh')
end

return Module
