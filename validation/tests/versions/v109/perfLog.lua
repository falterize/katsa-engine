-- The Android frame log: it keeps the frame's draw statistics, and it starts no sampling profile
-- unless asked (stopping one flushes every compiled trace).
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
end

return Module
