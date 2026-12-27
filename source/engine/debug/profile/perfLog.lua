-- Frame-time summary written to the log every few seconds (Android by default, KATSA_PERFLOG=1
-- elsewhere), so a phone without a cable still reports where a slow frame goes: the phone console
-- and the crash report show the log. All values are milliseconds per frame averaged over the window.
-- KATSA_PERFLOG=profile also logs LuaJIT sampling profiles. They are opt-in: stopping a profile
-- flushes every compiled trace (lj_profile.c), and a phone then spends seconds compiling the same
-- code again, which looked like the lag the profile was meant to explain.
local PerfLog = {}
PerfLog.__index = PerfLog

local WINDOW = 3
local PROFILE_DELAY = 8 -- seconds after a scene starts, once its loading hitches are over
local PROFILE_LENGTH = 6
local SLOW_FRAME = 0.04 -- a window averaging more than 40 ms starts a profile of its own
local SLOW_LENGTH = 4
local SLOW_COOLDOWN = 20
local PROFILE_ROWS = 14
local GL_ROWS = 12

-- vmstate letters of LuaJIT's sampling profiler.
local STATES = {
    N = 'native/ffi (GL, C code)',
    I = 'interpreter',
    C = 'compiled traces',
    G = 'garbage collector',
    J = 'jit compiler',
}

function PerfLog.enabled()
    local flag = os.getenv('KATSA_PERFLOG')
    if flag then
        return flag == '1' or flag == 'profile'
    end
    return katsa.system.getOS() == 'Android'
end

function PerfLog.new()
    return setmetatable({
        frames = 0,
        started = nil,
        sum = {},
        worst = 0,
        profiles = os.getenv('KATSA_PERFLOG') == 'profile',
    }, PerfLog)
end

-- Order of the 3D render's phases in the log line (see Host's RENDER_PHASES): the main pass time
-- includes the depth prepass and the post-processing chain.
local PHASES =
    { 'cache', 'culling', 'lights', 'shadowScan', 'shadowBuild', 'prepass', 'main', 'post' }

