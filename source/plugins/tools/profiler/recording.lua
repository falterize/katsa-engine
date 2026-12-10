-- Frame statistics, session recording and export (JSON or CSV in logs/).
local Json = require('vendor.json')
local Csv = require('source.engine.debug.log.csv')
local Version = require('source.engine.core.version')
local Loading = require('./loading')

local Recording = {}

local function percentile(sorted, fraction)
    return sorted[math.max(1, math.ceil(#sorted * fraction))] or 0
end

local function frameStats(rows)
    local times, sum = {}, 0
    for index, row in ipairs(rows) do
        times[index] = row.ms
        sum = sum + row.ms
    end
    table.sort(times)
    local count = #times
    local median = percentile(times, 0.5)
    local spikes = 0
    for _, value in ipairs(times) do
        if median > 0 and value > median * 2 then
            spikes = spikes + 1
        end
    end
    -- "1% low": the average frame rate of the slowest one percent of frames.
    local slowCount, slowSum = math.max(1, math.floor(count * 0.01)), 0
    for index = count - slowCount + 1, count do
        slowSum = slowSum + (times[index] or 0)
    end
    return {
        frames = count,
        fps = sum > 0 and count * 1000 / sum or 0,
        meanMilliseconds = count > 0 and sum / count or 0,
        p50Milliseconds = median,
        p95Milliseconds = percentile(times, 0.95),
        p99Milliseconds = percentile(times, 0.99),
        worstMilliseconds = times[count] or 0,
        onePercentLowFps = slowSum > 0 and slowCount * 1000 / slowSum or 0,
        spikes = spikes,
    }
end

-- Frame statistics plus one entry per stage over the history window, slowest average first.
-- Stage `share` is relative to the mean frame time (nested stages overlap, so shares can add
-- up to more than one).
function Recording.summary(self, rows)
    rows = rows or self:rows()
    local frame = frameStats(rows)
    local values = {}
    for _, row in ipairs(rows) do
        for name, ms in pairs(row.stages) do
            local list = values[name]
            if not list then
                list = { sum = 0 }
                values[name] = list
            end
            list[#list + 1] = ms
            list.sum = list.sum + ms
        end
    end
    local stages = {}
    for name, list in pairs(values) do
        table.sort(list)
        local mean = list.sum / #rows -- frames without the stage count as zero
        stages[#stages + 1] = {
            name = name,
            meanMilliseconds = mean,
            p95Milliseconds = percentile(list, 0.95),
            peakMilliseconds = list[#list],
            frames = #list,
            share = frame.meanMilliseconds > 0 and mean / frame.meanMilliseconds or 0,
        }
    end
    table.sort(stages, function(a, b)
        if a.meanMilliseconds ~= b.meanMilliseconds then
            return a.meanMilliseconds > b.meanMilliseconds
        end
        return a.name < b.name
    end)
    return { frame = frame, stages = stages }
end

-- Session recording -------------------------------------------------------------------------

-- Starts capturing every enabled frame (up to twenty minutes). `meta` is stored in the export.
function Recording.startRecording(self, meta)
    self.enabled = true
    self.recording = { start = katsa.timer.getTime(), rows = {}, names = {}, meta = meta or {} }
end

function Recording.isRecording(self)
    return self.recording ~= nil
end

-- Stops the recording and returns it ({ rows, names, meta }).
function Recording.stopRecording(self)
    local recording = self.recording
    self.recording = nil
    return recording
end

local function stageNames(recording)
    local names = {}
    for name in pairs(recording.names) do
        names[#names + 1] = name
    end
    table.sort(names)
    return names
end

function Recording.export(recording, format)
    local names = stageNames(recording)
    local rows = recording.rows
    if format == 'json' then
        local summary = Recording.summary({}, rows)
        local compact = {}
        for index, row in ipairs(rows) do
            local line = { row.frame or index, row.time or 0, row.ms, row.lua or 0 }
            for column, name in ipairs(names) do
                line[4 + column] = row.stages[name] or 0
            end
            compact[index] = line
        end
        return Json.encode({
            schema = 1,
            app_version = Version.value,
            scene = recording.meta.scene,
            started_utc = recording.meta.started,
            loading = Loading.summary(recording.meta.loading),
            columns = { 'frame', 'time_s', 'frame_ms', 'lua_kib', unpack(names) },
            summary = summary,
            rows = compact,
        })
    elseif format == 'csv' then
        local header = { 'frame', 'time_s', 'frame_ms', 'lua_kib' }
        for _, name in ipairs(names) do
            header[#header + 1] = name
        end
        local width = #header
        local lines = { Csv.row(header, width) }
        for index, row in ipairs(rows) do
            local values = {
                index,
                string.format('%.4f', row.time or 0),
                string.format('%.3f', row.ms),
                row.lua or 0,
            }
            for _, name in ipairs(names) do
                values[#values + 1] = string.format('%.3f', row.stages[name] or 0)
            end
            lines[#lines + 1] = Csv.row(values, width)
        end
        return table.concat(lines, '\r\n') .. '\r\n'
    end
    error('Unknown profiler export format: ' .. tostring(format))
end

-- Writes a recording to logs/profile-<utc>.<format> in the save directory; returns the path.
function Recording.save(recording, format)
    local data = Recording.export(recording, format)
    assert(katsa.filesystem.createDirectory('logs'), 'Could not create the logs directory')
    local stem = 'logs/profile-' .. os.date('!%Y%m%dT%H%M%SZ')
    local path, index = stem .. '.' .. format, 1
    while katsa.filesystem.getInfo(path) do
        path = stem .. '-' .. index .. '.' .. format
        index = index + 1
    end
    assert(katsa.filesystem.write(path, data))
    return path
end

return Recording
