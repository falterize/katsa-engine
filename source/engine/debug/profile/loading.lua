-- Scene load profiling: phase timings, GPU line and the one-line load summary.
local Loading = {}

local gpuLogged = false

function Loading.beginLoad(self, scene)
    if not gpuLogged then
        -- One line that tells a real GPU from software rendering or a weak integrated chip.
        gpuLogged = true
        local ok, name, version, vendor, device = pcall(katsa.graphics.getRendererInfo)
        if ok then
            katsa.log.write(
                'log',
                ('GPU: %s / %s (%s), %s'):format(
                    tostring(device),
                    tostring(name),
                    tostring(vendor),
                    tostring(version)
                ),
                'load'
            )
        end
    end
    local loading = { scene = scene, phases = {}, notes = {}, started = katsa.timer.getTime() }
    self.loading = loading
    -- Lower layers (shader compiler, resource cache) report what they spend during the load
    -- through this hook without knowing about the profiler: note(kind, ms, label).
    katsa.loadNote = function(kind, ms, label)
        local note = loading.notes[kind]
        if not note then
            note = { count = 0, ms = 0, slow = {} }
            loading.notes[kind] = note
        end
        note.count = note.count + 1
        note.ms = note.ms + ms
        local slow = note.slow
        slow[#slow + 1] = { label = label, ms = ms }
        table.sort(slow, function(a, b)
            return a.ms > b.ms
        end)
        slow[4] = nil
    end
    katsa.log.write('log', 'loading ' .. tostring(scene), 'load')
    self.loadMark = self.loading.started
end

-- Ends the load: prints one summary (total, slowest phases, shader and resource counters with the
-- heaviest items) to the console and the log, and stops the counters.
function Loading.finishLoad(self)
    local loading = self.loading
    if not (loading and loading.phases and self.loadMark) then
        return
    end
    katsa.loadNote = nil
    local now = katsa.timer.getTime()
    loading.total = (now - loading.started) * 1000
    local phases = {}
    for _, phase in ipairs(loading.phases) do
        phases[#phases + 1] = phase
    end
    table.sort(phases, function(a, b)
        return a.ms > b.ms
    end)
    local parts = {}
    for i = 1, math.min(3, #phases) do
        parts[#parts + 1] = ('%s %.0f ms'):format(phases[i].name, phases[i].ms)
    end
    local lines = {
        ('load summary: %s in %.0f ms | slowest phases: %s'):format(
            tostring(loading.scene),
            loading.total,
            table.concat(parts, ', ')
        ),
    }
    local kinds = {}
    for kind in pairs(loading.notes) do
        kinds[#kinds + 1] = kind
    end
    table.sort(kinds, function(a, b)
        return loading.notes[a].ms > loading.notes[b].ms
    end)
    for _, kind in ipairs(kinds) do
        local note = loading.notes[kind]
        local heavy = {}
        for _, item in ipairs(note.slow) do
            heavy[#heavy + 1] = ('%s %.0f ms'):format(tostring(item.label or '?'), item.ms)
        end
        lines[#lines + 1] = ('  %s: %d, %.0f ms | heaviest: %s'):format(
            kind,
            note.count,
            note.ms,
            table.concat(heavy, ', ')
        )
    end
    for _, line in ipairs(lines) do
        katsa.log.write('log', line, 'load')
    end
end

function Loading.markLoad(self, name)
    local now = katsa.timer.getTime()
    local loading = self.loading
    if not (loading and loading.phases and self.loadMark) then
        return
    end
    local ms = (now - self.loadMark) * 1000
    katsa.log.write('log', ('loaded: %s (%.0f ms)'):format(name, ms), 'load')
    self.loadMark = now
    loading.phases[#loading.phases + 1] = { name = name, ms = ms }
    loading.total = (now - loading.started) * 1000
    if self.enabled then
        self:sample('Load: ' .. name, ms)
    end
end

-- Named tasks that can span many frames or nest:
--   profiler:start('generating map')  ...  profiler:stop('generating map')
-- Each stop records one sample of the elapsed milliseconds under that name (so it joins the
-- stage list, the history and the exports). While a task runs it is listed in `running`.
-- Starting a name that is already running nests; stops match the most recent start.

function Loading.summary(loading)
    if not (loading and loading.phases) then
        return nil
    end
    return { scene = loading.scene, total_ms = loading.total, phases = loading.phases }
end

return Loading
