-- The CPU profiler plugin. The manager's `profiler` service is installed from plugin.lua; this table
-- gives code that needs the class itself (tests, tools) a stable entry point.
return {
    Profiler = require('./profiler'),
    Recording = require('./recording'),
    Loading = require('./loading'),
}
