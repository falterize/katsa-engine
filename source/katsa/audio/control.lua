-- Driver selection and playback control of groups of sources.

local State = require('source.katsa.audio.state')
local Audio = State.Audio

-- Replaces the audio driver. Used by the host and by tests; games do not call it.
function Audio.setDriver(newDriver)
    State.driver = newDriver
    State.driverChosen = true
end

-- Returns the audio driver that plays the sources.
function Audio.getDriver()
    return State.driver
end

local function each(list, fn)
    for source in pairs(State.sources) do
        if not list or list[source] then
            fn(source)
        end
    end
end

local function eachMember(sources, method)
    for _, source in ipairs(sources) do
        if type(source) == 'table' and source[method] then
            source[method](source)
        else
            for _, member in ipairs(source) do
                member[method](member)
            end
        end
    end
end

-- Starts the given sources or lists of sources.
function Audio.play(...)
    eachMember({ ... }, 'play')
end

-- Stops the given sources; with no arguments stops every source.
function Audio.stop(...)
    if select('#', ...) == 0 then
        each(nil, function(source)
            source:stop()
        end)
        return
    end
    eachMember({ ... }, 'stop')
end

-- Pauses the given sources (or lists of sources); with no arguments pauses every playing source and
-- returns the list of those it paused.
function Audio.pause(...)
    if select('#', ...) == 0 then
        local paused = {}
        each(nil, function(source)
            if source._state == 'playing' then
                source:pause()
                paused[#paused + 1] = source
            end
        end)
        return paused
    end
    eachMember({ ... }, 'pause')
end

-- Returns how many sources are playing now.
function Audio.getActiveSourceCount()
    local count = 0
    each(nil, function(source)
        if source:isPlaying() then
            count = count + 1
        end
    end)
    return count
end