-- One line per window: where the 3D render's time goes, averaged per frame.
function PerfLog:logPhases(frames)
    local sums = self.sum.phases
    if not sums then
        return
    end
    local parts = {}
    for _, key in ipairs(PHASES) do
        parts[#parts + 1] = ('%s %.1f'):format(key, (sums[key] or 0) / frames)
    end
    katsa.log.write('log', '3d phases: ' .. table.concat(parts, ', ') .. ' ms', 'perf')
end

-- One line per window: how many traces the compiler started, finished, abandoned and flushed, and
-- the commonest abort reasons.
function PerfLog:logJit()
    local Guard = require('source.engine.core.loop.jitGuard')
    local stats = Guard.stats
    local top = Guard.topReasons(4)
    katsa.log.write(
        'log',
        ('jit%s: traces started %d, finished %d, aborted %d, cache flushes %d%s%s'):format(
            Guard.disabled and ' (off)' or '',
            stats.started,
            stats.stopped,
            stats.aborted,
            stats.flushes,
            stats.flushes > 0 and (' (' .. table.concat(Guard.topCauses(3), '; ') .. ')') or '',
            #top > 0 and (' | ' .. table.concat(top, '; ')) or ''
        ),
        'perf'
    )
end

-- Sampling profile of one scene (LuaJIT jit.profile, 10 ms): where Lua time goes by vm state and
-- by source line, logged once so a phone without a cable still says what is slow.
function PerfLog:startProfile(length)
    local ok, profile = pcall(require, 'jit.profile')
    if not ok then
        return
    end
    local lines, states, total = {}, {}, 0
    profile.start('i10', function(thread, samples, vmstate)
        local line = profile.dumpstack(thread, 'pl ', 2)
        lines[line] = (lines[line] or 0) + samples
        states[vmstate] = (states[vmstate] or 0) + samples
        total = total + samples
    end)
    self.profile = {
        endsAt = katsa.timer.getTime() + length,
        lines = lines,
        states = states,
        stop = profile.stop,
        total = function()
            return total
        end,
    }
end

function PerfLog:finishProfile()
    local run = self.profile
    self.profile = nil
    -- Stopping a profile flushes every trace: an intended flush, not a compiling storm.
    require('source.engine.core.loop.jitGuard').intended(run.stop)
    local total = math.max(run.total(), 1)
    local parts = {}
    for letter, name in pairs(STATES) do
        local count = run.states[letter] or 0
        if count > 0 then
            parts[#parts + 1] = ('%s %.0f%%'):format(name, count / total * 100)
        end
    end
    katsa.log.write(
        'log',
        ('profile of %d samples: %s'):format(total, table.concat(parts, ', ')),
        'perf'
    )
    local rows = {}
    for line, count in pairs(run.lines) do
        rows[#rows + 1] = { line, count }
    end
    table.sort(rows, function(a, b)
        return a[2] > b[2]
    end)
    for i = 1, math.min(PROFILE_ROWS, #rows) do
        katsa.log.write(
            'log',
            ('  %4.1f%% %s'):format(rows[i][2] / total * 100, rows[i][1]),
            'perf'
        )
    end
end

-- Once per scene, past its loading hitches, every GL call is timed for one window and the heaviest
-- are logged ("GL calls per frame: ..."): when the draw phase is much longer than the GPU time, the
-- time is in the driver, and this says in which calls. The wrappers cost a little CPU themselves,
-- so they run for that window only. `restart`: a new scene drops a window in progress unlogged.
function PerfLog:timeGL(now, restart)
    local GL = require('source.katsa.graphics.gl.gl')
    if restart then
        if self.glEndsAt then
            GL.stopProfile()
        end
        self.glTimed, self.glEndsAt = false, nil
        return
    end
    if self.glEndsAt then
        if now >= self.glEndsAt then
            self.glEndsAt = nil
            local text = GL.stopProfile(GL_ROWS)
            if text then
                katsa.log.write('log', text, 'perf')
            end
        end
    elseif not self.glTimed and now - self.sceneStarted > PROFILE_DELAY and not GL.profiling() then
        local gl = require('source.katsa.graphics.gl.core').gl
        if gl then
            self.glTimed, self.glEndsAt = true, now + WINDOW
            GL.startProfile(gl)
        end
    end
end

function PerfLog:trackScene(now, averageFrame)
    local scene = require('source.engine.core.loop.runtime').activeScene
    scene = scene and scene()
    if scene ~= self.scene then
        self.scene, self.sceneStarted, self.profiled = scene, now, false
        if self.profile then
            self:finishProfile()
        end
        self:timeGL(now, true)
    end
    self:timeGL(now, false)
    if self.profile then
        if now >= self.profile.endsAt then
            self:finishProfile()
        end
        return
    end
    if not self.profiles then
        return
    end
    local age = now - self.sceneStarted
    -- A slow window is profiled where it happens (moving, a panel open), whatever the scene age.
    if
        averageFrame
        and averageFrame > SLOW_FRAME
        and now - (self.lastSlow or -SLOW_COOLDOWN) > SLOW_COOLDOWN
    then
        self.lastSlow = now
        katsa.log.write('log', 'slow frames, profiling', 'perf')
        self:startProfile(SLOW_LENGTH)
    elseif not self.profiled and age > PROFILE_DELAY then
        self.profiled = true
        self:startProfile(PROFILE_LENGTH)
    end
end

-- Keeps the draw statistics of the frame just drawn (before present resets them) for the next
-- perf line.
function PerfLog:capture()
    self.stats = katsa.graphics.getStats(self.stats)
    local gpu = self.stats.gpumilliseconds
    if gpu then
        self.sum.gpu, self.gpuFrames = (self.sum.gpu or 0) + gpu, (self.gpuFrames or 0) + 1
    end
end

-- `timings` is Runtime.timings after the frame; `frameMs` the whole frame including the wait.
function PerfLog:sample(timings, frameMs)
    local now = katsa.timer.getTime()
    self.started = self.started or now
    self.frames = self.frames + 1
    for _, key in ipairs({ 'events', 'update', 'draw', 'render3D', 'interface', 'present', 'sleep' }) do
        self.sum[key] = (self.sum[key] or 0) + timings[key]
    end
    local phases = timings.render3DPhases
    if phases then
        local sums = self.sum.phases or {}
        self.sum.phases = sums
        for key, value in pairs(phases) do
            sums[key] = (sums[key] or 0) + value
        end
    end
    self.worst = math.max(self.worst, frameMs)
    self:trackScene(now, nil)
    if now - self.started < WINDOW then
        return
    end
    local n = self.frames
    self:trackScene(now, (now - self.started) / n)
    local stats = self.stats or {}
    -- GPU time (an average over the frames measured) comes from timer queries (desktop GL, and GLES with EXT_disjoint_timer_query): a
    -- draw much longer than it means the CPU side (Lua or the driver) is the limit.
    local gpu = self.gpuFrames and self.sum.gpu / self.gpuFrames
    katsa.log.write(
        'log',
        (
            'perf: %.0f fps, frame %.1f ms (worst %.0f) | events %.1f update %.1f draw %.1f (3d %.1f, ui %.1f) '
            .. 'present %.1f sleep %.1f | gpu %s | drawcalls %s (batched %s) canvas switches %s shader switches %s'
        ):format(
            n / (now - self.started),
            (now - self.started) / n * 1000,
            self.worst,
            self.sum.events / n,
            self.sum.update / n,
            self.sum.draw / n,
            self.sum.render3D / n,
            self.sum.interface / n,
            self.sum.present / n,
            self.sum.sleep / n,
            gpu and ('%.1f ms'):format(gpu) or 'n/a',
            tostring(stats.drawcalls),
            tostring(stats.drawcallsbatched),
            tostring(stats.canvasswitches),
            tostring(stats.shaderswitches)
        ),
        'perf'
    )
    self:logPhases(n)
    self:logJit()
    self.frames, self.started, self.sum, self.worst, self.gpuFrames = 0, now, {}, 0, nil
end

return PerfLog
