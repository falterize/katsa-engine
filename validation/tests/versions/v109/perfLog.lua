-- The Android frame log: it keeps the frame's draw statistics, and it starts no sampling profile
-- unless asked (stopping one flushes every compiled trace). The perf line splits the draw phase
-- into the 3D render and the interface, and gives the GPU time (n/a where no timer query exists).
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
    local timings =
        { events = 1, update = 2, draw = 9, render3D = 6, interface = 3, present = 0, sleep = 0 }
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
end

return Module
