-- Load-time counters for the importers. While a scene load is open (Profiler:beginLoad) the
-- profiler installs katsa.loadNote; outside a load both calls cost one nil check.
local Timing = {}

function Timing.start()
    return katsa.loadNote and katsa.timer.getTime()
end

function Timing.stop(kind, started, label)
    if started and katsa.loadNote then
        katsa.loadNote(kind, (katsa.timer.getTime() - started) * 1000, label)
    end
end

return Timing
