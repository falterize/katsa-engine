-- Opt-in CPU wall-clock profiler. No GPU timer or FPS prediction.
--
--   local stamp = profiler:begin()           -- nil while disabled, so it costs nothing
--   ... work ...
--   profiler:finish('My stage', stamp)
--   profiler:scope('Pathfinding', function() ... end)   -- same, exception safe
--
-- Every rendered frame calls profiler:frame(). While enabled the profiler keeps the last
-- HISTORY frames (frame time plus every stage's milliseconds in that frame) for percentiles and
-- the panel, and a session recording can capture every frame for export (JSON or CSV in logs/).
local Loading = require('./loading')
local Recording = require('./recording')

local Profiler = {}
Profiler.__index = Profiler

local HISTORY = 600 -- about ten seconds at 60 Hz
local RECORD_LIMIT = 72000 -- twenty minutes at 60 Hz

function Profiler.new()
    return setmetatable({
        enabled = false,
        samples = {},
        frames = 0,
        current = {},
        history = {},
        head = 0,
        count = 0,
        recording = nil,
        running = {},
        warned = {},
        loading = {},
    }, Profiler)
end

function Profiler:begin()
    if self.enabled then
        return katsa.timer.getTime()
    end
end

function Profiler:finish(name, start)
    if start then
        self:sample(name, (katsa.timer.getTime() - start) * 1000)
    end
end

-- Load phases. They are measured even while the profiler is off (a scene loads before anyone can
-- switch it on), kept in `loading` and added to exports and the diagnostics panel:
--   profiler:beginLoad('Scene multiplayerCars')
--   ... open the package ...    profiler:markLoad('Open package')
--   ... create the world ...    profiler:markLoad('Create world')
-- Each mark records the time since the previous mark (or the begin) as one phase.

-- Returns the elapsed milliseconds from stop(), or nil while disabled.
function Profiler:start(name)
    assert(type(name) == 'string' and name ~= '', 'Profiler task needs a name')
    if not self.enabled then
        return
    end
    local task = self.running[name]
    if not task then
        task = { stamps = {}, since = katsa.timer.getTime() }
        self.running[name] = task
    end
    task.stamps[#task.stamps + 1] = katsa.timer.getTime()
end

function Profiler:stop(name)
    local task = self.running[name]
    if not task then
        if self.enabled and not self.warned[name] then
            self.warned[name] = true
            katsa.log.write('warn', 'profiler.stop without start: ' .. tostring(name), 'profiler')
        end
        return
    end
    local stamp = table.remove(task.stamps)
    if #task.stamps == 0 then
        self.running[name] = nil
    end
    local elapsed = (katsa.timer.getTime() - stamp) * 1000
    self:sample(name, elapsed)
    return elapsed
end

-- Tasks started and not yet stopped: { name, seconds } sorted by name.
function Profiler:getRunning()
    local list, now = {}, katsa.timer.getTime()
    for name, task in pairs(self.running) do
        list[#list + 1] = { name = name, seconds = now - task.stamps[1], depth = #task.stamps }
    end
    table.sort(list, function(a, b)
        return a.name < b.name
    end)
    return list
end

-- Times fn(...) as stage `name` and returns its results. Errors pass through.
function Profiler:scope(name, fn, ...)
    local stamp = self:begin()
    if not stamp then
        return fn(...)
    end
    local results = { pcall(fn, ...) }
    self:finish(name, stamp)
    if not results[1] then
        error(results[2], 0)
    end
    return unpack(results, 2, table.maxn(results))
end

function Profiler:sample(name, value)
    if not self.enabled then
        return
    end
    local s = self.samples[name]
    if not s then
        s = { average = value, peak = value, count = 0 }
        self.samples[name] = s
    end
    s.last = value
    s.average = s.average * 0.9 + value * 0.1
    s.peak = math.max(s.peak, value)
    s.count = s.count + 1
    self.current[name] = (self.current[name] or 0) + value
end

-- Call once per rendered frame. `now` (seconds) defaults to the timer; the first call only
-- starts the clock.
function Profiler:frame(now)
    if not self.enabled then
        self.lastFrame = nil
        return
    end
    now = now or katsa.timer.getTime()
    self.frames = self.frames + 1
    if self.frames % 30 == 1 then
        self.luaKiB = collectgarbage('count')
        self.textureBytes = katsa.graphics.getStats().texturememory
    end
    local last = self.lastFrame
    self.lastFrame = now
    if not last then
        self.current = {}
        return
    end
    local row = { ms = (now - last) * 1000, stages = self.current, lua = self.luaKiB }
    self.current = {}
    self.head = self.head % HISTORY + 1
    self.history[self.head] = row
    self.count = math.min(self.count + 1, HISTORY)
    local recording = self.recording
    if recording and #recording.rows < RECORD_LIMIT then
        row.time = now - recording.start
        recording.rows[#recording.rows + 1] = row
        for name in pairs(row.stages) do
            recording.names[name] = true
        end
    end
end

function Profiler:clear()
    self.samples = {}
    self.frames = 0
    self.current = {}
    self.history = {}
    self.head, self.count = 0, 0
    self.lastFrame = nil
    self.running, self.warned = {}, {}
end

-- History rows, oldest first.
function Profiler:rows()
    local rows = {}
    for index = 1, self.count do
        local slot = (self.head - self.count + index - 1) % HISTORY + 1
        rows[index] = self.history[slot]
    end
    return rows
end

Profiler.beginLoad = Loading.beginLoad
Profiler.finishLoad = Loading.finishLoad
Profiler.markLoad = Loading.markLoad
Profiler.loadingSummary = Loading.summary
Profiler.summary = Recording.summary
Profiler.startRecording = Recording.startRecording
Profiler.isRecording = Recording.isRecording
Profiler.stopRecording = Recording.stopRecording
Profiler.export = Recording.export
Profiler.save = Recording.save

return Profiler
