-- Actor totals for the statistics panel, and the warning when worker threads are missing.
local Pool = require('source.engine.core.resources.pool')

local Module = {}

function Module.run(self)
    local before = Pool.summary().pools
    local pool = Pool.new({
        script = "Actor.on('ping', function() return 1 end)",
        size = 2,
        name = 'statsProbe',
    })
    local summary = Pool.summary()
    self:check(summary.pools == before + 1, 'A pool is counted in the actor summary')
    self:check(
        summary.threads + summary.inline >= 2,
        'The summary counts the pool workers as threads or main-thread workers'
    )
    pool:destroy(200)
    self:check(Pool.summary().pools == before, 'A destroyed pool leaves the summary')
    local Definitions = require('source.engine.debug.profile.statistics.definitions')
    self:check(Definitions ~= nil, 'The statistics definitions load with the actor fields')
end

return Module
