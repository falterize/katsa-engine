local Breadcrumbs = require('source.katsa.host.breadcrumbs')
local Runtime = require('./runtime')
local Deadline = require('./timing.deadline')
local PerfLog = require('../../debug.profile.perfLog')
local JitGuard = require('./jitGuard')

local FrameLoop = {}

local SLOW_EVENTS_MS = 30
-- A slow event phase is reported at most once per this many seconds: at 2 fps a line per frame
-- (a file append and a logcat write each) would add to the slowness it reports.
local SLOW_EVENTS_EVERY = 1

-- Where a slow event phase went: time and count per handler name, the OS pump ('pump') and the
-- rest ('reading events': the platform's poll, which translates and merges what the OS queued).
local EventParts = {}
EventParts.__index = EventParts

function EventParts.new()
    return setmetatable({ time = {}, count = {}, names = {} }, EventParts)
end

function EventParts:clear()
    local names = self.names
    for i = #names, 1, -1 do
        self.time[names[i]], self.count[names[i]], names[i] = nil, nil, nil
    end
end

function EventParts:add(name, seconds)
    if not self.time[name] then
        self.names[#self.names + 1] = name
        self.time[name], self.count[name] = 0, 0
    end
    self.time[name] = self.time[name] + seconds
    self.count[name] = self.count[name] + 1
end

-- "reading events 30 ms (40), touchmoved 13 ms (3), pump 2 ms (1)": the `limit` largest parts.
function EventParts:describe(limit)
    local names, time, count = self.names, self.time, self.count
    table.sort(names, function(a, b)
        return time[a] > time[b]
    end)
    local parts = {}
    for i = 1, math.min(limit, #names) do
        local name = names[i]
        parts[i] = ('%s %.0f ms (%d)'):format(name, time[name] * 1000, count[name])
    end
    return table.concat(parts, ', ')
end

FrameLoop.EventParts = EventParts

function FrameLoop.run()
    if katsa.load then
        katsa.load(katsa.arg.parseGameArguments(arg), arg)
    end
    if katsa.timer then
        katsa.timer.step()
    end
    local timings = { events = 0, update = 0, draw = 0, present = 0, sleep = 0 }
    Runtime.timings = timings
    local perf = katsa.log and PerfLog.enabled() and PerfLog.new() or nil
    local previousStarted
    local eventParts = EventParts.new()
    local slowReported = -math.huge
    return function()
        local started = katsa.timer.getTime()
        -- Parts of the draw phase, added by the scene hosts that draw this frame.
        timings.render3D, timings.interface = 0, 0
        local phases = timings.render3DPhases or {}
        timings.render3DPhases = phases
        for key in pairs(phases) do
            phases[key] = 0
        end
        -- Measure at the same boundary each frame. Measuring after event pumping
        -- makes a short event queue look like an FPS spike after a long one.
        Runtime.frameDelta = previousStarted and started - previousStarted or nil
        previousStarted = started
        if katsa.event then
            Breadcrumbs.phase('events')
            eventParts:clear()
            katsa.event.pump()
            local pumped = katsa.timer.getTime() - started
            eventParts:add('pump', pumped)
            local handled = 0
            for name, a, b, c, d, e, f in katsa.event.poll() do
                if name == 'quit' and (not katsa.quit or not katsa.quit()) then
                    return a or 0
                end
                local before = katsa.timer.getTime()
                Breadcrumbs.phase(name)
                katsa.handlers[name](a, b, c, d, e, f)
                local spent = katsa.timer.getTime() - before
                eventParts:add(name, spent)
                handled = handled + spent
            end
            eventParts:add('reading events', katsa.timer.getTime() - started - pumped - handled)
        end
        local updated = katsa.timer.getTime()
        JitGuard.update(updated)
        local events = (updated - started) * 1000
        -- A long event phase is the OS (the pump), reading the queue or the handlers; say which.
        if
            events > SLOW_EVENTS_MS
            and katsa.log
            and updated - slowReported >= SLOW_EVENTS_EVERY
        then
            slowReported = updated
            katsa.log.warn(
                ('Slow event phase: %.0f ms | %s'):format(events, eventParts:describe(3)),
                'Events',
                false
            )
        end
        local dt = katsa.timer.step()
        Breadcrumbs.phase('update')
        if katsa.update then
            katsa.update(dt)
        end
        -- Streaming sources are fed once a frame; a program that never touched audio skips it.
        local audio = rawget(katsa, 'audio')
        if audio then
            audio.update()
        end
        local drawn = katsa.timer.getTime()
        local update = (drawn - updated) * 1000
        local draw, present, sleep = 0, 0, 0
        local reused = false
        if not Runtime.headless and katsa.graphics and katsa.graphics.isActive() then
            reused = not Runtime.windowFrameDirty
                    and not Runtime.windowRedrawFrames
                    and Runtime.canReuseWindowFrame
                    and Runtime.canReuseWindowFrame()
                or false
            if not reused then
                Breadcrumbs.phase('draw')
                katsa.graphics.origin()
                katsa.graphics.clear(katsa.graphics.getBackgroundColor())
                if katsa.draw then
                    katsa.draw()
                end
                if perf then
                    perf:capture()
                end
                local presented = katsa.timer.getTime()
                draw = (presented - drawn) * 1000
                Breadcrumbs.phase('present')
                katsa.graphics.present()
                present = (katsa.timer.getTime() - presented) * 1000
                Runtime.windowFrameDirty = false
                if Runtime.windowRedrawFrames then
                    Runtime.windowRedrawFrames = Runtime.windowRedrawFrames > 1
                            and Runtime.windowRedrawFrames - 1
                        or nil
                end
            end
        end
        local limit = Runtime.frameRateLimit or 0
        local scene = Runtime.activeScene and Runtime.activeScene()
        if scene and scene.settings and scene.settings.frameRateLimit ~= nil then
            limit = scene.settings.frameRateLimit
        end
        -- Uncapped foreground rendering already performs useful work. The default
        -- 1 ms sleep adds scheduler jitter to every frame, even with VSync disabled.
        if Runtime.headless then
            -- A server holds its tick rate: wait out the rest of the frame, never spin.
            local idle = katsa.timer.getTime()
            local interval = 1 / math.max(limit, 1)
            if idle - started < interval then
                Deadline.waitUntil(started + interval, katsa.timer)
            end
            sleep = (katsa.timer.getTime() - idle) * 1000
        elseif not katsa.graphics.isActive() or not katsa.window.hasFocus() then
            local idle = katsa.timer.getTime()
            katsa.timer.sleep(0.01)
            sleep = (katsa.timer.getTime() - idle) * 1000
        elseif reused or limit > 0 then
            -- Only an explicit scene/project limit paces active rendering. Account for
            -- work already performed and yield instead of spinning on the CPU.
            local idle = katsa.timer.getTime()
            local interval = reused and 1 / 120 or 0
            if limit > 0 then
                interval = math.max(interval, 1 / limit)
            end
            local remaining = interval - (idle - started)
            if remaining > 0 then
                Deadline.waitUntil(started + interval, katsa.timer)
                sleep = (katsa.timer.getTime() - idle) * 1000
            end
        end
        timings.events, timings.update, timings.draw, timings.present, timings.sleep =
            events, update, draw, present, sleep
        timings.frameReused = reused
        if perf then
            perf:sample(timings, (katsa.timer.getTime() - started) * 1000)
        end
    end
end

return FrameLoop
